"""The shared lane, the operation ledger and the queue view.

Also the two promises made when the picture generator was taken out: a
settings.json that still has its sections loads, and an older phone app gets a
queue body it can read and a plain 404 for the routes that are gone.
"""
from __future__ import annotations

import json
import sys
import tempfile
import threading
import time
import unittest
from pathlib import Path
from unittest.mock import patch

SERVER = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SERVER))

from config import settings_loader  # noqa: E402
from core import background_ops as ops  # noqa: E402
from core import gpu_lane, queue_view  # noqa: E402


def wait_for(check, seconds: float = 3.0) -> bool:
    end = time.time() + seconds
    while time.time() < end:
        if check():
            return True
        time.sleep(0.01)
    return False


class OperationTests(unittest.TestCase):
    def test_progress_result_and_error(self):
        good, bad = ops.start_op("test", 2), ops.start_op("test", 1)

        def fail():
            raise ValueError("bucket is missing")
        ops.run_op(good, lambda: ops.update_op(good, done=2, log="second"))
        with self.assertLogs("core.background_ops", "ERROR"):
            ops.run_op(bad, fail)
            self.assertTrue(wait_for(lambda: ops.op_status(bad)["status"] == "error"))
        self.assertTrue(wait_for(lambda: ops.op_status(good)["status"] == "done"))
        self.assertEqual((ops.op_status(good)["done"], ops.op_status(good)["log"]), (2, ["second"]))
        self.assertEqual(ops.op_status(bad)["message"], "bucket is missing")

    def test_cancel_stops_at_the_next_progress_report(self):
        op = ops.start_op("test", 1000)
        started = threading.Event()

        def work():
            for i in range(1000):
                ops.update_op(op, done=i)
                started.set()
                time.sleep(0.005)
        ops.run_op(op, work)
        started.wait(2)
        self.assertTrue(ops.cancel_op(op)["ok"])
        self.assertTrue(wait_for(lambda: ops.op_status(op)["status"] == "cancelled"))
        self.assertFalse(ops.cancel_op(op)["ok"])

    def test_cancel_while_waiting_for_the_lane(self):
        op = ops.start_op("test", 1)
        ran = []

        def work():
            with gpu_lane.hold("tagging", kind="tag", op_id=op):
                ran.append(1)
        with gpu_lane.hold("block", kind="build"):
            ops.run_op(op, work)
            self.assertTrue(wait_for(lambda: gpu_lane.status()["waiting"]))
            ops.cancel_op(op)
            self.assertTrue(wait_for(lambda: ops.op_status(op)["status"] == "cancelled"))
        self.assertEqual(ran, [])

    def test_finished_operations_do_not_pile_up(self):
        with patch.object(ops, "_ops", {}):
            for _ in range(ops._KEEP + 30):
                ops._finish(ops.start_op("test", 1), "done", "")
            self.assertLessEqual(len(ops._ops), ops._KEEP + 1)


class QueueViewTests(unittest.TestCase):
    def test_body_keeps_every_key_older_apps_read(self):
        op = ops.start_op("normalize", 8)
        ops.update_op(op, done=3, message="3/8")
        with gpu_lane.hold("build: Game aab", kind="build", job_id="build:7"):
            ticket = gpu_lane.reserve("tagging (8)", kind="tag", op_id=op, total=8)
            body = queue_view.snapshot()
            gpu_lane.cancel_ticket(ticket_id=ticket["id"])
            with self.assertRaises(gpu_lane.LaneCancelled), gpu_lane.hold_reserved(ticket):
                pass
        self.assertEqual(set(body), {"running", "waiting", "comfy_pending", "depth", "recent"})
        self.assertEqual((body["depth"], body["comfy_pending"]), (2, []))
        self.assertEqual(body["running"]["job_id"], "build:7")
        self.assertIsNone(body["running"]["job"])
        waiting = body["waiting"][0]
        self.assertEqual((waiting["done"], waiting["total"], waiting["message"]), (3, 8, "3/8"))
        self.assertEqual((waiting["can_move_up"], waiting["can_move_down"]), (False, False))
        json.dumps(body)


class OldSettingsTests(unittest.TestCase):
    def test_settings_with_the_removed_sections_still_load(self):
        old = {
            "server": {"port": 8123},
            "paths": {"projects_root": "games"},
            "side_services": {"enabled": True, "comfyui": {"enabled": True, "cwd": "x"}},
            "comfyui": {"root": "x"}, "jigsaw": {"pool_root": "x"}, "character": {"root": "x"},
            "card": {"root": "x"}, "cbn": {"root": "x"}, "hot_cbn": {"lineart": "anyline"},
        }
        with tempfile.TemporaryDirectory() as tmp:
            path = Path(tmp, "settings.json")
            path.write_text(json.dumps(old), encoding="utf-8")
            with patch.object(settings_loader, "_SETTINGS_PATH", str(path)), \
                    patch.object(settings_loader, "_cached_settings", None):
                loaded = settings_loader.get_settings()
        self.assertEqual(int(loaded["port"]), 8123)
        self.assertEqual(Path(loaded["projects_root"]).name, "games")


class RemovedRouteTests(unittest.TestCase):
    def test_generation_routes_are_gone_and_shared_ones_stay(self):
        from test_multi_user import _import_server
        paths = {getattr(r, "path", "") for r in _import_server().app.routes}
        gone = ("/api/generate", "/api/jigsaw", "/api/cbn", "/api/card/", "/api/character",
                "/api/music", "/api/prompt", "/api/services/side")
        self.assertEqual([p for p in paths if p.startswith(gone)], [])
        for kept in ("/api/queue", "/api/queue/cancel", "/api/gpu/queue", "/api/delivery/overview",
                     "/api/normalize/run", "/api/r2/buckets", "/api/apps/{app_id}/unity-review",
                     "/api/apps/{app_id}/deploy", "/api/ideas", "/api/automations"):
            self.assertIn(kept, paths)


if __name__ == "__main__":
    unittest.main()
