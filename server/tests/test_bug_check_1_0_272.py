"""Bugs found in the 1.0.272 check.

Only selected functions of the live server module are loaded (see
test_review_regressions.extract); files, processes and Play are fakes.
"""
from __future__ import annotations

import json
import os
import re
import shutil
import subprocess
import sys
import tempfile
import threading
import time
import types
import unittest
from datetime import datetime
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "tests"))

from core import release_gate  # noqa: E402
from core.deploy_engine import DeployEngine  # noqa: E402
from test_review_regressions import extract  # noqa: E402

SERVER = ROOT / "api" / "server.py"


class HTTPError(Exception):
    def __init__(self, status, detail=""):
        super().__init__(detail)
        self.status = status


class Tmp(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.dir = Path(tmp.name)


class ReleaseGateHang(Tmp):
    def gate(self, script, timeout):
        (self.dir / "release_gate.sh").write_text(script, encoding="utf-8")
        start = time.time()
        result = release_gate.run_project_gate(str(self.dir), timeout)
        return result, time.time() - start

    def test_a_timeout_also_stops_what_the_script_started(self):
        (ok, msg), took = self.gate("echo importing\nsleep 30 &\necho $! > child\nwait\n", 1)
        self.assertFalse(ok)
        self.assertIn("did not finish", msg)
        self.assertIn("importing", msg)
        self.assertLess(took, 8)
        pid = int((self.dir / "child").read_text())
        for _ in range(30):
            state = subprocess.run(["ps", "-o", "stat=", "-p", str(pid)], capture_output=True,
                                   text=True).stdout.strip()
            if not state or state.startswith("Z"):
                break
            time.sleep(0.1)
        self.assertTrue(not state or state.startswith("Z"), "the child still runs")

    def test_a_finished_script_does_not_wait_for_a_leftover_process(self):
        (ok, msg), took = self.gate("sleep 30 &\necho fine\nexit 0\n", 20)
        self.assertTrue(ok)
        self.assertEqual(msg, "fine")
        self.assertLess(took, 8)


class TasklistReads(Tmp):
    def setUp(self):
        super().setUp()
        self.app = SimpleNamespace(id=7, name="Game", project_path=str(self.dir))
        self.file = self.dir / "tasklist.json"
        self.bak = self.dir / "tasklist.json.bak"
        self.env = {
            "os": os, "json": json, "shutil": shutil, "time": time, "tempfile": tempfile,
            "threading": threading, "HTTPException": HTTPError,
            "logger": SimpleNamespace(**{k: (lambda *a, **k: None) for k in ("debug", "warning", "error")}),
            "_tasklist_locks": {}, "_tasklist_locks_lock": threading.Lock(),
            "_repair_task_text": lambda t: t, "db": lambda: SimpleNamespace(touch_app=lambda i: None),
            "_publish_app_changed": lambda i: None, "TasklistParseError": type("E", (Exception,), {}),
            "TASKLIST_SETTLE_S": 3.0, "TASKLIST_READ_TRIES": 2, "TASKLIST_READ_PAUSE_S": 0.01,
        }
        extract(SERVER, {"_tasklist_path", "_get_tasklist_lock", "_parse_tasklist_file", "_load_tasklist",
                         "_save_tasklist", "_tasklist_mtime", "_mutate_tasklist"}, self.env)

    def add(self):
        def mutate(tasks):
            return tasks + [{"id": 99, "title": "new", "status": "pending"}], True
        return self.env["_mutate_tasklist"](self.app, mutate)

    def test_a_file_being_rewritten_is_never_saved_as_no_tasks(self):
        self.bak.write_text(json.dumps({"tasks": [{"id": 1, "title": "old"}]}), encoding="utf-8")
        for half in ("", '{"tasks": [{"id": 1'):
            self.file.write_text(half, encoding="utf-8")
            with self.assertRaises(HTTPError) as e:
                self.add()
            self.assertEqual(e.exception.status, 503)
            self.assertEqual(self.file.read_text(encoding="utf-8"), half)

    def test_reading_never_writes_over_the_session_that_is_saving(self):
        self.bak.write_text(json.dumps({"tasks": [{"id": 1, "title": "old"}]}), encoding="utf-8")
        self.file.write_text('{"tasks": [{"id": 1', encoding="utf-8")
        tasks = self.env["_load_tasklist"](self.app)
        self.assertEqual([t["id"] for t in tasks], [1])
        self.assertEqual(self.file.read_text(encoding="utf-8"), '{"tasks": [{"id": 1')

    def test_a_file_damaged_for_longer_is_restored_before_the_change(self):
        self.bak.write_text(json.dumps({"tasks": [{"id": 1, "title": "old"}]}), encoding="utf-8")
        self.file.write_text("", encoding="utf-8")
        old = time.time() - 60
        os.utime(self.file, (old, old))
        self.add()
        saved = json.loads(self.file.read_text(encoding="utf-8"))["tasks"]
        self.assertEqual([t["id"] for t in saved], [1, 99])


class DeleteIdea(Tmp):
    def setUp(self):
        super().setUp()
        self.apps = [SimpleNamespace(id=i, name=f"G{i}") for i in (1, 2)]
        self.lists = {i: [{"id": 5, "type": "idea", "title": f"idea of {i}", "issue_id": i * 10}] for i in (1, 2)}
        self.deleted = []

        def mutate(a, fn):
            self.lists[a.id], result = fn(self.lists[a.id])
            return result
        db = SimpleNamespace(
            get_app=lambda i: next((a for a in self.apps if a.id == i), None),
            get_all_apps=lambda: self.apps,
            get_issues=lambda app_id: [SimpleNamespace(id=app_id * 10, title=f"idea of {app_id}")],
            delete_issue=self.deleted.append)
        from typing import Optional
        self.env = {"db": lambda: db, "HTTPException": HTTPError, "Optional": Optional,
                    "_load_tasklist": lambda a: self.lists[a.id], "_mutate_tasklist": mutate}
        extract(SERVER, {"delete_idea", "_delete_mirrored_issue"}, self.env)

    def test_the_idea_of_the_named_app_is_deleted(self):
        self.env["delete_idea"](5, 2)
        self.assertEqual(len(self.lists[1]), 1)
        self.assertEqual(self.lists[2], [])
        self.assertEqual(self.deleted, [20])

    def test_an_id_in_two_apps_deletes_nothing_without_the_app(self):
        with self.assertRaises(HTTPError) as e:
            self.env["delete_idea"](5)
        self.assertEqual(e.exception.status, 409)
        self.assertEqual([len(v) for v in self.lists.values()], [1, 1])


class ProcessMatching(unittest.TestCase):
    def setUp(self):
        self.killed = []
        self.env = {"os": os, "re": re, "logger": SimpleNamespace(debug=print, warning=print)}

    def names(self, cmdline, name, whole=True):
        extract(SERVER, {"_cmdline_names"}, self.env)
        return self.env["_cmdline_names"](cmdline, name, whole)

    def test_a_longer_name_is_another_game(self):
        self.assertFalse(self.names("bash /a/hot_idle_auto.sh", "idle_auto.sh"))
        self.assertTrue(self.names("bash /a/idle_auto.sh", "idle_auto.sh"))
        self.assertFalse(self.names("godot --path /p/Snake Arcade --headless", "/p/Snake"))
        self.assertTrue(self.names("godot --path /p/Snake --headless", "/p/Snake"))
        self.assertTrue(self.names("bash -c cd '/p/Hot Idle' && x", "/p/Hot Idle"))
        self.assertTrue(self.names("bash -c cd /p/Snake && x", "/p/Snake"))
        self.assertTrue(self.names("bash /a/snake_task_12.sh", "snake_task_", False))
        self.assertFalse(self.names("bash /a/hot_snake_task_12.sh", "snake_task_", False))

    def test_stopping_agb_itself_spares_the_server_and_its_starter(self):
        me = os.getpid()
        killed = self.killed

        class Proc:
            def __init__(self, pid, cmd, kids=()):
                self.pid, self.info, self.kids = pid, {"cmdline": cmd}, list(kids)

            def children(self, recursive=True):
                return self.kids

            def kill(self):
                killed.append(self.pid)

        server = Proc(me, ["python", "/p/AGB/server/main.py"])
        starter = Proc(900001, ["/bin/bash", "/p/AGB/start_agb.sh"], [server])
        launcher = Proc(900002, ["bash", "-c", "cd /p/AGB && run"], [server])
        other = Proc(900003, ["flutter", "/p/AGB/app"])
        server.parents = lambda: [starter]
        fake = types.SimpleNamespace(process_iter=lambda attrs: [starter, server, launcher, other],
                                     Process=lambda *a: server,
                                     NoSuchProcess=ProcessLookupError, AccessDenied=PermissionError)
        self.env["psutil"] = fake
        extract(SERVER, {"_cmdline_names", "_kill_script_processes"}, self.env)
        self.env["_kill_script_processes"]("/p/AGB")
        self.assertNotIn(me, killed)
        self.assertNotIn(900001, killed)
        self.assertIn(900003, killed)


class EnhanceAnswer(unittest.TestCase):
    def setUp(self):
        self.f = extract(SERVER, {"_enhanced_text"}, {"json": json})["_enhanced_text"]

    def test_an_agent_error_never_becomes_the_document(self):
        limit = "You've hit your usage limit. It resets at 5 pm, please try again after that time."
        for rc, out in ((0, json.dumps({"is_error": True, "result": limit})),
                        (1, json.dumps({"result": limit})), (0, limit + " plain text, no JSON"), (0, "")):
            text, problem = self.f(rc, out)
            self.assertIsNone(text)
            self.assertTrue(problem)

    def test_a_good_answer_is_used_even_after_shell_noise(self):
        doc = "# Design\n" + "x" * 80
        self.assertEqual(self.f(0, "welcome\n" + json.dumps({"result": doc})), (doc, None))
        self.assertEqual(self.f(0, json.dumps({"result": doc}, indent=2)), (doc, None))


class JsonStore(Tmp):
    def test_an_unreadable_file_is_not_replaced(self):
        env = {"os": os, "json": json, "HTTPException": HTTPError,
               "logger": SimpleNamespace(error=lambda *a: None)}
        extract(SERVER, {"_load_json_store", "_save_json_store", "_write_instruction_doc"}, env)
        f = self.dir / "automations.json"
        self.assertEqual(env["_load_json_store"](str(f), True), {})
        f.write_text('{"1": {"ai', encoding="utf-8")
        self.assertEqual(env["_load_json_store"](str(f)), {})
        with self.assertRaises(HTTPError):
            env["_load_json_store"](str(f), True)
        env["_save_json_store"](str(f), {"a": 1})
        self.assertEqual(env["_load_json_store"](str(f), True), {"a": 1})
        self.assertEqual(os.listdir(self.dir), ["automations.json"])


class Uploads(Tmp):
    def setUp(self):
        super().setUp()
        self.updates = []
        self.db = SimpleNamespace(update_app=lambda i, **k: self.updates.append(k),
                                  create_build=lambda **k: 1, get_app=lambda i: None)
        self.engine = DeployEngine(self.db, {})
        self.aab = self.dir / "app.aab"
        self.aab.write_bytes(b"x")
        self.engine._get_build_output = lambda a, t: str(self.aab)
        self.app = SimpleNamespace(id=3, name="Game", app_type="flutter", package_name="a.b",
                                   project_path=str(self.dir), current_version="1.0.0", slug="game")
        p = mock.patch("core.deploy_engine.event_log.append", lambda *a, **k: None)
        p.start()
        self.addCleanup(p.stop)

    def wait_phase(self, *phases):
        for _ in range(100):
            status = self.engine.get_status(3)
            if status and status["phase"] in phases:
                return status
            time.sleep(0.02)
        self.fail(f"stuck: {self.engine.get_status(3)}")

    def test_retry_after_a_cancel_reaches_the_end(self):
        self.engine.cancel(3)
        self.engine._upload_to_play = lambda *a: {"ok": True, "version_code": 9}
        self.assertTrue(self.engine.retry_upload(self.app, "internal")["ok"])
        self.wait_phase("done")
        self.assertIn({"status": "idle"}, self.updates)

    def test_a_crash_in_the_upload_is_reported(self):
        def boom(*a):
            raise RuntimeError("no network")
        self.engine._upload_to_play = boom
        self.engine.retry_upload(self.app, "internal")
        self.assertIn("no network", self.wait_phase("failed")["message"])

    def test_a_second_tap_does_not_upload_twice(self):
        go, calls = threading.Event(), []

        def slow(*a):
            calls.append(1)
            go.wait(5)
            return {"ok": True}
        self.engine._upload_to_play = slow
        self.assertTrue(self.engine.retry_upload(self.app, "internal").get("ok"))
        self.assertIn("in progress", self.engine.retry_upload(self.app, "internal")["error"])
        self.assertIn("error", self.engine.deploy(self.app, upload=False))
        go.set()
        self.wait_phase("done")
        self.assertEqual(len(calls), 1)

    def run_deploy(self, track, output, upload_result):
        calls = []

        def upload(*a):
            calls.append(1)
            return upload_result
        e = self.engine
        e._active_deploys[3] = {"phase": "queued"}
        e._upload_to_play = upload
        e._wait_for_memory = lambda a: True
        e._bump_version = lambda a: None
        e._run_build = lambda *a, **k: 1
        e._mark_tasks_built = e._archive_built_overflow = lambda *a: None
        e._maybe_git_push = lambda *a: None
        e._wait_for_build = lambda *a, **k: SimpleNamespace(status="success", output_path=output, log_output="")
        with mock.patch("core.deploy_engine.platform_target", lambda t: (t, None)), \
                mock.patch("core.deploy_engine.time.sleep", lambda s: None):
            e._run_deploy_inner(self.app, track, "aab", True, 0)
        return calls

    def test_a_blocked_production_upload_is_not_tried_three_times(self):
        calls = self.run_deploy("production", str(self.aab),
                                {"ok": False, "error": "Release gate BLOCKED", "final": True})
        self.assertEqual(len(calls), 1)
        self.assertEqual(self.engine.get_status(3)["message"], "Upload failed: Release gate BLOCKED")

    def test_a_missing_build_file_does_not_leave_the_app_building(self):
        self.run_deploy("internal", str(self.dir / "nope.aab"), {})
        self.assertEqual(self.engine.get_status(3)["phase"], "failed")
        self.assertEqual(self.updates[-1]["status"], "error")


if __name__ == "__main__":
    unittest.main()
