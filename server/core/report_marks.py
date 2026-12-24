"""Marks on player reports: "Test robot" and "test build".

* Google Play runs every uploaded build on emulators before testers get it, and
  that robot fills in the report forms. A report whose device data shows an
  emulator is marked, together with every other report of the same install (a
  game request carries no device data).
* A report from a version that was not public yet when it was sent comes from a
  tester: "test build".

Nothing is deleted; the marks only decide where a report is shown.
"""
from __future__ import annotations

import json
import re
from datetime import datetime, timezone
from typing import Optional

_EMULATOR_PREFIXES = ("sdk_gphone", "emu64", "generic", "android sdk built for")
# What the reports worker stores when the game sent no install id.
_NO_INSTALL = frozenset({"", "unknown"})
_STORE_OF = {"android": "play", "ios": "apple"}
_PUBLIC_TRACK = {"play": "production", "apple": "live"}


def is_emulator(meta) -> bool:
    if isinstance(meta, str):
        try:
            meta = json.loads(meta or "{}")
        except ValueError:
            return False
    if not isinstance(meta, dict):
        return False
    return any(str(meta.get(key) or "").strip().lower().startswith(_EMULATOR_PREFIXES)
               for key in ("model", "product", "device"))


def _version(text: str) -> tuple[tuple[int, ...], Optional[int]]:
    """"2.0.15+92" -> ((2, 0, 15), 92)."""
    name, _, code = (text or "").partition("+")
    return tuple(int(n) for n in re.findall(r"\d+", name)), int(code) if code.isdigit() else None


def _sent_at(report: dict) -> Optional[datetime]:
    ms = str(report.get("received_at") or "")
    return datetime.fromtimestamp(int(ms) / 1000, timezone.utc) if ms.isdigit() else None


def was_test_build(report: dict, store_status: dict, promotions: list[dict]) -> Optional[bool]:
    """Was the report's version still on test tracks only when it was sent?

    Versions only go up, so a version above the public one was never public.
    One that is public now was a test build if AGB promoted it after the report.
    None = not known (no store data, no version)."""
    store = _STORE_OF.get(str(report.get("platform") or "").lower())
    name, code = _version(report.get("app_version") or "")
    entries = ((store_status.get(store) or {}).get("data") or {}).get("entries") if store else None
    if not name or not entries:
        return None
    public = [e for e in entries if e.get("track") == _PUBLIC_TRACK[store] and e.get("status") != "draft"]
    if store == "play" and code is not None and all(isinstance(e.get("code"), int) for e in public):
        newer = all(code > e["code"] for e in public)
    else:
        newer = all(name > _version(e.get("version") or "")[0] for e in public)
    if newer:
        return True
    sent = _sent_at(report)
    if store == "play" and code is not None and sent is not None:
        went_public = [p["created_at"] for p in promotions
                       if p.get("store") == "play" and p.get("to_track") == "production"
                       and p.get("status") == "ok" and str(code) in (p.get("build_ref") or "").split(",")]
        if went_public:
            return min(went_public) > sent.strftime("%Y-%m-%d %H:%M:%S")
    return False


def mark_reports(db) -> int:
    """Set the missing marks on all stored reports. A mark that is set stays.
    Returns how many reports changed."""
    rows = db.get_reports()
    robots = {r["install_id"] for r in rows if r.get("robot") or is_emulator(r.get("meta"))} - _NO_INSTALL
    stores: dict = {}
    changed = 0
    for r in rows:
        marks = {}
        if not r.get("robot") and (r["install_id"] in robots or is_emulator(r.get("meta"))):
            marks["robot"] = 1
        app_id = r.get("app_id")
        if r.get("test_build") is None and app_id is not None:
            if app_id not in stores:
                stores[app_id] = (db.get_store_status(app_id), db.get_store_promotions(app_id, limit=1000))
            found = was_test_build(r, *stores[app_id])
            if found is not None:
                marks["test_build"] = int(found)
        if marks:
            db.update_report(r["id"], **marks)
            changed += 1
    return changed
