"""Settings loader — reads config/settings.json and provides resolved paths.

All server code should call get_settings() to get resolved paths instead of
hardcoding anything. Paths support ~ expansion and {placeholder} references.
"""

import json
import os
import platform
import re
import shutil
from pathlib import Path
from typing import Optional

_CONFIG_DIR = os.path.dirname(os.path.abspath(__file__))
_SETTINGS_PATH = os.path.join(_CONFIG_DIR, "settings.json")
_EXAMPLE_PATH = os.path.join(_CONFIG_DIR, "settings.example.json")

_cached_settings: Optional[dict] = None


def _detect_bash() -> str:
    """Auto-detect bash path based on OS."""
    system = platform.system()
    if system == "Windows":
        candidates = [
            r"C:\Program Files\Git\bin\bash.exe",
            r"C:\Program Files (x86)\Git\bin\bash.exe",
            os.path.expandvars(r"%LOCALAPPDATA%\Programs\Git\bin\bash.exe"),
        ]
        for c in candidates:
            if os.path.isfile(c):
                return c
        # Try PATH
        found = shutil.which("bash")
        return found or "bash"
    else:
        return shutil.which("bash") or "/bin/bash"


def _detect_tool(name: str) -> str:
    """Try to find a tool on PATH."""
    found = shutil.which(name)
    return found or ""


def _detect_unity() -> str:
    """Find a Unity editor binary. Unity Hub installs are never on PATH.

    Hub keeps one folder per installed version; the newest is picked when
    several are present. Returns "" when nothing is installed.
    """
    system = platform.system()
    if system == "Windows":
        hub_roots = [r"C:\Program Files\Unity\Hub\Editor"]
        rel = os.path.join("Editor", "Unity.exe")
    elif system == "Darwin":
        hub_roots = ["/Applications/Unity/Hub/Editor"]
        rel = os.path.join("Unity.app", "Contents", "MacOS", "Unity")
    else:
        hub_roots = [os.path.expanduser("~/Unity/Hub/Editor")]
        rel = os.path.join("Editor", "Unity")

    candidates = []
    for root in hub_roots:
        if not os.path.isdir(root):
            continue
        for version in os.listdir(root):
            binary = os.path.join(root, version, rel)
            if os.path.isfile(binary):
                candidates.append((_version_key(version), binary))
    if candidates:
        return max(candidates)[1]
    return _detect_tool("Unity")


def _version_key(version: str) -> tuple:
    """Sortable key for a Unity version folder like '6000.4.1f1'."""
    return tuple(int(part) if part.isdigit() else 0
                 for part in re.split(r"[.f]", version) if part)


def _expand_path(p: str) -> str:
    """Expand ~ and environment variables in a path."""
    if not p:
        return ""
    return os.path.expanduser(os.path.expandvars(p))


def _load_raw() -> dict:
    """Load raw settings from file, falling back to example."""
    if os.path.isfile(_SETTINGS_PATH):
        with open(_SETTINGS_PATH, "r", encoding="utf-8") as f:
            return json.load(f)
    if os.path.isfile(_EXAMPLE_PATH):
        with open(_EXAMPLE_PATH, "r", encoding="utf-8") as f:
            return json.load(f)
    return {}


def get_settings(force_reload: bool = False) -> dict:
    """Load and resolve all settings. Results are cached.

    Returns a flat dict with resolved paths:
        settings["claude_path"]  -> "/home/user/.local/bin/claude"
        settings["projects_root"] -> "/home/user/Projects"
        settings["port"] -> 8000
        etc.
    """
    global _cached_settings
    if _cached_settings is not None and not force_reload:
        return _cached_settings

    raw = _load_raw()

    # Flatten nested structure
    flat = {}
    for section in raw.values():
        if isinstance(section, dict):
            flat.update(section)
        # Skip non-dict top-level values

    # Expand all path values
    for key in list(flat.keys()):
        val = flat[key]
        if isinstance(val, str) and ("/" in val or "\\" in val or "~" in val):
            flat[key] = _expand_path(val)

    # Auto-detect missing tools
    if not flat.get("bash_path"):
        flat["bash_path"] = _detect_bash()
    if not flat.get("claude_path"):
        flat["claude_path"] = _detect_tool("claude") or ""
    if not flat.get("gemini_path"):
        flat["gemini_path"] = _detect_tool("gemini") or ""
    if not flat.get("codex_path"):
        flat["codex_path"] = _detect_tool("codex") or ""
    if not flat.get("flutter_path"):
        flat["flutter_path"] = _detect_tool("flutter") or ""
    if not flat.get("godot_path"):
        flat["godot_path"] = _detect_tool("godot") or ""
    if not flat.get("unity_path"):
        flat["unity_path"] = _detect_unity()
    if not flat.get("aider_path"):
        flat["aider_path"] = _detect_tool("aider") or ""
    if not flat.get("cloudflared_path"):
        flat["cloudflared_path"] = _detect_tool("cloudflared") or ""
    if not flat.get("wrangler_path"):
        flat["wrangler_path"] = _detect_tool("wrangler") or ""
    if not flat.get("npx_path"):
        flat["npx_path"] = _detect_tool("npx") or ""

    # Ensure projects_root exists and is absolute
    if not flat.get("projects_root"):
        flat["projects_root"] = os.path.join(str(Path.home()), "Projects")
    flat["projects_root"] = os.path.abspath(flat["projects_root"])

    # Defaults
    flat.setdefault("host", "0.0.0.0")
    flat.setdefault("port", 8000)
    flat.setdefault("tunnel_enabled", False)
    flat.setdefault("kv_namespace_id", "")
    flat.setdefault("account_id", "")
    flat.setdefault("keys_dir", "")
    flat.setdefault("tools_dir", "")
    flat.setdefault("service_account_key", "")
    flat.setdefault("ollama_url", "http://localhost:11434")

    _cached_settings = flat
    return flat


