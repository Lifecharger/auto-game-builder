"""Broken connections to Google Play: promote and upload (core/play_retry.py)."""
import errno
import ssl
import sys
import tempfile
import threading
import types
import unittest
from pathlib import Path
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
sys.path.insert(0, str(Path(__file__).resolve().parent))
from core import deploy_engine as de  # noqa: E402
from core import play_retry as pr  # noqa: E402
from core import store_status as ss  # noqa: E402
from core import users as users_core  # noqa: E402
from database.db_manager import DBManager  # noqa: E402
from test_play_levelling import FakePlayApi, _Req, rel  # noqa: E402

PKG = "com.example.game"


def timed_out():
    return OSError(errno.ETIMEDOUT, "Operation timed out")


class Clients:
    """Hands out clients of one fake Play. ``commits`` lists what each commit
    does: None = works, "lost" = no answer and nothing published, "landed" =
    no answer although it was published, an exception = refused."""

    def __init__(self, tracks, commits=(), next_code=23):
        self.api = FakePlayApi(tracks, next_code)
        self.commits = list(commits)
        self.made = 0
        self.sent = 0
        self.log = []
        plain = self.api.commit

        def commit(packageName, editId, **kw):
            def run():
                self.sent += 1
                how = self.commits.pop(0) if self.commits else None
                if isinstance(how, Exception):
                    raise how
                if how != "lost":
                    plain(packageName=packageName, editId=editId).execute()
                if how in ("lost", "landed"):
                    raise timed_out()
                return {}
            return _Req(run)
        self.api.commit = commit

    def __call__(self):
        self.made += 1
        self.log.append("client")
        return self.api


class ErrorTest(unittest.TestCase):
    def test_which_errors_are_tried_again(self):
        for e in (timed_out(), ConnectionResetError(errno.ECONNRESET, "x"), BrokenPipeError(errno.EPIPE, "x"),
                  TimeoutError("read")):
            self.assertTrue(pr.is_transient(e), e)
        busy = RuntimeError("busy")
        busy.resp = types.SimpleNamespace(status="503")
        refused = RuntimeError("no")
        refused.resp = types.SimpleNamespace(status="403")
        self.assertTrue(pr.is_transient(busy))
        for e in (refused, ValueError("x"), FileNotFoundError(errno.ENOENT, "x"),
                  ssl.SSLCertVerificationError("bad certificate")):
            self.assertFalse(pr.is_transient(e), e)


class Quick(unittest.TestCase):
    def setUp(self):
        for target in (mock.patch.object(pr.time, "sleep"), mock.patch.object(ss.play_levelling, "enabled",
                                                                               return_value=True)):
            target.start()
            self.addCleanup(target.stop)


