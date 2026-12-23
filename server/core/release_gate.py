"""Release gate: nothing reaches the PRODUCTION track unless the exact build passes these checks.

Owner 2026-12-18, after Washi's internal build gave unlimited hints without a purchase and an
earlier production build (Deathpin 2.0.4) shipped Google's test ads: "How the hell if i publish
it, promote it to production, and hope for money?" -> a gate that cannot be forgotten.

Two layers:

1. The build file itself (AAB, read as a zip, every entry decompressed and searched as bytes):
   - BLOCK: the manifest's AdMob APPLICATION_ID is Google's sample/test app id.
   - BLOCK: Google's test ad UNIT ids are inside and none of our own publisher's unit ids are
     (the build can only show test ads -> earns nothing).
   - WARN: both test and real unit ids are inside (debug branch left in; check it).
   - WARN: no ad unit ids are visible at all (Godot compressed scripts hide them; the app's own
     gate below must prove ads are real).

2. The app's own release checks: an executable script ``release_gate.sh`` in the project root
   (any engine). AGB runs it with ``bash release_gate.sh`` in the project folder; exit 0 = pass.
   Each game writes it to prove what only the game can know: real ads in release builds, no dev
   panels or tester switches, Plus/VIP and unlimited items only after a verified purchase, the
   update gate and analytics wired in. A failing script BLOCKS; a missing one is a WARNING (it
   becomes required once every app has one: settings release_gate.require_project_gate).

Builds uploaded through AGB are archived per versionCode, so a later PROMOTION to production can
be checked against the exact file Play has. Settings (config/settings.json, all optional):

    "release_gate": {"enabled": true, "admob_publisher": "ca-app-pub-XXXXXXXXXXXXXXXX",
                     "require_project_gate": false, "archive_keep": 3, "script_timeout": 1800}
"""
from __future__ import annotations

import json
import logging
import os
import shutil
import subprocess
import zipfile
from dataclasses import dataclass, field
from typing import Optional

from core.proc_run import run_tree

logger = logging.getLogger(__name__)

TEST_PUBLISHER = b"3940256099942544"          # Google's public sample/test AdMob publisher
TEST_APP_ID = b"ca-app-pub-3940256099942544~"
TEST_UNIT = b"ca-app-pub-3940256099942544/"
SCRIPT_NAME = "release_gate.sh"

SERVER_DIR = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ARCHIVE_DIR = os.path.join(SERVER_DIR, "release_archive")


@dataclass
class GateResult:
    ok: bool = True
    blocking: list = field(default_factory=list)
    warnings: list = field(default_factory=list)
    checked: list = field(default_factory=list)

    def block(self, msg: str) -> None:
        self.ok = False
        self.blocking.append(msg)

    def summary(self) -> str:
        if self.ok:
            tail = f" Warnings: {'; '.join(self.warnings)}" if self.warnings else ""
            return f"Release gate passed ({', '.join(self.checked)}).{tail}"
        return "Release gate BLOCKED production: " + "; ".join(self.blocking)


DEFAULT_PUBLISHER = "ca-app-pub-4005933384609035"


def gate_settings(settings: Optional[dict] = None) -> dict:
    if settings is None:
        try:
            with open(os.path.join(SERVER_DIR, "config", "settings.json"), encoding="utf-8") as f:
                settings = json.load(f)
        except (OSError, ValueError):
            settings = {}
    g = dict((settings or {}).get("release_gate") or {}) if isinstance(settings, dict) else {}
    if not g.get("admob_publisher"):
        # The promote path can hand in a settings object without our block: read the file.
        try:
            with open(os.path.join(SERVER_DIR, "config", "settings.json"), encoding="utf-8") as f:
                g = {**(json.load(f).get("release_gate") or {}), **g}
        except (OSError, ValueError):
            pass
    g.setdefault("admob_publisher", DEFAULT_PUBLISHER)
    g.setdefault("enabled", True)
    g.setdefault("require_project_gate", False)
    g.setdefault("archive_keep", 3)
    g.setdefault("script_timeout", 1800)
    return g


def scan_bundle(aab_path: str, publisher: Optional[str]) -> dict:
    """Counts of ad id strings inside the bundle. Manifest entries are reported apart."""
    real_unit = (publisher.encode() + b"/") if publisher else None
    out = {"manifest_test_app_id": False, "test_units": 0, "real_units": 0, "entries": 0}
    with zipfile.ZipFile(aab_path) as z:
        for info in z.infolist():
            if info.is_dir():
                continue
            out["entries"] += 1
            try:
                data = z.read(info)
            except Exception:  # an unreadable entry should not hide the others
                continue
            if info.filename.endswith("AndroidManifest.xml") and TEST_APP_ID in data:
                out["manifest_test_app_id"] = True
            out["test_units"] += data.count(TEST_UNIT)
            if real_unit:
                out["real_units"] += data.count(real_unit)
    return out


