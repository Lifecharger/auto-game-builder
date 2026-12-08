"""Apple App Store Connect and iOS build/deploy management.

Handles:
- App Store Connect API authentication via JWT (ES256)
- Bundle ID registration and queries
- Provisioning profile generation (App Store distribution via fastlane sigh)
- Xcode project configuration (Bundle ID, Development Team, ExportOptions.plist)
- Headless IPA compilation via xcodebuild (archive + exportArchive)
- Upload to App Store Connect / TestFlight via xcrun altool
"""

import json
import logging
import os
import plistlib
import re
import shutil
from datetime import datetime, timezone
import subprocess
import time
from typing import Callable, Optional

from config.settings_loader import platform_block

logger = logging.getLogger(__name__)

# Valid iOS distribution channels (mapped to unified tracks)
# internal   -> TestFlight Internal Testing
# alpha/beta -> TestFlight External Testing
# production -> App Store Release
IOS_TRACK_MAP = {
    "internal": "testflight_internal",
    "alpha": "testflight_external",
    "beta": "testflight_external",
    "production": "appstore",
}

# Entitlement key -> (App Store Connect capabilityType, capability settings or None).
# The bundle ID must carry the capability, otherwise the App Store profile lacks the entitlement
# and exportArchive refuses to sign ("profile doesn't include the ... entitlement").
ENTITLEMENT_CAPABILITIES: dict[str, tuple[str, Optional[list]]] = {
    "com.apple.developer.applesignin": (
        "APPLE_ID_AUTH",
        [{"key": "APPLE_ID_AUTH_APP_CONSENT", "options": [{"key": "PRIMARY_APP_CONSENT"}]}],
    ),
    "com.apple.developer.game-center": ("GAME_CENTER", None),
    "aps-environment": ("PUSH_NOTIFICATIONS", None),
    "com.apple.developer.associated-domains": ("ASSOCIATED_DOMAINS", None),
}

# Entitlements every App Store profile carries on its own (no capability needed).
_BASE_PROFILE_ENTITLEMENTS = {
    "application-identifier", "com.apple.developer.team-identifier",
    "keychain-access-groups", "get-task-allow", "beta-reports-active",
}

# Where Xcode looks for installed provisioning profiles (Xcode 16+ first, then the legacy folder).
_PROFILE_DIRS = (
    os.path.join("~", "Library", "Developer", "Xcode", "UserData", "Provisioning Profiles"),
    os.path.join("~", "Library", "MobileDevice", "Provisioning Profiles"),
)


def read_entitlement_keys(path: str) -> set[str]:
    """Top-level keys of an .entitlements plist; empty set when the file does not exist."""
    if not os.path.isfile(path):
        return set()
    with open(path, "rb") as f:
        try:
            data = plistlib.load(f)
        except Exception as e:
            raise RuntimeError(f"Cannot parse entitlements file {path}") from e
    return set(data.keys()) if isinstance(data, dict) else set()



def _clear_old_ipas(folder: str) -> None:
    """Delete every .ipa an earlier export left in ``folder``.

    The exported file is named after CFBundleName, so renaming an app leaves
    the old IPA (with an already-uploaded build number) next to the new one,
    and picking "the first .ipa" could upload the stale one."""
    if not os.path.isdir(folder):
        return
    for name in os.listdir(folder):
        if name.endswith(".ipa"):
            os.remove(os.path.join(folder, name))


def _newest_ipa(folder: str) -> str:
    """The most recently written .ipa in ``folder`` ('' when there is none)."""
    if not os.path.isdir(folder):
        return ""
    ipas = [os.path.join(folder, n) for n in os.listdir(folder) if n.endswith(".ipa")]
    return max(ipas, key=os.path.getmtime) if ipas else ""