class PromoteTest(Quick):
    TRACKS = {"production": [rel(20)], "alpha": [rel(20)], "internal": [rel(23)]}

    def promote(self, clients, **kw):
        return ss.promote_play(clients, PKG, "internal", "production", **kw)

    def test_publishing_client_and_edit_are_made_after_the_gate(self):
        c = Clients(self.TRACKS)
        self.promote(c, gate=lambda codes: (c.log.append("gate"), c.api.calls.append(("gate",))))
        self.assertEqual(c.log, ["client", "gate", "client"])
        names = [x[0] for x in c.api.calls]
        self.assertEqual(names[:names.index("gate")], ["insert", "tracks.get", "delete"])
        self.assertEqual(names[names.index("gate") + 1], "insert")

    def test_gate_runs_once_when_the_connection_breaks(self):
        c = Clients(self.TRACKS)
        errors = [timed_out(), timed_out()]
        c.api.update_error = lambda track, body: errors.pop() if errors else None
        gate = mock.Mock()
        res = self.promote(c, gate=gate)
        gate.assert_called_once_with([23])
        self.assertEqual(res["version_codes"], [23])
        self.assertEqual((c.api.codes("production"), c.api.codes("alpha"), c.sent), ([23], [23], 1))

    def test_gives_up_after_two_more_tries(self):
        c = Clients(self.TRACKS)
        c.api.update_error = lambda track, body: timed_out()
        with self.assertRaises(OSError):
            self.promote(c)
        self.assertEqual((c.made, c.sent), (3, 0))

    def test_commit_that_landed_is_not_sent_again(self):
        c = Clients(self.TRACKS, ["landed"])
        res = self.promote(c)
        self.assertEqual((c.sent, c.api.codes("production")), (1, [23]))
        self.assertEqual([t["track"] for t in res["levelled"]], ["alpha"])

    def test_commit_that_did_not_land_is_sent_again(self):
        c = Clients(self.TRACKS, ["lost"])
        self.promote(c)
        self.assertEqual((c.sent, c.api.codes("production"), c.api.codes("alpha")), (2, [23], [23]))

    def test_last_try_that_landed_counts(self):
        c = Clients(self.TRACKS, ["lost", "lost", "landed"])
        self.assertEqual(self.promote(c)["version_codes"], [23])
        self.assertEqual(c.sent, 3)

    def test_wider_rollout_is_not_mistaken_for_the_old_one(self):
        c = Clients({"production": [{**rel(23, "inProgress"), "userFraction": 0.2}], "internal": [rel(23)]},
                    ["lost"])
        self.promote(c, rollout=0.5)
        self.assertEqual((c.sent, c.api.live["production"][0]["userFraction"]), (2, 0.5))

    def test_unreadable_track_after_a_lost_commit_is_said_and_not_retried(self):
        c = Clients(self.TRACKS, ["lost"])
        with mock.patch.object(pr, "_track_has", side_effect=timed_out()):
            with self.assertRaises(pr.CommitUnclear):
                self.promote(c)
        self.assertEqual(c.sent, 1)

    def test_a_release_that_changed_during_the_gate_is_not_published(self):
        c = Clients(self.TRACKS)

        def gate(codes):
            c.api.live["internal"] = [rel(24)]
        with self.assertRaisesRegex(ValueError, "changed while the release gate ran"):
            self.promote(c, gate=gate)
        self.assertEqual(c.sent, 0)

    def test_refusal_is_not_retried(self):
        c = Clients(self.TRACKS)
        c.api.update_error = lambda track, body: RuntimeError("refused")
        with self.assertRaises(RuntimeError):
            self.promote(c)
        self.assertEqual(c.made, 1)


class UploadTest(Quick):
    TRACKS = {"alpha": [rel(20)], "internal": [rel(20)]}

    def upload(self, clients, track="alpha", gate=None):
        engine = de.DeployEngine.__new__(de.DeployEngine)
        engine.settings, engine._cancelled = {}, set()
        app = types.SimpleNamespace(id=1, name="Game", package_name=PKG, play_account=None)
        ok = types.SimpleNamespace(ok=True, summary=lambda: "passed")
        with mock.patch.object(de, "platform_block", return_value=""), \
                mock.patch("core.users.play_service_account_path", return_value="k.json"), \
                mock.patch.object(de.service_account.Credentials, "from_service_account_file"), \
                mock.patch("google_auth_httplib2.AuthorizedHttp"), \
                mock.patch.object(de, "google_build", side_effect=lambda *a, **k: clients()), \
                mock.patch.object(de, "MediaFileUpload"), \
                mock.patch("core.release_gate.archive_bundle"), \
                mock.patch("core.release_gate.check", side_effect=gate or (lambda *a: ok)) as check:
            res = engine._upload_to_play(app, "app.aab", track)
        self.gates = check.call_count
        return res

    def break_uploads(self, clients, *errors):
        errors = list(errors)
        bundles = clients.api.bundles()

        def upload(**kw):
            clients.api.calls.append(("bundles.upload",))

            def run():
                if errors:
                    raise errors.pop(0)
                return {"versionCode": 23}
            return _Req(run)
        bundles.upload = upload
        clients.api.bundles = lambda: bundles

    def uploads(self, clients):
        return sum(1 for c in clients.api.calls if c[0] == "bundles.upload")

    def test_broken_upload_starts_again_without_a_second_gate(self):
        c = Clients({"production": [rel(20)]})
        self.break_uploads(c, timed_out(), timed_out())
        self.assertTrue(self.upload(c, "production")["ok"])
        self.assertEqual((self.gates, c.made, self.uploads(c)), (1, 3, 3))

    def test_three_broken_uploads_are_final(self):
        c = Clients(self.TRACKS)
        self.break_uploads(c, *[timed_out() for _ in range(3)])
        res = self.upload(c)
        self.assertTrue(res["final"])
        self.assertIn("timed out", res["error"])

    def test_commit_that_landed_is_not_sent_again(self):
        c = Clients(self.TRACKS, ["landed"])
        res = self.upload(c)
        self.assertTrue(res["ok"])
        self.assertEqual((c.sent, self.uploads(c), res["levelling"]), (1, 1, "internal levelled to 23"))

    def test_commit_that_did_not_land_is_sent_again_in_a_new_edit(self):
        c = Clients(self.TRACKS, ["lost"])
        self.assertTrue(self.upload(c)["ok"])
        self.assertEqual((c.sent, self.uploads(c), c.api.codes("alpha")), (2, 2, [23]))
        self.assertEqual(c.api.codes("internal"), [23])

    def test_used_version_code_after_a_lost_commit_means_it_landed_late(self):
        c = Clients(self.TRACKS, ["lost"])
        self.break_uploads(c)
        first = pr._track_has
        reads = []

        def track_has(*a):
            reads.append(1)
            if len(reads) == 1:   # not there yet, it lands a moment later
                found = first(*a)
                c.api.live["alpha"] = [rel(23)]
                self.break_uploads(c, RuntimeError("Version code 23 has already been used."))
                return found
            return first(*a)
        with mock.patch.object(pr, "_track_has", side_effect=track_has):
            self.assertTrue(self.upload(c)["ok"])
        self.assertEqual(c.sent, 1)

    def test_refused_upload_is_not_retried(self):
        c = Clients(self.TRACKS)
        self.break_uploads(c, RuntimeError("Version code 23 has already been used."))
        self.assertIn("already been used", self.upload(c)["error"])
        self.assertEqual((c.made, c.sent), (1, 0))

    def test_unreadable_track_after_a_lost_commit_is_final(self):
        c = Clients(self.TRACKS, ["lost"])
        with mock.patch.object(pr, "_track_has", side_effect=timed_out()):
            res = self.upload(c)
        self.assertTrue(res["final"])
        self.assertIn("check the track", res["error"])
        self.assertEqual((c.sent, self.uploads(c)), (1, 1))