def save_settings(settings_dict: dict) -> None:
    """Save settings to config/settings.json in the nested format."""
    structured = {
        "server": {
            "host": settings_dict.get("host", "0.0.0.0"),
            "port": settings_dict.get("port", 8000),
        },
        "paths": {
            "projects_root": settings_dict.get("projects_root", ""),
            "keys_dir": settings_dict.get("keys_dir", ""),
            "tools_dir": settings_dict.get("tools_dir", ""),
            "service_account_key": settings_dict.get("service_account_key", ""),
            # Named Play service accounts for apps.play_account: {"name": "/path/key.json"}
            "play_accounts": settings_dict.get("play_accounts", {}) or {},
        },
        "ai_agents": {
            "claude_path": settings_dict.get("claude_path", ""),
            "gemini_path": settings_dict.get("gemini_path", ""),
            "codex_path": settings_dict.get("codex_path", ""),
            "aider_path": settings_dict.get("aider_path", ""),
        },
        "engines": {
            "godot_path": settings_dict.get("godot_path", ""),
            "flutter_path": settings_dict.get("flutter_path", ""),
            "unity_path": settings_dict.get("unity_path", ""),
        },
        "system": {
            "bash_path": settings_dict.get("bash_path", ""),
            "cloudflared_path": settings_dict.get("cloudflared_path", ""),
            "npx_path": settings_dict.get("npx_path", ""),
            "wrangler_path": settings_dict.get("wrangler_path", ""),
        },
        "cloudflare": {
            "tunnel_enabled": settings_dict.get("tunnel_enabled", False),
            "kv_namespace_id": settings_dict.get("kv_namespace_id", ""),
            "account_id": settings_dict.get("account_id", ""),
            "worker_url": settings_dict.get("worker_url", ""),
        },
        "services": {
            "ollama_url": settings_dict.get("ollama_url", "http://localhost:11434"),
        },
        "developer": {
            "developer_name": settings_dict.get("developer_name", ""),
        },
        "reports": {
            "reports_worker_url": settings_dict.get("reports_worker_url", ""),
            "reports_api_key": settings_dict.get("reports_api_key", ""),
            "reports_poll_seconds": settings_dict.get("reports_poll_seconds", 60),
        },
    }
    os.makedirs(_CONFIG_DIR, exist_ok=True)
    with open(_SETTINGS_PATH, "w", encoding="utf-8") as f:
        json.dump(structured, f, indent=2)


def settings_exist() -> bool:
    """Check if user has run setup."""
    return os.path.isfile(_SETTINGS_PATH)


PLATFORMS = ("android", "apple")


class PlatformDisabled(RuntimeError):
    """A build, upload or store action for a platform the owner switched off."""


def platform_enabled(name: str) -> bool:
    """Owner 2026-12-08: "Add to settings of AGB, disable android or apple. And disable apple. The build pipelines
    should check for this setting; if it is disabled it shouldn't work even if the build API proceeds."
    settings.json platforms.{android,apple} (missing = on). Read live on every call, so a switch needs no restart."""
    return bool(get_live_setting("platforms", name, True))


def platform_block(name: str) -> str:
    """The refusal text when [name] is off, else ''."""
    if platform_enabled(name):
        return ""
    label = "Apple (App Store / iOS)" if name == "apple" else "Android (Google Play)"
    return f"{label} is switched off in AGB settings (platforms.{name} = false)"


def require_platform(name: str) -> None:
    msg = platform_block(name)
    if msg:
        raise PlatformDisabled(msg)


def platforms() -> dict:
    return {p: platform_enabled(p) for p in PLATFORMS}


def set_platforms(**changes) -> dict:
    """Writes platforms.{android,apple} into settings.json (atomically; every other key is kept)."""
    raw = _load_raw() if os.path.isfile(_SETTINGS_PATH) else {}
    sec = dict(raw.get("platforms") or {})
    for k, v in changes.items():
        if k in PLATFORMS and v is not None:
            sec[k] = bool(v)
    raw["platforms"] = sec
    tmp = _SETTINGS_PATH + ".tmp"
    with open(tmp, "w", encoding="utf-8") as f:
        json.dump(raw, f, indent=2)
    os.replace(tmp, _SETTINGS_PATH)
    return platforms()


def get_live_setting(section: str, key: str, default=None):
    """Read one value straight from settings.json on every call (no cache), so
    switches like deploy.sync_both_stores take effect without a server restart."""
    try:
        raw = _load_raw()
    except (OSError, ValueError):
        return default
    sec = raw.get(section)
    if isinstance(sec, dict) and key in sec:
        return sec[key]
    return default
