"""Lower Google Play tracks follow a higher one.

Owner 2026-12-12: "Whenever you push those to alpha, also push to internal.
Production means push below to production's version. Alpha means push internal
up to alpha. So if an app has 1.06 in production, all previous channels should
be at least 1.06."

Track order, lowest to highest: internal < alpha (closed testing) < beta (open
testing) < production. A custom closed-testing track (any other name the Play
API lists, e.g. "Alpha test") sits at the alpha level. Form-factor tracks
("wear:production", "tv:beta", ...) are never touched: they take their own
bundles.

When a release is written to a track (a deploy upload or a promote), every
LOWER track gets the same versionCodes in the same edit, before its commit, if:

* it holds at least one release that is not halted (a stopped closed test is
  left alone; a track with no release at all, e.g. an empty open-testing
  track, stays empty), and
* the highest versionCode it holds is below the new one (never a downgrade).

Tracks at the same level or higher are never touched. The lower release is
"completed" with the target release's name and release notes; it is "draft"
when the target had to be written as a draft (a never-published app accepts
only draft releases).

settings.json ``deploy.level_lower_tracks`` = false switches it off (read live
on every upload, no restart needed).
"""
from __future__ import annotations

from typing import Callable, Optional

from config.settings_loader import get_live_setting

TRACK_LEVELS = {"internal": 1, "alpha": 2, "beta": 3, "production": 4}
CUSTOM_CLOSED_LEVEL = TRACK_LEVELS["alpha"]
_ERROR_CHARS = 160


def enabled() -> bool:
    """settings.json deploy.level_lower_tracks (missing = on)."""
    return bool(get_live_setting("deploy", "level_lower_tracks", True))


def track_level(track: str) -> Optional[int]:
    """Rank of a Play track; None = a track this rule never touches."""
    if track in TRACK_LEVELS:
        return TRACK_LEVELS[track]
    if not track or ":" in track:
        return None
    return CUSTOM_CLOSED_LEVEL


def _codes(release: dict) -> list[int]:
    out = []
    for c in release.get("versionCodes") or []:
        try:
            out.append(int(c))
        except (TypeError, ValueError):
            continue
    return out


def _short(error) -> str:
    return str(error).strip().replace("\n", " ")[:_ERROR_CHARS]


def plan(tracks_resp: dict, target_track: str, version_codes) -> list[dict]:
    """The lower tracks to level, highest first:
    ``[{"track", "from": its highest versionCode, "releases": as read}]``."""
    level = track_level(target_track)
    new_codes = [int(c) for c in version_codes or []]
    if level is None or not new_codes:
        return []
    new_code = max(new_codes)
    out = []
    for t in tracks_resp.get("tracks") or []:
        name = t.get("track") or ""
        lvl = track_level(name)
        if name == target_track or lvl is None or lvl >= level:
            continue
        releases = t.get("releases") or []
        if not releases or all(r.get("status") == "halted" for r in releases):
            continue
        held = [c for r in releases for c in _codes(r)]
        if not held or max(held) >= new_code:
            continue
        out.append({"track": name, "from": max(held), "releases": releases})
    out.sort(key=lambda p: (-track_level(p["track"]), p["track"]))
    return out


def lower_release(target_release: dict) -> dict:
    """The release written on a lower track: the target's versionCodes, name
    and release notes; "draft" when the target is a draft, else "completed"
    (a staged rollout's fraction stays on the target track only)."""
    rel = {
        "versionCodes": [str(c) for c in target_release["versionCodes"]],
        "status": "draft" if target_release.get("status") == "draft" else "completed",
    }
    for key in ("name", "releaseNotes"):
        if target_release.get(key):
            rel[key] = target_release[key]
    return rel


def message_suffix(result: Optional[dict]) -> str:
    """' (internal levelled to 23)' for a deploy/upload message; '' when the
    upload changed no lower track."""
    text = (result or {}).get("levelling") or ""
    return f" ({text})" if text else ""


def _call(step: Callable, _name: str):
    return step()


class Leveller:
    """Levelling inside one open edit: read the tracks once, write the lower
    tracks (again, e.g. as drafts), put them back if Play refuses the commit.

    ``retry(step, name)`` wraps every Play call (the uploader passes its
    transient-error retry); the default calls the step once.
    """

    def __init__(self, edits, package: str, edit_id: str, target_track: str,
                 retry: Optional[Callable] = None):
        self.edits = edits
        self.package = package
        self.edit_id = edit_id
        self.target_track = target_track
        self.retry = retry or _call
        self.plan: list[dict] = []
        self.levelled: list[dict] = []
        self.failed: list[tuple[str, str]] = []
        self.note = ""
        self.to_code: Optional[int] = None

    def read(self, version_codes, fatal: Optional[Callable] = None) -> None:
        """List the edit's tracks and work out which lower tracks to level.
        A failed read only skips the levelling (the release itself goes on),
        unless ``fatal(error)`` accepts it: then it is raised."""
        try:
            resp = self.retry(lambda: self.edits.tracks().list(
                packageName=self.package, editId=self.edit_id).execute(), "tracks.list")
        except Exception as e:
            if fatal is not None and fatal(e):
                raise
            self.note = f"lower tracks not checked: {_short(e)}"
            return
        self.to_code = max(int(c) for c in version_codes)
        self.plan = plan(resp, self.target_track, version_codes)

    def _write_track(self, track: str, releases: list) -> None:
        self.retry(lambda: self.edits.tracks().update(
            packageName=self.package, editId=self.edit_id, track=track,
            body={"track": track, "releases": releases}).execute(), f"tracks.update({track})")

    def write(self, target_release: dict, fatal: Optional[Callable] = None) -> None:
        """Write the planned lower tracks. An error ``fatal(error)`` accepts is
        raised for the caller (e.g. a draft-only app refusing "completed");
        any other one is kept in ``failed`` and leaves that track as it was."""
        rel = lower_release(target_release)
        self.levelled, self.failed = [], []
        for item in self.plan:
            try:
                self._write_track(item["track"], [rel])
            except Exception as e:
                if fatal is not None and fatal(e):
                    raise
                self.failed.append((item["track"], _short(e)))
                continue
            self.levelled.append(item)

    def undo(self, reason) -> None:
        """Play refused the edit: put the levelled tracks back as they were
        read, so the release itself can still be committed."""
        for item in self.levelled:
            self._write_track(item["track"], item["releases"])
        self.levelled = []
        self.failed = []
        self.note = f"lower tracks not levelled, Play refused them: {_short(reason)}"

    def levelled_tracks(self) -> list[dict]:
        return [{"track": i["track"], "from": i["from"], "to": self.to_code} for i in self.levelled]

    def summary(self) -> str:
        """"alpha, internal levelled to 23" for deploy messages; '' when no
        lower track needed it and nothing went wrong."""
        parts = []
        if self.levelled:
            parts.append(", ".join(i["track"] for i in self.levelled) + f" levelled to {self.to_code}")
        parts.extend(f"{track} not levelled: {err}" for track, err in self.failed)
        if self.note:
            parts.append(self.note)
        return "; ".join(parts)