class OnePromotionTest(Quick):
    def setUp(self):
        super().setUp()
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.db = DBManager(str(Path(tmp.name) / "t.db"))
        self.addCleanup(lambda: self.db._get_conn().close())
        self.app = self.db.get_app(self.db.create_app(
            name="Game", slug="game", project_path="/p/game", package_name=PKG))
        self.clients = Clients(PromoteTest.TRACKS)
        self.svc = ss.StoreStatusService(self.db, {}, play_service_factory=lambda app: self.clients())
        self.user = users_core.User(id=1, name="admin", role="admin")
        self.in_gate, self.go = threading.Event(), threading.Event()
        self.gates = 0
        self.gate_error = None

        def gate(app, codes):
            self.gates += 1
            self.in_gate.set()
            self.go.wait(10)
            if self.gate_error:
                raise self.gate_error
        self.svc._release_gate = gate
        patcher = mock.patch.object(ss, "require_platform")
        patcher.start()
        self.addCleanup(patcher.stop)
        self.addCleanup(self.go.set)

    def start(self):
        return self.svc.start_play_promotion(self.app, "internal", "production", self.user)

    def finish(self):
        self.go.set()
        for t in threading.enumerate():
            if t.name == f"promote-{self.app.id}":
                t.join(10)

    def test_running_is_readable_and_a_second_one_is_refused_at_once(self):
        row_id = self.start()
        self.assertTrue(self.in_gate.wait(10))
        row = self.db.get_store_promotions(self.app.id)[0]
        self.assertEqual((row["id"], row["status"]), (row_id, "running"))
        with self.assertRaisesRegex(ss.PromotionRunning, "already running"):
            self.svc.promote_play(self.app, "internal", "production", self.user)
        self.finish()
        rows = self.db.get_store_promotions(self.app.id)
        self.assertEqual([(r["action"], r["status"]) for r in rows], [("level", "ok"), ("promote", "ok")])
        self.assertEqual((rows[1]["id"], rows[1]["build_ref"], self.gates), (row_id, "23", 1))

    def test_a_failure_is_written_and_frees_the_app(self):
        self.gate_error = ValueError("gate said no")
        self.start()
        self.finish()
        row = self.db.get_store_promotions(self.app.id)[0]
        self.assertEqual((row["status"], row["error"]), ("failed", "gate said no"))
        self.gate_error = None
        self.assertEqual(self.svc.promote_play(self.app, "internal", "production", self.user)
                         ["version_codes"], [23])

    def test_server_start_ends_a_promotion_without_worker(self):
        self.db.add_store_promotion(app_id=self.app.id, store="play", action="promote", status="running")
        self.assertEqual(self.db.fail_running_promotions("restarted"), 1)
        row = self.db.get_store_promotions(self.app.id)[0]
        self.assertEqual((row["status"], row["error"]), ("failed", "restarted"))


if __name__ == "__main__":
    unittest.main()
