"""Lower Play tracks follow a higher one (core/play_levelling.py), on a deploy
upload (DeployEngine._upload_to_play) and on a promote (store_status).

Owner 2026-12-12: "if an app has 1.06 in production, all previous channels
should be at least 1.06". Google Play is an in-memory fake of the
androidpublisher v3 edits API: an edit works on a copy of the tracks, commit
makes it live. No test here reaches the network.
"""
from __future__ import annotations

import copy
import sys
import tempfile
import types
import unittest
from pathlib import Path
from unittest import mock

SERVER = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SERVER))

from core import deploy_engine as de_mod  # noqa: E402
from core import play_levelling as pl  # noqa: E402
from core import store_status as ss  # noqa: E402
from core import users as users_core  # noqa: E402
from database.db_manager import DBManager  # noqa: E402

DRAFT_APP_ERROR = "Only releases with status draft may be created on draft app."


def rel(code, status="completed", **extra):
    return {"versionCodes": [str(code)], "status": status, **extra}


# ── Fake androidpublisher v3 edits client ────────────────────────────────

class _Req:
    def __init__(self, fn):
        self.fn = fn

    def execute(self):
        return self.fn()


class FakePlayApi:
    """``live`` = what Play holds; an edit works on a copy that commit makes live.

    ``update_error(track, body)`` / ``commit_error(edit_tracks)`` may return an
    exception for Play to answer with (None = accepted)."""

    def __init__(self, tracks: dict, next_code: int = 23):
        self.live = copy.deepcopy(tracks)
        self.edit: dict = {}
        self.next_code = next_code
        self.calls: list[tuple] = []
        self.update_error = None
        self.commit_error = None
        self.commits = 0

    def edits(self):
        return self

    def insert(self, packageName, body):
        self.calls.append(("insert",))

        def run():
            self.edit = copy.deepcopy(self.live)
            return {"id": "edit-1"}
        return _Req(run)

    def delete(self, packageName, editId):
        self.calls.append(("delete",))
        return _Req(lambda: {})

    def commit(self, packageName, editId, **kw):
        self.calls.append(("commit",))

        def run():
            err = self.commit_error(self.edit) if self.commit_error else None
            if err:
                raise err
            self.live = copy.deepcopy(self.edit)
            self.commits += 1
            return {}
        return _Req(run)

    def bundles(self):
        return _FakeBundles(self)

    def tracks(self):
        return _FakeTracks(self)

    # helpers for asserts
    def codes(self, track: str) -> list[int]:
        return sorted(int(c) for r in self.live.get(track, []) for c in r["versionCodes"])

    def statuses(self, track: str) -> list[str]:
        return [r["status"] for r in self.live.get(track, [])]

    def updated_tracks(self) -> list[str]:
        return [c[1] for c in self.calls if c[0] == "tracks.update"]


class _FakeBundles:
    def __init__(self, api: FakePlayApi):
        self.api = api

    def upload(self, packageName, editId, media_body):
        self.api.calls.append(("bundles.upload",))
        return _Req(lambda: {"versionCode": self.api.next_code})


class _FakeTracks:
    def __init__(self, api: FakePlayApi):
        self.api = api

    def list(self, packageName, editId):
        self.api.calls.append(("tracks.list",))
        return _Req(lambda: {"kind": "androidpublisher#tracksListResponse", "tracks": [
            {"track": name, "releases": copy.deepcopy(rels)} for name, rels in self.api.edit.items()]})

    def get(self, packageName, editId, track):
        self.api.calls.append(("tracks.get", track))
        return _Req(lambda: {"track": track, "releases": copy.deepcopy(self.api.edit.get(track, []))})

    def update(self, packageName, editId, track, body):
        self.api.calls.append(("tracks.update", track, copy.deepcopy(body)))

        def run():
            err = self.api.update_error(track, body) if self.api.update_error else None
            if err:
                raise err
            self.api.edit[track] = copy.deepcopy(body["releases"])
            return body
        return _Req(run)


