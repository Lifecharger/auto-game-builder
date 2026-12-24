"""Test robots and test builds among the player reports (core/report_marks.py)."""
import json
import sys
import tempfile
import types
import unittest
from datetime import datetime, timezone
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from core import report_marks as rm  # noqa: E402
from database.db_manager import DBManager  # noqa: E402

EMULATOR = {"brand": "google", "model": "sdk_gphone64_arm64", "device": "emu64a", "product": "sdk_gphone64_arm64"}
PHONE = {"brand": "samsung", "model": "SM-S928B", "device": "e3q", "product": "e3qxxx"}
GAME_REQUEST = {"game_request": {"picks": ["chess"]}}


def ms(day: int) -> str:
    return str(int(datetime(2026, 12, day, 12, tzinfo=timezone.utc).timestamp() * 1000))


def play(*entries) -> dict:
    return {"play": {"data": {"entries": [
        {"track": t, "code": c, "codes": [c], "version": v, "status": s} for t, c, v, s in entries]}}}


class EmulatorTest(unittest.TestCase):
    def test_emulators(self):
        for meta in (EMULATOR, json.dumps(EMULATOR), {"model": "Android SDK built for x86"},
                     {"device": "emu64xa"}, {"device": "generic_x86"}, {"product": "sdk_gphone_x86"}):
            self.assertTrue(rm.is_emulator(meta), meta)

    def test_phones_and_missing_data_are_not(self):
        for meta in (PHONE, GAME_REQUEST, {}, None, "", "not json", "[]", {"model": None},
                     {"brand": "generic brand", "model": "X1"}):
            self.assertFalse(rm.is_emulator(meta), meta)


class TestBuildTest(unittest.TestCase):
    def was(self, version, status, promotions=(), platform="android", day=10):
        return rm.was_test_build({"app_version": version, "platform": platform, "received_at": ms(day)},
                                 status, list(promotions))

    LIVE = play(("production", 90, "2.0.13", "completed"), ("internal", 92, "2.0.15", "completed"))

    def test_above_the_public_version(self):
        self.assertIs(self.was("2.0.15+92", self.LIVE), True)
        self.assertIs(self.was("2.0.14+91", self.LIVE), True)   # replaced on internal, never public
        self.assertIs(self.was("2.0.13+90", self.LIVE), False)
        self.assertIs(self.was("2.0.12+89", self.LIVE), False)

    def test_an_app_that_was_never_public(self):
        self.assertIs(self.was("1.0.0+1", play(("internal", 1, "1.0.0", "completed"))), True)

    def test_a_draft_is_not_public(self):
        self.assertIs(self.was("1.0.0+1", play(("production", 1, "1.0.0", "draft"))), True)

    def test_version_without_a_build_number(self):
        self.assertIs(self.was("2.0.15", self.LIVE), True)
        self.assertIs(self.was("2.0.13", self.LIVE), False)

    def test_public_now_but_promoted_after_the_report(self):
        def promoted(*days):
            return [{"store": "play", "to_track": "production", "status": "ok", "build_ref": "90",
                     "created_at": f"2026-12-{d} 08:00:00"} for d in days]
        self.assertIs(self.was("2.0.13+90", self.LIVE, promoted(11)), True)
        self.assertIs(self.was("2.0.13+90", self.LIVE, promoted(12, "09")), False)  # rollout, then full

    def test_unknown_stays_unknown(self):
        self.assertIsNone(self.was("1.0.0+1", {}))
        self.assertIsNone(self.was("unknown", self.LIVE))
        self.assertIsNone(self.was("1.0.0+1", self.LIVE, platform="web"))

    def test_iphone(self):
        status = {"apple": {"data": {"entries": [{"track": "live", "version": "1.0.5", "build": "50"},
                                                 {"track": "testflight", "version": "1.0.6", "build": "60"}]}}}
        self.assertIs(self.was("1.0.6+60", status, platform="ios"), True)
        self.assertIs(self.was("1.0.5+50", status, platform="ios"), False)


class StoredReportsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        from test_multi_user import ADMIN_KEY, _call, _import_server
        cls.server, cls.key, cls._call = _import_server(), ADMIN_KEY, staticmethod(_call)

    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.db = DBManager(str(Path(tmp.name) / "t.db"))
        self.addCleanup(lambda: self.db._get_conn().close())
        self.app_id = self.db.create_app(name="Game", slug="game", project_path="/p/game",
                                         package_name="com.example.game")
        self.db.save_store_status(self.app_id, "play", TestBuildTest.LIVE["play"]["data"], "2026-12-10T00:00:00Z")
        srv = self.server
        for p in (mock.patch.object(srv, "get_settings", lambda *a, **k: {
                      "api_key": self.key, "reports_worker_url": "https://reports.example", "reports_api_key": "k"}),
                  mock.patch.object(srv, "event_log", types.SimpleNamespace(
                      append=lambda *a, **k: None, current_seq=0, replay_since=lambda *_: []))):
            p.start()
            self.addCleanup(p.stop)
        saved = getattr(srv.app.state, "db", None)
        self.addCleanup(lambda: setattr(srv.app.state, "db", saved))
        srv.app.state.db = self.db

    def add(self, rid, install, meta, version="2.0.13+90", status="open"):
        self.db.create_report(id=rid, app_id=self.app_id, package="com.example.game", message="m",
                              app_version=version, platform="android", install_id=install,
                              status=status, received_at=ms(10), meta=json.dumps(meta))

    def get(self, path):
        path, _, query = path.partition("?")
        st, res = self._call(self.server.app, "GET", path, self.key, None, query)
        self.assertEqual(st, 200, res)
        return res

    def ids(self, status):
        return sorted(r["id"] for r in self.get(f"/api/reports?status={status}"))

    def test_robot_marks_its_whole_install_and_leaves_open(self):
        self.add("request", "i1", GAME_REQUEST)
        self.add("robot", "i1", EMULATOR, "2.0.15+92")
        self.add("closed-robot", "i1", GAME_REQUEST, status="closed")
        self.add("person", "i2", PHONE)
        self.assertEqual(rm.mark_reports(self.db), 4)
        self.assertEqual(rm.mark_reports(self.db), 0)
        self.assertEqual(self.ids("open"), ["person"])
        self.assertEqual(self.ids("robots"), ["closed-robot", "request", "robot"])
        self.assertEqual(self.ids("closed"), ["closed-robot"])
        self.assertEqual(len(self.ids("all")), 4)
        self.assertEqual(self.get("/api/reports/count"), {"open": 1, "robots": 3, "total": 4})
        by_id = {r["id"]: r for r in self.get("/api/reports")}
        self.assertEqual((by_id["robot"]["robot"], by_id["robot"]["test_build"]), (True, True))
        self.assertEqual((by_id["person"]["robot"], by_id["person"]["test_build"]), (False, False))

    def test_missing_install_id_joins_nobody(self):
        for n, install in enumerate(("", "unknown")):
            self.add(f"robot{n}", install, EMULATOR)
            self.add(f"person{n}", install, PHONE)
        rm.mark_reports(self.db)
        self.assertEqual(self.ids("open"), ["person0", "person1"])

    def test_install_stays_a_robot_when_its_emulator_report_is_deleted(self):
        self.add("robot", "i1", EMULATOR)
        self.add("first", "i1", GAME_REQUEST)
        rm.mark_reports(self.db)
        self.db.delete_report("robot")
        self.add("later", "i1", GAME_REQUEST)
        rm.mark_reports(self.db)
        self.assertEqual(self.ids("open"), [])

    def test_test_build_tag_survives_the_release(self):
        self.add("early", "i2", PHONE, "2.0.15+92")
        rm.mark_reports(self.db)
        self.db.save_store_status(self.app_id, "play",
                                  play(("production", 92, "2.0.15", "completed"))["play"]["data"], "2026-12-11T00:00:00Z")
        rm.mark_reports(self.db)
        self.assertTrue(self.get("/api/reports")[0]["test_build"])

    def test_pull_marks_new_reports_and_counts_only_people(self):
        def worker(url, key, method="GET", timeout=30):
            rows = [{"id": i, "package": "com.example.game", "message": "m", "install_id": n, "meta": m,
                     "app_version": "2.0.15+92", "platform": "android", "received_at": int(ms(10))}
                    for i, n, m in (("a", "i1", GAME_REQUEST), ("b", "i1", EMULATOR), ("c", "i2", PHONE))]
            return 200, json.dumps({"reports": rows}).encode(), {}
        with mock.patch.object(self.server, "_reports_http", worker):
            st, res = self._call(self.server.app, "POST", "/api/reports/pull", self.key, None)
        self.assertEqual((st, res["new"]), (200, 1))
        self.assertEqual(self.ids("open"), ["c"])


if __name__ == "__main__":
    unittest.main()