def run_project_gate(project_path: str, timeout: int) -> tuple[Optional[bool], str]:
    """(None, msg) when the app has no script; (True/False, output tail) otherwise."""
    script = os.path.join(project_path or "", SCRIPT_NAME)
    if not project_path or not os.path.isfile(script):
        return None, f"no {SCRIPT_NAME} in the project"
    try:
        p = run_tree(["bash", SCRIPT_NAME], cwd=project_path, timeout=timeout)
    except subprocess.TimeoutExpired as e:
        tail = _tail(e.output, e.stderr)
        return False, f"{SCRIPT_NAME} did not finish within {timeout}s" + (f": {tail}" if tail else "")
    return p.returncode == 0, _tail(p.stdout, p.stderr)


def _tail(out, err) -> str:
    return ((out or "") + (err or "")).strip()[-1500:]


def check(app, aab_path: Optional[str], settings: Optional[dict] = None) -> GateResult:
    """Run every check for a production release of ``app`` from ``aab_path``."""
    g = gate_settings(settings)
    res = GateResult()
    if not g["enabled"]:
        res.warnings.append("release gate switched off in settings")
        return res
    if not aab_path or not os.path.isfile(aab_path):
        res.block("the build file to check is missing")
        return res
    scan = scan_bundle(aab_path, g.get("admob_publisher"))
    res.checked.append(f"bundle {os.path.basename(aab_path)}")
    if scan["manifest_test_app_id"]:
        res.block("the AdMob app id in the manifest is Google's TEST id")
    if scan["test_units"] and not scan["real_units"]:
        res.block(f"only Google TEST ad units are inside ({scan['test_units']}), no real ones")
    elif scan["test_units"] and scan["real_units"]:
        res.warnings.append(f"test ad units are inside next to real ones ({scan['test_units']})")
    elif not scan["test_units"] and not scan["real_units"]:
        res.warnings.append("no ad unit ids visible in the bundle (the app's own gate must prove real ads)")
    ok, out = run_project_gate(getattr(app, "project_path", None), int(g["script_timeout"]))
    if ok is None:
        if g["require_project_gate"]:
            res.block(out)
        else:
            res.warnings.append(out)
    elif ok:
        res.checked.append(SCRIPT_NAME)
    else:
        res.block(f"{SCRIPT_NAME} failed: {out[-400:]}")
    return res


def archive_bundle(app, aab_path: str, version_code, settings: Optional[dict] = None) -> Optional[str]:
    """Keep a copy of an uploaded bundle by versionCode, so a later promotion checks this exact file."""
    try:
        keep = int(gate_settings(settings)["archive_keep"])
        folder = os.path.join(ARCHIVE_DIR, str(app.id))
        os.makedirs(folder, exist_ok=True)
        dest = os.path.join(folder, f"{int(version_code)}.aab")
        shutil.copy2(aab_path, dest)
        files = sorted((f for f in os.listdir(folder) if f.endswith(".aab")),
                       key=lambda f: int(f[:-4]) if f[:-4].isdigit() else -1)
        for old in files[:-keep] if keep > 0 else []:
            os.remove(os.path.join(folder, old))
        return dest
    except Exception as e:  # archiving must never break an upload; say so in the log
        logger.warning("release gate: could not archive %s (%s): %s", aab_path, version_code, e)
        return None


def archived_bundle(app, version_code) -> Optional[str]:
    path = os.path.join(ARCHIVE_DIR, str(app.id), f"{int(version_code)}.aab")
    return path if os.path.isfile(path) else None


def check_promotion(app, version_codes, settings: Optional[dict] = None) -> GateResult:
    """Gate a promotion to production: every version code must have an archived bundle that passes."""
    g = gate_settings(settings)
    if not g["enabled"]:
        r = GateResult()
        r.warnings.append("release gate switched off in settings")
        return r
    total = GateResult()
    for code in version_codes:
        path = archived_bundle(app, code)
        if not path:
            total.block(f"no archived copy of build {code}: upload it through AGB once more "
                        f"(internal is fine) so the gate can check the exact file")
            continue
        r = check(app, path, settings)
        total.checked += r.checked
        total.warnings += r.warnings
        for b in r.blocking:
            total.block(f"build {code}: {b}")
    return total