def upload(api: FakePlayApi, track: str, level: bool = True, gate: bool = False) -> dict:
    """DeployEngine._upload_to_play against the fake (credentials, HTTP and the
    AAB file replaced; the edit flow itself is the real code). The release gate
    (core/release_gate.py) is off unless ``gate`` - these tests are about levelling."""
    engine = de_mod.DeployEngine.__new__(de_mod.DeployEngine)
    engine.settings = {"release_gate": {"enabled": gate}}
    app = types.SimpleNamespace(package_name="com.example.game", play_account=None)
    with mock.patch.object(de_mod, "platform_block", return_value=""), \
            mock.patch("core.users.play_service_account_path", return_value="fake-key.json"), \
            mock.patch.object(de_mod.service_account.Credentials, "from_service_account_file",
                              return_value=object()), \
            mock.patch("core.play_http.PlayHttp", return_value=object()), \
            mock.patch("google_auth_httplib2.AuthorizedHttp", return_value=object()), \
            mock.patch.object(de_mod, "google_build", return_value=api), \
            mock.patch.object(de_mod, "MediaFileUpload", return_value=object()), \
            mock.patch.object(pl, "enabled", return_value=level):
        return engine._upload_to_play(app, "app-release.aab", track)


class ReleaseGateUploadTest(unittest.TestCase):
    def test_production_upload_is_refused_when_the_gate_cannot_check_the_bundle(self):
        api = FakePlayApi({})
        res = upload(api, "production", gate=True)
        self.assertFalse(res["ok"])
        self.assertIn("Release gate BLOCKED production", res["error"])
        self.assertNotIn("production", api.edit)


# ── The rule itself ──────────────────────────────────────────────────────

class PlanTest(unittest.TestCase):
    def _plan(self, tracks: dict, target: str, code: int = 23) -> list[str]:
        resp = {"tracks": [{"track": n, "releases": r} for n, r in tracks.items()]}
        return [p["track"] for p in pl.plan(resp, target, [code])]

    def test_production_levels_every_lower_track_that_has_a_release(self):
        tracks = {"production": [rel(23)], "beta": [rel(19)], "alpha": [rel(20)], "internal": [rel(21)]}
        self.assertEqual(self._plan(tracks, "production"), ["beta", "alpha", "internal"])

    def test_alpha_levels_internal_only(self):
        tracks = {"production": [rel(18)], "beta": [rel(19)], "alpha": [rel(23)], "internal": [rel(21)]}
        self.assertEqual(self._plan(tracks, "alpha"), ["internal"])

    def test_internal_levels_nothing(self):
        tracks = {"production": [rel(18)], "alpha": [rel(19)], "internal": [rel(23)]}
        self.assertEqual(self._plan(tracks, "internal"), [])

    def test_never_a_downgrade(self):
        tracks = {"production": [rel(23)], "alpha": [rel(24)], "internal": [rel(23)]}
        self.assertEqual(self._plan(tracks, "production"), [])

    def test_halted_and_empty_tracks_are_skipped(self):
        tracks = {"production": [rel(23)], "beta": [], "alpha": [rel(15, "halted")],
                  "internal": [rel(21)], "Alpha test": [rel(12, "halted"), rel(14, "halted")]}
        self.assertEqual(self._plan(tracks, "production"), ["internal"])

    def test_a_track_with_a_live_release_next_to_a_halted_one_is_levelled(self):
        tracks = {"production": [rel(23)], "alpha": [rel(15, "halted"), rel(16)]}
        self.assertEqual(self._plan(tracks, "production"), ["alpha"])

    def test_custom_closed_track_counts_as_alpha(self):
        tracks = {"production": [rel(20)], "beta": [rel(20)], "alpha": [rel(20)],
                  "internal": [rel(20)], "Alpha test": [rel(20)]}
        self.assertEqual(self._plan(tracks, "beta"), ["Alpha test", "alpha", "internal"])
        self.assertEqual(self._plan(tracks, "alpha"), ["internal"])
        self.assertEqual(pl.track_level("Alpha test"), pl.track_level("alpha"))

    def test_form_factor_tracks_are_never_touched(self):
        tracks = {"production": [rel(23)], "wear:production": [rel(5)], "tv:beta": [rel(5)],
                  "internal": [rel(20)]}
        self.assertEqual(self._plan(tracks, "production"), ["internal"])
        self.assertEqual(self._plan(tracks, "wear:production"), [])

    def test_lower_release_is_completed_with_name_and_notes(self):
        notes = [{"language": "en-US", "text": "Fixes"}]
        target = {"versionCodes": ["23"], "status": "inProgress", "userFraction": 0.2,
                  "name": "23 (1.0.22)", "releaseNotes": notes}
        self.assertEqual(pl.lower_release(target),
                         {"versionCodes": ["23"], "status": "completed",
                          "name": "23 (1.0.22)", "releaseNotes": notes})
        self.assertEqual(pl.lower_release(rel(23, "draft"))["status"], "draft")

    def test_message_suffix(self):
        self.assertEqual(pl.message_suffix({"levelling": "internal levelled to 23"}),
                         " (internal levelled to 23)")
        self.assertEqual(pl.message_suffix({"levelling": ""}), "")
        self.assertEqual(pl.message_suffix(None), "")

    def test_switch_is_on_unless_set_false(self):
        with mock.patch.object(pl, "get_live_setting", side_effect=lambda s, k, d=None: d):
            self.assertTrue(pl.enabled())
        with mock.patch.object(pl, "get_live_setting", return_value=False) as got:
            self.assertFalse(pl.enabled())
        got.assert_called_with("deploy", "level_lower_tracks", True)