class AppleManager:
    def __init__(self, settings: dict):
        self.settings = settings
        # get_settings() is FLAT (sections merged); a raw settings.json has an "apple" section.
        apple_cfg = settings.get("apple") or settings
        self.key_id = apple_cfg.get("key_id", "")
        self.issuer_id = apple_cfg.get("issuer_id", "")
        self.key_file = apple_cfg.get("key_file", "") or settings.get("paths", {}).get("apple_key_file", "")
        self.team_id = apple_cfg.get("team_id", "N93RGMQBMG")
        self.fastlane_key_file = apple_cfg.get("fastlane_key_file", os.path.expanduser("~/keys/fastlane_api_key.json"))
        self.keychain_path = apple_cfg.get("keychain_path", os.path.expanduser("~/Library/Keychains/agb.keychain-db"))
        # Never a literal here (the repo is public): settings.json, else the private key file.
        self.keychain_password = apple_cfg.get("keychain_password", "")
        if not self.keychain_password:
            pw_file = apple_cfg.get("keychain_password_file", os.path.expanduser("~/keys/agb_keychain_password.txt"))
            try:
                with open(pw_file, encoding="utf-8") as f:
                    self.keychain_password = f.read().strip()
            except OSError:
                pass

    def is_configured(self) -> bool:
        """Check if Apple credentials and tools are available."""
        return bool(
            self.key_id
            and self.issuer_id
            and self.key_file
            and os.path.isfile(self.key_file)
        )

    def get_jwt_token(self) -> str:
        """Generate a short-lived (20 min) JWT for App Store Connect API."""
        if not self.is_configured():
            raise RuntimeError("Apple App Store Connect credentials not configured in settings.json")
        import jwt

        with open(self.key_file, "r", encoding="utf-8") as f:
            private_key = f.read()

        now = int(time.time())
        payload = {
            "iss": self.issuer_id,
            "exp": now + 1200,
            "aud": "appstoreconnect-v1",
        }
        token = jwt.encode(
            payload,
            private_key,
            algorithm="ES256",
            headers={"kid": self.key_id, "typ": "JWT"},
        )
        return token

    def _normalize_url(self, path: str) -> str:
        clean = path.lstrip('/')
        if clean.startswith("v2/"):  # newer endpoints (Game Center versions)
            return f"https://api.appstoreconnect.apple.com/{clean}"
        if clean.startswith("v1/"):
            clean = clean[3:]
        return f"https://api.appstoreconnect.apple.com/v1/{clean}"

    def api_get(self, path: str, params: Optional[dict] = None) -> dict:
        """Make an authenticated GET request to App Store Connect API."""
        import requests

        url = self._normalize_url(path)
        token = self.get_jwt_token()
        headers = {
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
        }
        resp = requests.get(url, headers=headers, params=params, timeout=30)
        resp.raise_for_status()
        return resp.json()

    def api_post(self, path: str, data: dict) -> dict:
        """Make an authenticated POST request to App Store Connect API."""
        import requests

        url = self._normalize_url(path)
        token = self.get_jwt_token()
        headers = {
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
        }
        resp = requests.post(url, headers=headers, json=data, timeout=30)
        resp.raise_for_status()
        if resp.status_code == 204 or not resp.content:
            return {}
        return resp.json()

    def api_patch(self, path: str, data: dict) -> dict:
        """Make an authenticated PATCH request to App Store Connect API."""
        import requests

        url = self._normalize_url(path)
        token = self.get_jwt_token()
        headers = {
            "Authorization": f"Bearer {token}",
            "Content-Type": "application/json",
        }
        resp = requests.patch(url, headers=headers, json=data, timeout=30)
        resp.raise_for_status()
        if resp.status_code == 204 or not resp.content:
            return {}
        return resp.json()

    def get_registered_bundle_ids(self) -> dict[str, str]:
        """Return mapping of identifier -> resource_id for registered bundle IDs."""
        try:
            res = self.api_get("bundleIds", params={"limit": 100})
            data = res.get("data", [])
            return {item["attributes"]["identifier"]: item["id"] for item in data}
        except Exception as e:
            logger.warning("[AppleManager] Failed to fetch bundle IDs: %s", e)
            return {}

    def ensure_bundle_id(self, identifier: str, name: str) -> Optional[str]:
        """Ensure bundle ID exists in Apple Developer portal. Returns resource ID."""
        existing = self.get_registered_bundle_ids()
        if identifier in existing:
            return existing[identifier]

        payload = {
            "data": {
                "type": "bundleIds",
                "attributes": {
                    "identifier": identifier,
                    "name": name[:50],  # Apple limit
                    "platform": "UNIVERSAL",
                },
            }
        }
        try:
            resp = self.api_post("bundleIds", payload)
            res_id = resp.get("data", {}).get("id")
            logger.info("[AppleManager] Registered bundle ID %s (id=%s)", identifier, res_id)
            return res_id
        except Exception as e:
            logger.error("[AppleManager] Error registering bundle ID %s: %s", identifier, e)
            return None

    def ensure_bundle_capabilities(self, bundle_resource_id: str, entitlement_keys: set[str],
                                   log: Optional[Callable[[str], None]] = None) -> tuple[bool, bool]:
        """Enable on the bundle ID every capability the app's entitlements need.

        Returns (ok, changed). changed=True means a capability was just added, so any existing
        App Store profile is stale and must be regenerated."""
        say = log or (lambda m: logger.info("[AppleManager] %s", m))
        wanted = {ENTITLEMENT_CAPABILITIES[k] for k in entitlement_keys
                  if k in ENTITLEMENT_CAPABILITIES}
        unmapped = entitlement_keys - set(ENTITLEMENT_CAPABILITIES) - _BASE_PROFILE_ENTITLEMENTS
        if unmapped:
            say(f"Entitlements not managed automatically (enable them on the bundle ID by hand): "
                f"{', '.join(sorted(unmapped))}")
        if not wanted:
            return True, False
        try:
            res = self.api_get(f"bundleIds/{bundle_resource_id}/bundleIdCapabilities",
                               params={"limit": 200})
        except Exception as e:
            say(f"Could not read bundle ID capabilities: {e}")
            return False, False
        have = {item.get("attributes", {}).get("capabilityType") for item in res.get("data", [])}
        changed = False
        for cap_type, settings in sorted(wanted, key=lambda c: c[0]):
            if cap_type in have:
                continue
            attrs: dict = {"capabilityType": cap_type}
            if settings:
                attrs["settings"] = settings
            payload = {"data": {
                "type": "bundleIdCapabilities",
                "attributes": attrs,
                "relationships": {"bundleId": {"data": {"type": "bundleIds", "id": bundle_resource_id}}},
            }}
            try:
                self.api_post("bundleIdCapabilities", payload)
            except Exception as e:
                detail = getattr(getattr(e, "response", None), "text", "") or str(e)
                say(f"Could not enable {cap_type} on the bundle ID: {detail[-300:]}")
                return False, changed
            say(f"Enabled {cap_type} capability on the bundle ID")
            changed = True
        return True, changed

    @staticmethod
    def installed_appstore_profiles(identifier: str) -> list[dict]:
        """Installed, unexpired App Store distribution profiles for bundle ID [identifier], newest
        first, as {created, path, name, uuid, entitlements}. Matched on the application identifier,
        not the name: `sigh --force` names a regenerated profile "<id> AppStore <timestamp>" when
        the plain name is still taken on the portal."""
        found = []
        now = datetime.now(timezone.utc).replace(tzinfo=None)  # plist dates are naive UTC
        for d in _PROFILE_DIRS:
            d = os.path.expanduser(d)
            if not os.path.isdir(d):
                continue
            for fn in os.listdir(d):
                if not fn.endswith(".mobileprovision"):
                    continue
                path = os.path.join(d, fn)
                res = subprocess.run(["security", "cms", "-D", "-i", path],
                                     capture_output=True, timeout=30)
                if res.returncode != 0:
                    continue
                try:
                    data = plistlib.loads(res.stdout)
                except Exception:
                    logger.warning("[AppleManager] Unreadable provisioning profile %s", fn)
                    continue
                ents = data.get("Entitlements") or {}
                app_id = str(ents.get("application-identifier", ""))
                if "." not in app_id or app_id.split(".", 1)[1] != identifier:
                    continue
                # Development / ad hoc / enterprise profiles cannot sign an App Store export.
                if (data.get("ProvisionedDevices") or data.get("ProvisionsAllDevices")
                        or ents.get("get-task-allow")):
                    continue
                expires = data.get("ExpirationDate")
                if expires is not None and expires <= now:
                    continue
                created = data.get("CreationDate")
                if created is None:
                    continue
                found.append({"created": created, "path": path, "name": data.get("Name", ""),
                              "uuid": data.get("UUID", ""), "entitlements": set(ents.keys())})
        found.sort(key=lambda p: p["created"], reverse=True)
        return found

    def ensure_provisioning_profile(self, identifier: str, required_entitlements: Optional[set[str]] = None,
                                    force: bool = False,
                                    log: Optional[Callable[[str], None]] = None) -> Optional[str]:
        """Download or create the App Store provisioning profile using Fastlane sigh.

        When the newest installed profile lacks one of [required_entitlements] (a capability was
        added after it was made) or [force] is set, the profile is regenerated. Returns the UUID
        of the newest App Store profile for [identifier] (export must pin it: older profiles with
        the same name stay installed), or None (logged) when no usable profile exists."""
        say = log or (lambda m: logger.info("[AppleManager] %s", m))
        fastlane_key = self.fastlane_key_file
        if not os.path.isfile(fastlane_key):
            say(f"Fastlane key file not found at {fastlane_key}")
            return None

        needed = {k for k in (required_entitlements or set()) if k in ENTITLEMENT_CAPABILITIES}
        if not force and needed:
            installed = self.installed_appstore_profiles(identifier)
            if installed and not needed <= installed[0]["entitlements"]:
                missing = needed - installed[0]["entitlements"]
                say(f"Profile '{installed[0]['name']}' lacks {', '.join(sorted(missing))}; regenerating")
                force = True

        cmd = [
            "fastlane", "sigh",
            "--app_identifier", identifier,
            "--api_key_path", fastlane_key,
            "--skip_install", "false",
        ]
        if force:
            cmd.append("--force")
        try:
            res = subprocess.run(cmd, capture_output=True, text=True, timeout=180)
        except Exception as e:
            say(f"Failed to run fastlane sigh: {e}")
            return None
        if res.returncode != 0:
            say(f"fastlane sigh returned {res.returncode}: {(res.stderr or res.stdout)[-500:]}")
            return None
        # Clean up the .mobileprovision sigh also drops in the working dir (it is installed already)
        for f in os.listdir("."):
            if f.endswith(".mobileprovision") and identifier in f:
                try:
                    os.remove(f)
                except OSError as e:
                    logger.warning("[AppleManager] Could not remove %s: %s", f, e)

        installed = self.installed_appstore_profiles(identifier)
        if not installed:
            say(f"No App Store provisioning profile for {identifier} is installed after sigh")
            return None
        newest = installed[0]
        if not needed <= newest["entitlements"]:
            missing = needed - newest["entitlements"]
            say(f"Profile '{newest['name']}' still lacks {', '.join(sorted(missing))} after sigh")
            return None
        logger.info("[AppleManager] Provisioning profile '%s' (%s) ready for %s",
                    newest["name"], newest["uuid"], identifier)
        return newest["uuid"]

    @staticmethod
    def pin_export_profile(export_plist: str, identifier: str, profile_uuid: str) -> None:
        """Point ExportOptions.plist at the profile by UUID. A name is ambiguous when an older
        profile with that name is still installed: exportArchive then picks the stale one and
        fails with "profile doesn't include the ... entitlement"."""
        try:
            with open(export_plist, "rb") as f:
                opts = plistlib.load(f)
        except Exception as e:
            raise RuntimeError(f"Cannot read {export_plist}") from e
        opts.setdefault("provisioningProfiles", {})[identifier] = profile_uuid
        with open(export_plist, "wb") as f:
            plistlib.dump(opts, f)

    def sync_ios_project(self, project_path: str, bundle_id: str, app_name: Optional[str] = None) -> bool:
        """Update Xcode project configuration for the bundle ID, team ID, and export options."""
        pbxproj = os.path.join(project_path, "ios", "Runner.xcodeproj", "project.pbxproj")
        if not os.path.isfile(pbxproj):
            return False

        with open(pbxproj, "r", encoding="utf-8") as f:
            content = f.read()

        changed = False

        # 1. Update PRODUCT_BUNDLE_IDENTIFIER
        # Match runner targets (exclude RunnerTests)
        def _replace_bundle_id(match):
            nonlocal changed
            indent = match.group(1)
            replacement = f"{indent}PRODUCT_BUNDLE_IDENTIFIER = {bundle_id};"
            # Add DEVELOPMENT_TEAM only when this buildSettings block lacks it; adding it
            # unconditionally stacked one more duplicate line per build.
            block_start = content.rfind("buildSettings = {", 0, match.start())
            if "DEVELOPMENT_TEAM = " not in content[block_start:match.start()]:
                replacement = f"{indent}DEVELOPMENT_TEAM = {self.team_id};\n" + replacement
            if replacement != match.group(0):
                changed = True
            return replacement

        # Replace standard com.example.<something> or old package name
        old_pattern = r"^(\t+)PRODUCT_BUNDLE_IDENTIFIER = (?!.*RunnerTests)[\w\.\-]+;"
        if re.search(old_pattern, content, flags=re.MULTILINE):
            content = re.sub(old_pattern, _replace_bundle_id, content, flags=re.MULTILINE)

        # iPhone only (2026-11-24): our games are phone games; declaring iPad (Flutter's default
        # "1,2") makes Apple require iPad screenshots and iPad review.
        if re.search(r'TARGETED_DEVICE_FAMILY = "?1,2"?;', content):
            content = re.sub(r'TARGETED_DEVICE_FAMILY = "?1,2"?;', 'TARGETED_DEVICE_FAMILY = 1;', content)
            changed = True

        # Ensure DEVELOPMENT_TEAM is present in target build settings if not already
        if f"DEVELOPMENT_TEAM = {self.team_id};" not in content:
            content = re.sub(
                r"^(\t+)(PRODUCT_BUNDLE_IDENTIFIER = .*RunnerTests;)",
                r"\1\2",
                content,
                flags=re.MULTILINE,
            )
            # Add team ID to all Runner configurations
            content = re.sub(
                r"^(\t+)(PRODUCT_NAME = \"\$\(TARGET_NAME\)\";)",
                f"\\1DEVELOPMENT_TEAM = {self.team_id};\n\\1\\2",
                content,
                flags=re.MULTILINE,
            )
            changed = True

        if changed:
            with open(pbxproj, "w", encoding="utf-8") as f:
                f.write(content)
            logger.info("[AppleManager] Updated %s with bundle_id=%s, team=%s", pbxproj, bundle_id, self.team_id)

        # 2. Write ios/ExportOptions.plist
        export_plist_path = os.path.join(project_path, "ios", "ExportOptions.plist")
        profile_name = f"{bundle_id} AppStore"
        plist_content = f"""<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key>
    <string>app-store-connect</string>
    <key>teamID</key>
    <string>{self.team_id}</string>
    <key>signingStyle</key>
    <string>manual</string>
    <key>signingCertificate</key>
    <string>Apple Distribution</string>
    <key>provisioningProfiles</key>
    <dict>
        <key>{bundle_id}</key>
        <string>{profile_name}</string>
    </dict>
    <key>uploadSymbols</key>
    <true/>
</dict>
</plist>
"""
        with open(export_plist_path, "w", encoding="utf-8") as f:
            f.write(plist_content)

        # 3. Ensure Podfile minimum iOS platform is at least 16.0
        podfile = os.path.join(project_path, "ios", "Podfile")
        if os.path.isfile(podfile):
            with open(podfile, "r", encoding="utf-8") as f:
                pod_content = f.read()
            if "platform :ios" not in pod_content or "# platform :ios" in pod_content or "platform :ios, '12" in pod_content or "platform :ios, '13" in pod_content or "platform :ios, '14" in pod_content or "platform :ios, '15" in pod_content:
                pod_content = re.sub(r"#?\s*platform :ios,\s*'[^']*'", "platform :ios, '16.0'", pod_content)
                if "platform :ios" not in pod_content:
                    pod_content = "platform :ios, '16.0'\n" + pod_content
                with open(podfile, "w", encoding="utf-8") as f:
                    f.write(pod_content)

        # 4. Info.plist: purpose strings + AdMob id (2026-11-23). Apple silently drops an upload
        #    (ITMS-90683 e-mail) when a linked SDK references a privacy API without its purpose
        #    string, even if the app never calls it; google_mobile_ads crashes at launch without
        #    GADApplicationIdentifier.
        self.ensure_info_plist(project_path)
        # 5. App icon: never ship Flutter's default (2026-11-24, every Flutter app went to
        #    TestFlight with the Flutter logo because the template's 1024 icon counted as "present").
        self.ensure_ios_icon(project_path)

        return True

    FLUTTER_DEFAULT_ICON_MD5 = "c785f8932297af4acd5f5ccb7630f01c"

    def _icon_source(self, project_path: str) -> str:
        cands = ["store_icon_1024.png"]
        pub = os.path.join(project_path, "pubspec.yaml")
        if os.path.isfile(pub):
            m = re.search(r'image_path(?:_ios)?\s*:\s*["\']?([^"\'\n]+)', open(pub, encoding="utf-8").read())
            if m:
                cands.append(m.group(1).strip())
        cands += ["store/icon_512.png", "store/art/icon_512.png", "assets/icon.png", "assets/icons/icon.png",
                  "assets/images/icon.png", "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png"]
        for c in cands:
            p = os.path.join(project_path, c)
            if os.path.isfile(p):
                return p
        return ""

    def ensure_ios_icon(self, project_path: str) -> bool:
        import hashlib
        icon_dir = os.path.join(project_path, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset")
        big = os.path.join(icon_dir, "Icon-App-1024x1024@1x.png")
        contents = os.path.join(icon_dir, "Contents.json")
        if not (os.path.isfile(big) and os.path.isfile(contents)):
            return False
        if hashlib.md5(open(big, "rb").read()).hexdigest() != self.FLUTTER_DEFAULT_ICON_MD5:
            return False  # already the game's icon
        src = self._icon_source(project_path)
        if not src:
            logger.warning("[AppleManager] %s still has Flutter's default iOS icon and no icon source", project_path)
            return False
        # flatten (App Store icons must not have alpha) at 1024, then every size Contents.json lists
        tmp_jpg = os.path.join(icon_dir, "_src.jpg")
        master = os.path.join(icon_dir, "_master.png")
        subprocess.run(["sips", "-z", "1024", "1024", "-s", "format", "jpeg", "-s", "formatOptions", "100", src,
                        "--out", tmp_jpg], capture_output=True)
        subprocess.run(["sips", "-s", "format", "png", tmp_jpg, "--out", master], capture_output=True)
        with open(contents, encoding="utf-8") as f:
            images = json.load(f).get("images", [])
        for im in images:
            fn = im.get("filename")
            if not fn:
                continue
            px = int(round(float(im["size"].split("x")[0]) * int(im["scale"].rstrip("x"))))
            subprocess.run(["sips", "-z", str(px), str(px), master, "--out", os.path.join(icon_dir, fn)],
                           capture_output=True)
        for t in (tmp_jpg, master):
            try:
                os.remove(t)
            except OSError:
                pass
        logger.info("[AppleManager] iOS icon set rebuilt from %s", src)
        return True

    PURPOSE_STRINGS = {
        "NSPhotoLibraryUsageDescription": "This app does not read your photo library.",
        "NSPhotoLibraryAddUsageDescription": "This app may save an image you choose to share to your photo library.",
        "NSCameraUsageDescription": "This app does not use the camera.",
        "NSMicrophoneUsageDescription": "This app does not record audio.",
        "NSLocationWhenInUseUsageDescription": "This app does not use your location.",
        "NSBluetoothAlwaysUsageDescription": "This app does not use Bluetooth.",
    }
    # We never ask for App Tracking Transparency. If this key is in the binary, App Store Connect
    # requires "tracking" privacy declarations, so it is removed (2026-11-24).
    REMOVE_KEYS = ("NSUserTrackingUsageDescription",)
    # Google's published sample iOS AdMob app id: shows test ads only. Only a fallback when a
    # project sets no GADApplicationIdentifier at all; the games set their own (Flutter:
    # $(ADMOB_APP_ID) from ios/Flutter/*.xcconfig; Godot: admob/general/ios/app_id).
    ADMOB_SAMPLE_IOS_APP_ID = "ca-app-pub-3940256099942544~1458002511"
    # Google's SKAdNetwork list for AdMob on iOS: Google's own id first, then Google's published
    # third-party buyers (developers.google.com/admob/ios/3p-skadnetworks, copied 2026-11-24).
    ADMOB_SKADNETWORK_IDS = [
        "cstr6suwn9.skadnetwork", "4fzdc2evr5.skadnetwork", "2fnua5tdw4.skadnetwork", "ydx93a7ass.skadnetwork", "p78axxw29g.skadnetwork",
        "v72qych5uu.skadnetwork", "ludvb6z3bs.skadnetwork", "cp8zw746q7.skadnetwork", "3sh42y64q3.skadnetwork", "c6k4g5qg8m.skadnetwork",
        "s39g8k73mm.skadnetwork", "wg4vff78zm.skadnetwork", "3qy4746246.skadnetwork", "f38h382jlk.skadnetwork", "hs6bdukanm.skadnetwork",
        "mlmmfzh3r3.skadnetwork", "v4nxqhlyqp.skadnetwork", "wzmmz9fp6w.skadnetwork", "su67r6k2v3.skadnetwork", "yclnxrl5pm.skadnetwork",
        "t38b2kh725.skadnetwork", "7ug5zh24hu.skadnetwork", "gta9lk7p23.skadnetwork", "vutu7akeur.skadnetwork", "y5ghdn5j9k.skadnetwork",
        "v9wttpbfk9.skadnetwork", "n38lu8286q.skadnetwork", "47vhws6wlr.skadnetwork", "kbd757ywx3.skadnetwork", "9t245vhmpl.skadnetwork",
        "a2p9lx4jpn.skadnetwork", "22mmun2rn5.skadnetwork", "44jx6755aq.skadnetwork", "k674qkevps.skadnetwork", "4468km3ulz.skadnetwork",
        "2u9pt9hc89.skadnetwork", "8s468mfl3y.skadnetwork", "klf5c3l5u5.skadnetwork", "ppxm28t8ap.skadnetwork", "kbmxgpxpgc.skadnetwork",
        "uw77j35x4d.skadnetwork", "578prtvx9j.skadnetwork", "4dzt52r2t5.skadnetwork", "tl55sbb4fm.skadnetwork", "c3frkrj4fj.skadnetwork",
        "e5fvkxwrpn.skadnetwork", "8c4e2ghe7u.skadnetwork", "3rd42ekr43.skadnetwork", "97r2b46745.skadnetwork", "3qcr597p9d.skadnetwork",
    ]

    def admob_skadnetwork_plist_xml(self) -> str:
        """SKAdNetworkItems as one-line plist XML (for Godot's additional_plist_content)."""
        return "<key>SKAdNetworkItems</key><array>" + "".join(
            f"<dict><key>SKAdNetworkIdentifier</key><string>{sk}</string></dict>"
            for sk in self.ADMOB_SKADNETWORK_IDS) + "</array>"

    @staticmethod
    def godot_uses_admob(project_path: str) -> bool:
        try:
            pg = open(os.path.join(project_path, "project.godot"), encoding="utf-8").read()
        except OSError:
            return False
        return "addons/admob/plugin.cfg" in pg or "addons/AdmobPlugin" in pg

    GODOT_PRIVACY = {
        "privacy/camera_usage_description": "This game does not use the camera.",
        "privacy/microphone_usage_description": "This game does not record audio.",
        "privacy/photolibrary_usage_description": "This game does not read your photo library.",
    }

    def ensure_godot_ios_preset(self, project_path: str, bundle_id: str) -> tuple[str, str]:
        """Make sure a Godot project has an 'iOS' export preset (export_project_only, App Store
        team, purpose strings, flat 1024 icon) and that its version follows the Android preset.
        Returns (scheme, export_path)."""
        p = os.path.join(project_path, "export_presets.cfg")
        with open(p, encoding="utf-8") as f:
            s = f.read()
        ver = (re.search(r'^version/name="([^"]*)"', s, re.M) or [None, "1.0.0"])[1]
        code = (re.search(r'^version/code=(\d+)', s, re.M) or [None, "1"])[1]
        name_m = re.search(r'^config/name="([^"]*)"', open(os.path.join(project_path, "project.godot"), encoding="utf-8").read(), re.M)
        scheme = re.sub(r"[^A-Za-z0-9]", "", name_m.group(1) if name_m else "Game") or "Game"
        if 'platform="iOS"' not in s:
            idx = max(int(x) for x in re.findall(r'^\[preset\.(\d+)\]', s, re.M)) + 1
            excl = (re.search(r'^exclude_filter="([^"]*)"', s, re.M) or [None, ""])[1]
            excl = ", ".join(x for x in excl.split(", ") if x and "admob/ios" not in x)
            inc = (re.search(r'^include_filter="([^"]*)"', s, re.M) or [None, ""])[1]
            s = s.rstrip() + f'''

[preset.{idx}]

name="iOS"
platform="iOS"
runnable=true
advanced_options=false
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter="{inc}"
exclude_filter="{excl}"
export_path="build/ios/{scheme}.ipa"
patches=PackedStringArray()
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.{idx}.options]

custom_template/debug=""
custom_template/release=""
architectures/arm64=true
application/app_store_team_id="{self.team_id}"
application/export_method_debug=1
application/export_method_release=0
application/bundle_identifier="{bundle_id}"
application/signature=""
application/short_version="{ver}"
application/version="{code}"
application/min_ios_version="16.0"
application/export_project_only=true
application/delete_old_export_files_unconditionally=true
application/additional_plist_content="<key>ITSAppUsesNonExemptEncryption</key><false/>"
user_data/accessible_from_files_app=false
user_data/accessible_from_itunes_sharing=false
privacy/camera_usage_description=""
privacy/microphone_usage_description=""
privacy/photolibrary_usage_description=""
icons/icon_1024x1024="res://build_ios_icon_1024.png"
storyboard/image_scale_mode=0
storyboard/use_launch_screen_storyboard=true
'''
        # keep the iOS version in step with Android, fill empty purpose strings
        export_path = f"build/ios/{scheme}.ipa"
        sections = re.split(r'(?m)^(?=\[preset\.)', s)
        ios_idx = None
        for sec in sections:
            hm = re.match(r'\[preset\.(\d+)\]', sec)
            if hm and 'platform="iOS"' in sec:
                ios_idx = hm.group(1)
                export_path = (re.search(r'^export_path="([^"]*)"', sec, re.M) or [None, export_path])[1] or export_path
        if ios_idx is not None:
            for i, sec in enumerate(sections):
                if sec.startswith(f"[preset.{ios_idx}.options]"):
                    sec = re.sub(r'^application/short_version=.*$', f'application/short_version="{ver}"', sec, flags=re.M)
                    sec = re.sub(r'^application/version=.*$', f'application/version="{code}"', sec, flags=re.M)
                    for k, v in self.GODOT_PRIVACY.items():
                        sec = re.sub(rf'^{re.escape(k)}=""$', f'{k}="{v}"', sec, flags=re.M)
                    # AdMob games: Google's SKAdNetwork list in the Info.plist (refreshed every build)
                    if self.godot_uses_admob(project_path):
                        skad = self.admob_skadnetwork_plist_xml()
                        m = re.search(r'^application/additional_plist_content="(.*)"$', sec, flags=re.M)
                        if m:
                            extra = re.sub(r"<key>SKAdNetworkItems</key><array>.*?</array>", "", m.group(1))
                            line = f'application/additional_plist_content="{extra}{skad}"'
                            sec = sec[:m.start()] + line + sec[m.end():]
                        else:
                            sec = sec.replace("\napplication/bundle_identifier=",
                                              f'\napplication/additional_plist_content="{skad}"\napplication/bundle_identifier=', 1)
                    # iPhone only (0); Godot's default 2 = iPhone + iPad
                    if re.search(r'^application/targeted_device_family=', sec, flags=re.M):
                        sec = re.sub(r'^application/targeted_device_family=.*$', 'application/targeted_device_family=0', sec, flags=re.M)
                    else:
                        sec = sec.replace("\napplication/bundle_identifier=", "\napplication/targeted_device_family=0\napplication/bundle_identifier=", 1)
                    sections[i] = sec
            s = "".join(sections)
        with open(p, "w", encoding="utf-8") as f:
            f.write(s if s.endswith("\n") else s + "\n")
        # flat 1024 icon from the project icon when the preset points at the generated one
        if "res://build_ios_icon_1024.png" in s:
            icon_m = re.search(r'^config/icon="res://([^"]+)"', open(os.path.join(project_path, "project.godot"), encoding="utf-8").read(), re.M)
            src = os.path.join(project_path, icon_m.group(1)) if icon_m else ""
            if src.endswith(".svg") or not os.path.isfile(src):
                for cand in ("store/icon_512.png", "store/art/icon_512.png", "icon_512.png", "icon.png"):
                    if os.path.isfile(os.path.join(project_path, cand)):
                        src = os.path.join(project_path, cand)
                        break
            out = os.path.join(project_path, "build_ios_icon_1024.png")
            if os.path.isfile(src) and not os.path.isfile(out):
                tmp = os.path.join(project_path, "build", "ios_icon_tmp.jpg")
                os.makedirs(os.path.dirname(tmp), exist_ok=True)
                subprocess.run(["sips", "-z", "1024", "1024", "-s", "format", "jpeg", src, "--out", tmp], capture_output=True)
                subprocess.run(["sips", "-s", "format", "png", tmp, "--out", out], capture_output=True)
        return os.path.splitext(os.path.basename(export_path))[0], export_path

    def build_godot_ipa(self, project_path: str, bundle_id: str, app_name: str, godot_bin: str,
                        log_callback: Optional[Callable[[str], None]] = None) -> tuple[bool, str, str]:
        """Godot -> Xcode project -> unsigned archive -> App Store signed IPA (automatic signing
        through the App Store Connect API key, no devices or Apple ID needed)."""
        refused = platform_block("apple")
        if refused:
            return False, "", refused
        logs: list[str] = []

        def _log(msg: str):
            logs.append(msg)
            if log_callback:
                log_callback(msg)

        self.unlock_keychain()
        self.ensure_bundle_id(bundle_id, app_name)
        scheme, export_path = self.ensure_godot_ios_preset(project_path, bundle_id)
        ios_dir = os.path.join(project_path, os.path.dirname(export_path))
        shutil.rmtree(ios_dir, ignore_errors=True)
        os.makedirs(ios_dir, exist_ok=True)
        _log(f"Exporting Godot iOS project ({scheme})...")
        res = subprocess.run([godot_bin, "--headless", "--path", project_path, "--export-release", "iOS", export_path],
                             cwd=project_path, capture_output=True, text=True, timeout=900)
        xcodeproj = os.path.join(ios_dir, f"{scheme}.xcodeproj")
        if not os.path.isdir(xcodeproj):
            return False, "", "\n".join(logs) + "\nGodot iOS export failed:\n" + (res.stdout + res.stderr)[-3000:]
        archive = os.path.join(ios_dir, f"{scheme}.xcarchive")
        _log("Archiving iOS release...")
        a = subprocess.run(["xcodebuild", "archive", "-project", xcodeproj, "-scheme", scheme,
                            "-configuration", "Release", "-destination", "generic/platform=iOS",
                            "-archivePath", archive, f"DEVELOPMENT_TEAM={self.team_id}",
                            "CODE_SIGNING_ALLOWED=NO", "-quiet"],
                           cwd=project_path, capture_output=True, text=True, timeout=1800)
        if a.returncode != 0:
            return False, "", "\n".join(logs) + "\nxcodebuild archive failed:\n" + (a.stdout + a.stderr)[-3000:]
        # Capabilities: the archive is unsigned, so the entitlements Godot wrote (Game Center via the
        # preset's entitlements/game_center, ...) would vanish at export. Same fix as the Flutter path.
        godot_ent = os.path.join(ios_dir, scheme, f"{scheme}.entitlements")
        if not self.embed_entitlements(project_path, archive, _log, entitlements_path=godot_ent):
            return False, "", "\n".join(logs)
        opts = os.path.join(ios_dir, "ExportOptions.plist")
        with open(opts, "w", encoding="utf-8") as f:
            f.write(f'''<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict><key>method</key><string>app-store-connect</string><key>teamID</key><string>{self.team_id}</string>
<key>signingStyle</key><string>automatic</string><key>destination</key><string>export</string><key>uploadSymbols</key><true/></dict></plist>
''')
        _log("Exporting signed IPA...")
        self.unlock_keychain()
        out_dir = os.path.join(ios_dir, "ipa")
        _clear_old_ipas(out_dir)
        e = subprocess.run(["xcodebuild", "-exportArchive", "-archivePath", archive, "-exportPath", out_dir,
                            "-exportOptionsPlist", opts, "-allowProvisioningUpdates",
                            "-authenticationKeyPath", self.key_file, "-authenticationKeyID", self.key_id,
                            "-authenticationKeyIssuerID", self.issuer_id],
                           cwd=project_path, capture_output=True, text=True, timeout=900)
        ipa = _newest_ipa(out_dir)
        if e.returncode != 0 or not ipa:
            return False, "", "\n".join(logs) + "\nexportArchive failed:\n" + (e.stdout + e.stderr)[-3000:]
        _log(f"IPA successfully built: {ipa}")
        return True, ipa, "\n".join(logs)

    def ensure_info_plist(self, project_path: str) -> bool:
        import plistlib
        info = os.path.join(project_path, "ios", "Runner", "Info.plist")
        if not os.path.isfile(info):
            return False
        with open(info, "rb") as f:
            data = plistlib.load(f)
        changed = False
        for key, text in self.PURPOSE_STRINGS.items():
            if not str(data.get(key, "")).strip():
                data[key] = text
                changed = True
        for key in self.REMOVE_KEYS:
            if key in data:
                del data[key]
                changed = True
        if "ITSAppUsesNonExemptEncryption" not in data:
            data["ITSAppUsesNonExemptEncryption"] = False
            changed = True
        pubspec = os.path.join(project_path, "pubspec.yaml")
        uses_admob = os.path.isfile(pubspec) and "google_mobile_ads" in open(pubspec, encoding="utf-8").read()
        if uses_admob and not str(data.get("GADApplicationIdentifier", "")).strip():
            data["GADApplicationIdentifier"] = self.ADMOB_SAMPLE_IOS_APP_ID
            changed = True
        if uses_admob:
            # SKAdNetwork: Google's own network id (required for AdMob attribution on iOS)
            items = data.get("SKAdNetworkItems") or []
            have = {str(i.get("SKAdNetworkIdentifier", "")).lower() for i in items if isinstance(i, dict)}
            for sk in self.ADMOB_SKADNETWORK_IDS:
                if sk not in have:
                    items.append({"SKAdNetworkIdentifier": sk})
                    changed = True
            data["SKAdNetworkItems"] = items
        if changed:
            with open(info, "wb") as f:
                plistlib.dump(data, f)
            logger.info("[AppleManager] Info.plist purpose strings/AdMob id ensured for %s", project_path)
        return changed

    def unlock_keychain(self) -> bool:
        """Unlock the keychain so headless codesign succeeds without GUI prompt."""
        if os.path.isfile(self.keychain_path):
            try:
                subprocess.run(["security", "unlock-keychain", "-p", self.keychain_password, self.keychain_path],
                               capture_output=True, timeout=10)
                subprocess.run(["security", "set-key-partition-list", "-S", "apple-tool:,apple:,codesign:",
                                "-s", "-k", self.keychain_password, self.keychain_path],
                               capture_output=True, timeout=15)
                return True
            except Exception as e:
                logger.warning("[AppleManager] Failed to unlock keychain: %s", e)
        return False

    def build_ipa(self, project_path: str, bundle_id: str, app_name: str,
                  log_callback: Optional[Callable[[str], None]] = None) -> tuple[bool, str, str]:
        """Build release IPA using xcodebuild (archive + exportArchive).

        Returns: (success: bool, ipa_path: str, log_output: str)
        """
        refused = platform_block("apple")
        if refused:
            return False, "", refused
        logs: list[str] = []

        def _log(msg: str):
            logs.append(msg)
            if log_callback:
                log_callback(msg)

        self.unlock_keychain()
        self.sync_ios_project(project_path, bundle_id, app_name)

        # Capabilities -> bundle ID -> profile. The manual-signing export needs an App Store
        # profile that carries every entitlement in Runner.entitlements (e.g. Sign in with Apple).
        try:
            ent_keys = read_entitlement_keys(os.path.join(project_path, "ios", "Runner", "Runner.entitlements"))
        except RuntimeError as e:
            _log(str(e))
            return False, "", "\n".join(logs)
        bundle_res_id = self.ensure_bundle_id(bundle_id, app_name)
        if not bundle_res_id:
            _log(f"Bundle ID {bundle_id} is not registered and could not be created")
            return False, "", "\n".join(logs)
        caps_ok, caps_changed = self.ensure_bundle_capabilities(bundle_res_id, ent_keys, _log)
        if not caps_ok:
            return False, "", "\n".join(logs)
        profile_uuid = self.ensure_provisioning_profile(bundle_id, ent_keys, force=caps_changed, log=_log)
        if not profile_uuid:
            _log(f"App Store provisioning profile for {bundle_id} is not ready")
            return False, "", "\n".join(logs)

        workspace = os.path.join(project_path, "ios", "Runner.xcworkspace")
        archive_path = os.path.join(project_path, "build", "ios", "Runner.xcarchive")
        export_path = os.path.join(project_path, "build", "ios", "ipa")
        export_plist = os.path.join(project_path, "ios", "ExportOptions.plist")
        os.makedirs(export_path, exist_ok=True)
        try:
            self.pin_export_profile(export_plist, bundle_id, profile_uuid)
        except RuntimeError as e:
            _log(str(e))
            return False, "", "\n".join(logs)

        # Step 0: Ensure Flutter Generated.xcconfig matches pubspec.yaml
        pubspec = os.path.join(project_path, "pubspec.yaml")
        if os.path.isfile(pubspec):
            _log("Syncing Flutter iOS configuration (flutter build ios --config-only)...")
            flutter_bin = self.settings.get("engines", {}).get("flutter_path") or self.settings.get("flutter_path") or "flutter"
            res_flutter = subprocess.run([flutter_bin, "build", "ios", "--config-only"],
                                         cwd=project_path, capture_output=True, text=True, timeout=300)
            if res_flutter.returncode != 0:
                _log(f"Flutter config warning: {res_flutter.stderr[:200]}")

        # Step 1: Run pod install if needed
        podfile = os.path.join(project_path, "ios", "Podfile")
        if os.path.isfile(podfile):
            _log("Running pod install...")
            res = subprocess.run(["pod", "install"], cwd=os.path.join(project_path, "ios"),
                                 capture_output=True, text=True, timeout=300)
            if res.returncode != 0:
                # CocoaPods reports its errors on stdout; archiving without a completed
                # install only fails later with an opaque "Check Pods Manifest.lock" error.
                output = (res.stdout + "\n" + res.stderr).strip()
                _log(f"pod install failed (exit {res.returncode}): {output[-1500:]}")
                return False, "", "\n".join(logs)
            if not os.path.isfile(os.path.join(project_path, "ios", "Pods", "Manifest.lock")):
                _log("pod install finished but ios/Pods/Manifest.lock is missing")
                return False, "", "\n".join(logs)

        # Step 2: Archive workspace with CODE_SIGNING_ALLOWED=NO
        _log("Archiving iOS release...")
        archive_cmd = [
            "xcodebuild", "archive",
            "-workspace", workspace,
            "-scheme", "Runner",
            "-configuration", "Release",
            "-destination", "generic/platform=iOS",
            "-archivePath", archive_path,
            "CODE_SIGNING_ALLOWED=NO",
        ]
        proc = subprocess.run(archive_cmd, cwd=project_path, capture_output=True, text=True, timeout=900)
        if proc.returncode != 0:
            err = proc.stderr or proc.stdout
            _log(f"xcodebuild archive failed: {err[-500:]}")
            return False, "", "\n".join(logs) + "\n" + err

        # Step 2b: capabilities. The archive is built unsigned, and exportArchive keeps only the
        # entitlements the archived app is signed with (it re-signs with the profile and drops the
        # rest), so Sign in with Apple / Game Center would vanish from the IPA. Signing the archived
        # app ad hoc with the project's entitlements carries them into the export.
        if not self.embed_entitlements(project_path, archive_path, _log):
            return False, "", "\n".join(logs)

        # Step 3: Export archive to signed IPA using ExportOptions.plist
        _log("Exporting signed IPA...")
        self.unlock_keychain()
        _clear_old_ipas(export_path)
        export_cmd = [
            "xcodebuild", "-exportArchive",
            "-archivePath", archive_path,
            "-exportPath", export_path,
            "-exportOptionsPlist", export_plist,
        ]
        proc_export = subprocess.run(export_cmd, cwd=project_path, capture_output=True, text=True, timeout=600)
        if proc_export.returncode != 0:
            err = proc_export.stderr or proc_export.stdout
            _log(f"xcodebuild exportArchive failed: {err[-500:]}")
            return False, "", "\n".join(logs) + "\n" + err

        # Step 4: Find the generated .ipa file
        ipa_path = _newest_ipa(export_path)
        if not ipa_path:
            return False, "", "No .ipa file generated in " + export_path
        _log(f"IPA successfully built: {ipa_path}")
        return True, ipa_path, "\n".join(logs)

    @staticmethod
    def embed_entitlements(project_path: str, archive_path: str,
                           log: Optional[Callable[[str], None]] = None,
                           entitlements_path: Optional[str] = None) -> bool:
        """Ad hoc signs the archived .app with ios/Runner/Runner.entitlements (Flutter) or
        [entitlements_path] (Godot: <export dir>/<scheme>/<scheme>.entitlements) when that file
        exists, so exportArchive keeps those capabilities. True when there is nothing to do or it
        worked; False (logged) when the entitlements could not be embedded - the build must stop
        rather than ship an app whose Sign in with Apple / Game Center silently fails."""
        say = log or (lambda m: logger.info("[AppleManager] %s", m))
        ent = entitlements_path or os.path.join(project_path, "ios", "Runner", "Runner.entitlements")
        if not os.path.isfile(ent):
            return True
        with open(ent, encoding="utf-8") as f:
            text = f.read()
        if "$(" in text:
            say(f"{os.path.basename(ent)} uses build variables ($(...)); write literal values so they can be embedded")
            return False
        apps_dir = os.path.join(archive_path, "Products", "Applications")
        apps = sorted(a for a in os.listdir(apps_dir) if a.endswith(".app")) if os.path.isdir(apps_dir) else []
        if not apps:
            say(f"No .app in {apps_dir}; entitlements not embedded")
            return False
        for app in apps:
            res = subprocess.run(
                ["codesign", "--force", "--sign", "-", "--entitlements", ent,
                 "--preserve-metadata=identifier", os.path.join(apps_dir, app)],
                capture_output=True, text=True, timeout=120)
            if res.returncode != 0:
                say(f"Embedding entitlements into {app} failed: {(res.stderr or res.stdout)[-300:]}")
                return False
        say(f"Entitlements embedded for export ({', '.join(apps)})")
        return True

    def upload_to_app_store(self, ipa_path: str, track: str = "internal") -> dict:
        """Upload IPA to App Store Connect / TestFlight via xcrun altool.

        Returns dict: {"ok": bool, "delivery_id": str, "message": str, "error": str}
        """
        refused = platform_block("apple")
        if refused:
            return {"ok": False, "error": refused}
        if not os.path.isfile(ipa_path):
            return {"ok": False, "error": f"IPA file not found: {ipa_path}"}
        if not self.is_configured():
            return {"ok": False, "error": "Apple credentials not configured in settings.json"}

        # Ensure private key is symlinked to ~/.appstoreconnect/private_keys/
        home_keys = os.path.expanduser("~/.appstoreconnect/private_keys")
        os.makedirs(home_keys, exist_ok=True)
        key_target = os.path.join(home_keys, f"AuthKey_{self.key_id}.p8")
        if not os.path.exists(key_target):
            try:
                os.symlink(self.key_file, key_target)
            except OSError:
                pass

        cmd = [
            "xcrun", "altool",
            "--upload-app",
            "-f", ipa_path,
            "--type", "ios",
            "--api-key", self.key_id,
            "--api-issuer", self.issuer_id,
            "--output-format", "json",
        ]

        logger.info("[AppleManager] Uploading %s to App Store Connect...", ipa_path)
        try:
            proc = subprocess.run(cmd, capture_output=True, text=True, timeout=900)
            output = proc.stdout.strip()
            stderr = proc.stderr.strip()

            parsed = {}
            if output:
                try:
                    parsed = json.loads(output)
                except json.JSONDecodeError:
                    pass

            if proc.returncode == 0:
                delivery_id = ""
                if isinstance(parsed, dict):
                    delivery_id = parsed.get("delivery-id", "")
                logger.info("[AppleManager] IPA uploaded successfully (delivery_id=%s)", delivery_id)
                channel_name = IOS_TRACK_MAP.get(track, track)
                return {
                    "ok": True,
                    "delivery_id": delivery_id,
                    "channel": channel_name,
                    "message": f"Successfully uploaded to Apple TestFlight / App Store (channel: {channel_name})",
                }
            else:
                # Extract error message
                err_msg = ""
                if isinstance(parsed, dict) and "product-errors" in parsed:
                    errors = parsed.get("product-errors", [])
                    if errors and isinstance(errors[0], dict):
                        err_msg = errors[0].get("message", "")
                if not err_msg:
                    err_msg = stderr or output or f"altool failed with exit code {proc.returncode}"
                logger.error("[AppleManager] Upload failed: %s", err_msg)
                return {"ok": False, "error": err_msg}

        except subprocess.TimeoutExpired:
            return {"ok": False, "error": "Upload to App Store Connect timed out (15 min)"}
        except Exception as e:
            return {"ok": False, "error": f"Upload error: {str(e)}"}

    def get_app_store_apps(self) -> list[dict]:
        """Fetch list of all apps in App Store Connect account."""
        try:
            resp = self.api_get("apps", params={"limit": 50})
            data = resp.get("data", [])
            apps = []
            for item in data:
                attr = item.get("attributes", {})
                apps.append({
                    "id": item.get("id"),
                    "name": attr.get("name"),
                    "bundle_id": attr.get("bundleId"),
                    "sku": attr.get("sku"),
                    "primary_locale": attr.get("primaryLocale"),
                })
            return apps
        except Exception as e:
            logger.warning("[AppleManager] Failed to fetch apps: %s", e)
            return []

    def upload_screenshot_file(self, set_id: str, file_path: str) -> dict:
        """Upload a single screenshot to an appScreenshotSet."""
        import hashlib
        import requests

        file_name = os.path.basename(file_path)
        with open(file_path, "rb") as f:
            file_bytes = f.read()

        file_size = len(file_bytes)
        file_md5 = hashlib.md5(file_bytes).hexdigest()

        # 1. Reserve asset
        reserve_payload = {
            "data": {
                "type": "appScreenshots",
                "attributes": {
                    "fileName": file_name,
                    "fileSize": file_size,
                },
                "relationships": {
                    "appScreenshotSet": {
                        "data": {
                            "type": "appScreenshotSets",
                            "id": set_id,
                        }
                    }
                },
            }
        }
        res = self.api_post("appScreenshots", reserve_payload)
        screenshot_id = res["data"]["id"]
        upload_ops = res["data"]["attributes"]["uploadOperations"]

        # 2. Upload chunks
        for op in upload_ops:
            url = op["url"]
            offset = op["offset"]
            length = op["length"]
            req_headers = {h["name"]: h["value"] for h in op.get("requestHeaders", [])}
            chunk = file_bytes[offset : offset + length]
            put_res = requests.put(url, data=chunk, headers=req_headers, timeout=60)
            put_res.raise_for_status()

        # 3. Commit
        commit_payload = {
            "data": {
                "type": "appScreenshots",
                "id": screenshot_id,
                "attributes": {
                    "uploaded": True,
                    "sourceFileChecksum": file_md5,
                },
            }
        }
        return self.api_patch(f"appScreenshots/{screenshot_id}", commit_payload)

    def upload_screenshots(self, localization_id: str, screenshot_paths: list[str], display_type: str = "APP_IPHONE_67") -> list[dict]:
        """Upload a list of screenshots for a given localization and display type."""
        sets_res = self.api_get(f"appStoreVersionLocalizations/{localization_id}/appScreenshotSets")
        set_id = None
        for s in sets_res.get("data", []):
            if s.get("attributes", {}).get("screenshotDisplayType") == display_type:
                set_id = s["id"]
                break

        if not set_id:
            create_payload = {
                "data": {
                    "type": "appScreenshotSets",
                    "attributes": {"screenshotDisplayType": display_type},
                    "relationships": {
                        "appStoreVersionLocalization": {
                            "data": {
                                "type": "appStoreVersionLocalizations",
                                "id": localization_id,
                            }
                        }
                    },
                }
            }
            res = self.api_post("appScreenshotSets", create_payload)
            set_id = res["data"]["id"]

        results = []
        for path in screenshot_paths:
            logger.info("[AppleManager] Uploading screenshot: %s", path)
            r = self.upload_screenshot_file(set_id, path)
            results.append(r)
        return results