# ── Deploy upload ────────────────────────────────────────────────────────

class UploadTest(unittest.TestCase):
    def test_production_upload_levels_alpha_and_internal_in_the_same_edit(self):
        api = FakePlayApi({"production": [rel(20)], "beta": [], "alpha": [rel(20)], "internal": [rel(21)]})
        res = upload(api, "production")
        self.assertTrue(res["ok"], res)
        self.assertEqual((api.codes("production"), api.codes("alpha"), api.codes("internal")),
                         ([23], [23], [23]))
        self.assertEqual(api.live["beta"], [])
        self.assertEqual(api.statuses("alpha"), ["completed"])
        self.assertEqual(api.commits, 1)
        self.assertEqual(api.updated_tracks(), ["production", "alpha", "internal"])
        self.assertEqual([c[0] for c in api.calls][-1], "commit")
        self.assertEqual(res["levelling"], "alpha, internal levelled to 23")
        self.assertEqual(res["levelled"], [{"track": "alpha", "from": 20, "to": 23},
                                           {"track": "internal", "from": 21, "to": 23}])
        self.assertEqual("Deployed to production: v1.0.22+23" + pl.message_suffix(res),
                         "Deployed to production: v1.0.22+23 (alpha, internal levelled to 23)")

    def test_alpha_upload_levels_internal_only(self):
        api = FakePlayApi({"production": [rel(18)], "beta": [rel(19)], "alpha": [rel(21)], "internal": [rel(21)]})
        res = upload(api, "alpha")
        self.assertEqual(api.codes("alpha"), [23])
        self.assertEqual(api.codes("internal"), [23])
        self.assertEqual(api.codes("beta"), [19])
        self.assertEqual(api.codes("production"), [18])
        self.assertEqual(api.updated_tracks(), ["alpha", "internal"])
        self.assertEqual(res["levelling"], "internal levelled to 23")

    def test_lower_track_already_ahead_is_left_alone(self):
        api = FakePlayApi({"alpha": [rel(20)], "internal": [rel(24)]})
        res = upload(api, "alpha")
        self.assertEqual(api.codes("internal"), [24])
        self.assertEqual(api.updated_tracks(), ["alpha"])
        self.assertEqual(res["levelling"], "")
        self.assertEqual(pl.message_suffix(res), "")

    def test_halted_and_empty_tracks_are_skipped(self):
        api = FakePlayApi({"production": [rel(20)], "beta": [], "alpha": [rel(15, "halted")],
                           "Alpha test": [rel(12, "halted")], "internal": [rel(21)]})
        upload(api, "production")
        self.assertEqual(api.live["beta"], [])
        self.assertEqual(api.live["alpha"], [rel(15, "halted")])
        self.assertEqual(api.live["Alpha test"], [rel(12, "halted")])
        self.assertEqual(api.codes("internal"), [23])

    def test_custom_closed_track_is_alpha_level(self):
        tracks = {"production": [rel(20)], "Alpha test": [rel(20)], "internal": [rel(20)]}
        api = FakePlayApi(tracks)
        res = upload(api, "production")
        self.assertEqual(api.codes("Alpha test"), [23])
        self.assertEqual(res["levelling"], "Alpha test, internal levelled to 23")
        api = FakePlayApi(tracks)
        upload(api, "alpha")
        self.assertEqual(api.codes("Alpha test"), [20])
        self.assertEqual(api.codes("internal"), [23])

    def test_switch_off_writes_only_the_target(self):
        api = FakePlayApi({"production": [rel(20)], "internal": [rel(21)]})
        res = upload(api, "production", level=False)
        self.assertEqual(api.codes("production"), [23])
        self.assertEqual(api.codes("internal"), [21])
        self.assertNotIn(("tracks.list",), api.calls)
        self.assertEqual((res["levelled"], res["levelling"]), ([], ""))

    def test_draft_app_refusing_at_update_gets_draft_lower_tracks(self):
        api = FakePlayApi({"alpha": [rel(10, "draft")], "internal": [rel(10, "draft")]})
        api.update_error = lambda track, body: (
            RuntimeError(DRAFT_APP_ERROR) if any(r["status"] != "draft" for r in body["releases"]) else None)
        res = upload(api, "alpha")
        self.assertEqual(res["release_status"], "draft")
        self.assertEqual(api.live["alpha"], [rel(23, "draft")])
        self.assertEqual(api.live["internal"], [rel(23, "draft")])

    def test_draft_app_refusing_a_lower_track_only_turns_everything_draft(self):
        api = FakePlayApi({"alpha": [rel(10, "draft")], "internal": [rel(10, "draft")]})
        api.update_error = lambda track, body: (
            RuntimeError(DRAFT_APP_ERROR)
            if track == "internal" and any(r["status"] != "draft" for r in body["releases"]) else None)
        res = upload(api, "alpha")
        self.assertEqual(res["release_status"], "draft")
        self.assertEqual(api.live["alpha"], [rel(23, "draft")])
        self.assertEqual(api.live["internal"], [rel(23, "draft")])

    def test_draft_app_refusing_at_commit_rewrites_lower_tracks_as_draft(self):
        api = FakePlayApi({"alpha": [rel(10, "draft")], "internal": [rel(10, "draft")]})
        api.commit_error = lambda edit: (
            RuntimeError(DRAFT_APP_ERROR)
            if any(r["status"] != "draft" for rels in edit.values() for r in rels) else None)
        res = upload(api, "alpha")
        self.assertEqual(res["release_status"], "draft")
        self.assertEqual(api.live["alpha"], [rel(23, "draft")])
        self.assertEqual(api.live["internal"], [rel(23, "draft")])
        self.assertEqual(res["levelling"], "internal levelled to 23")

    def test_refused_commit_puts_lower_tracks_back_and_ships_the_release(self):
        api = FakePlayApi({"production": [rel(20)], "Alpha test": [rel(20)], "internal": [rel(20)]})
        api.commit_error = lambda edit: (
            RuntimeError("Track Alpha test has no testers") if edit["Alpha test"] != [rel(20)] else None)
        res = upload(api, "production")
        self.assertTrue(res["ok"], res)
        self.assertEqual(api.codes("production"), [23])
        self.assertEqual(api.live["Alpha test"], [rel(20)])
        self.assertEqual(api.live["internal"], [rel(20)])
        self.assertEqual(res["levelled"], [])
        self.assertIn("not levelled", res["levelling"])
        self.assertIn("no testers", res["levelling"])

    def test_failed_lower_write_does_not_stop_the_release(self):
        api = FakePlayApi({"production": [rel(20)], "alpha": [rel(20)], "internal": [rel(20)]})
        api.update_error = lambda track, body: RuntimeError("Track is locked") if track == "alpha" else None
        res = upload(api, "production")
        self.assertTrue(res["ok"], res)
        self.assertEqual(api.codes("production"), [23])
        self.assertEqual(api.codes("alpha"), [20])
        self.assertEqual(api.codes("internal"), [23])
        self.assertEqual(res["levelling"], "internal levelled to 23; alpha not levelled: Track is locked")


# ── Promote ──────────────────────────────────────────────────────────────

class PromoteTest(unittest.TestCase):
    NOTES = [{"language": "en-US", "text": "Fixes"}]

    def _api(self):
        return FakePlayApi({
            "production": [rel(20, name="20 (1.0.19)")],
            "beta": [],
            "alpha": [rel(20, name="20 (1.0.19)")],
            "internal": [rel(23, name="23 (1.0.22)", releaseNotes=self.NOTES)],
        })

    def test_promote_levels_the_tracks_below_the_target(self):
        api = self._api()
        res = ss.promote_play(lambda: api, "com.example.game", "internal", "production", level_lower=True)
        self.assertEqual(api.codes("production"), [23])
        self.assertEqual(api.live["alpha"], [rel(23, name="23 (1.0.22)", releaseNotes=self.NOTES)])
        self.assertEqual(api.live["beta"], [])
        self.assertEqual(api.codes("internal"), [23])
        self.assertEqual(api.commits, 1)
        self.assertEqual(res["levelled"], [{"track": "alpha", "from": 20, "to": 23}])
        self.assertEqual(res["levelling"], "alpha levelled to 23")

    def test_staged_rollout_levels_lower_tracks_as_completed(self):
        api = self._api()
        ss.promote_play(lambda: api, "com.example.game", "internal", "production", rollout=0.2, level_lower=True)
        self.assertEqual(api.statuses("production"), ["inProgress"])
        self.assertEqual(api.statuses("alpha"), ["completed"])
        self.assertNotIn("userFraction", api.live["alpha"][0])

    def test_switch_off_promotes_only(self):
        api = self._api()
        res = ss.promote_play(lambda: api, "com.example.game", "internal", "production", level_lower=False)
        self.assertEqual(api.codes("alpha"), [20])
        self.assertEqual(res["levelled"], [])

    def test_promote_reads_the_switch(self):
        api = self._api()
        with mock.patch.object(pl, "enabled", return_value=False):
            ss.promote_play(lambda: api, "com.example.game", "internal", "production")
        self.assertEqual(api.codes("alpha"), [20])
        api = self._api()
        with mock.patch.object(pl, "enabled", return_value=True):
            ss.promote_play(lambda: api, "com.example.game", "internal", "production")
        self.assertEqual(api.codes("alpha"), [23])

    def test_refused_promote_commit_undoes_lower_tracks(self):
        api = self._api()
        api.commit_error = lambda edit: (
            RuntimeError("alpha is locked") if edit["alpha"][0]["versionCodes"] != ["20"] else None)
        res = ss.promote_play(lambda: api, "com.example.game", "internal", "production", level_lower=True)
        self.assertEqual(api.codes("production"), [23])
        self.assertEqual(api.codes("alpha"), [20])
        self.assertIn("alpha is locked", res["levelling"])

    def test_service_records_each_levelled_track(self):
        with tempfile.TemporaryDirectory() as tmp:
            db = DBManager(str(Path(tmp) / "t.db"))
            try:
                app_id = db.create_app(name="Game", slug="game", project_path="/p/game",
                                       package_name="com.example.game", last_upload_track="internal")
                app = db.get_app(app_id)
                api = self._api()
                svc = ss.StoreStatusService(db, {"release_gate": {"enabled": False}}, play_service_factory=lambda a: api,
                                            asc_factory=lambda: None)
                user = users_core.User(id=1, name="admin", role="admin")
                with mock.patch.object(ss, "require_platform"), \
                        mock.patch.object(pl, "enabled", return_value=True):
                    svc.promote_play(app, "internal", "production", user)
                rows = db.get_store_promotions(app_id)
                self.assertEqual([(r["action"], r["from_track"], r["to_track"], r["build_ref"]) for r in rows],
                                 [("level", "production", "alpha", "23"),
                                  ("promote", "internal", "production", "23")])
            finally:
                db._get_conn().close()


if __name__ == "__main__":
    unittest.main()
