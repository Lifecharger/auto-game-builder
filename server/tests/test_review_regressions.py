"""Regression tests without importing the live server.

Only selected function definitions are loaded; filesystem fixtures, lane state,
network and subprocesses are private to the tests. Run with unittest discovery.
"""
from __future__ import annotations

import ast
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime
import importlib.util
import os
from pathlib import Path
import shutil
import sqlite3
import subprocess
import sys
import tempfile
import threading
import time
import types
import unittest

ROOT = Path(__file__).resolve().parents[1]
CORE = ROOT / "core"
sys.path.insert(0, str(ROOT))

from core import agent_docs  # noqa: E402


def extract(path, names, env, class_name=None):
    body = ast.parse(path.read_text(encoding="utf-8-sig")).body
    if class_name:
        body = next(n.body for n in body if isinstance(n, ast.ClassDef) and n.name == class_name)
    selected = [n for n in body if isinstance(n, (ast.FunctionDef, ast.AsyncFunctionDef)) and n.name in names]
    assert len(selected) == len(names), names
    for n in selected:
        n.decorator_list = []
    module = ast.Module(body=[ast.ImportFrom(module="__future__", names=[ast.alias(name="annotations")], level=0)] + selected, type_ignores=[])
    exec(compile(ast.fix_missing_locations(module), str(path), "exec"), env)
    return env


class Regressions(unittest.TestCase):
    def setUp(self):
        self.tmp = tempfile.TemporaryDirectory()
        self.addCleanup(self.tmp.cleanup)
        self.path = Path(self.tmp.name)
        self.pkg = types.ModuleType("regression_core")
        self.pkg.__path__ = []
        sys.modules[self.pkg.__name__] = self.pkg
        spec = importlib.util.spec_from_file_location("regression_core.gpu_lane", CORE / "gpu_lane.py")
        self.lane = importlib.util.module_from_spec(spec)
        sys.modules[spec.name] = self.lane
        spec.loader.exec_module(self.lane)
        self.pkg.gpu_lane = self.lane
        self.addCleanup(lambda: [sys.modules.pop(k, None) for k in list(sys.modules) if k.startswith("regression_core")])

    def test_dropped_waiter_exits_with_lane_cancelled(self):
        lane = self.lane
        errors = []
        with lane.hold("block", "test"):
            ticket = lane.reserve("waiter")
            def wait():
                try:
                    with lane.hold_reserved(ticket):
                        errors.append("entered")
                except Exception as e:
                    errors.append(type(e))
            thread = threading.Thread(target=wait, daemon=True)
            thread.start()
            lane.cancel_ticket(ticket_id=ticket["id"])
            thread.join(2)
        self.assertFalse(thread.is_alive())
        self.assertEqual(errors, [lane.LaneCancelled])

    def engine(self):
        names = {"__init__", "deploy", "_enqueue_deploy", "cancel", "_cancel_locked",
                 "_update_status", "_is_cancelled", "_run_deploy", "_deploy_worker"}
        env = {"__package__": self.pkg.__name__, "datetime": datetime, "threading": threading,
               "VALID_TRACKS": ("internal",), "BUILD_TARGETS": {"flutter": {"aab": {"label": "AAB"}}},
               # platform switches (owner 12-08) are tested in test_platform_switches; both stores on here
               "platform_target": lambda target: (target, "")}
        extract(CORE / "deploy_engine.py", names, env, "DeployEngine")
        engine = types.SimpleNamespace()
        for name in names:
            setattr(engine, name, types.MethodType(env[name], engine))
        engine.__init__(None, {})
        engine._emit = lambda *a: None
        engine._set_app_status = lambda *a: None
        return engine

    def test_cancelled_popped_build_cannot_be_revived_by_retry(self):
        engine = self.engine()
        engine._inflight.add(6)  # Worker has popped it, but is waiting on GPU.
        engine._active_deploys[6] = {"phase": "queued"}
        observed = []
        engine._run_deploy_inner = lambda *a: observed.append(a[3])
        app = types.SimpleNamespace(id=6, name="Fixture", app_type="flutter", package_name="example.fixture")
        with self.lane.hold("block", "test"):
            thread = threading.Thread(target=engine._run_deploy, args=(app, "internal", "aab", True, 0), daemon=True)
            thread.start()
            for _ in range(200):
                if self.lane.status()["waiting"]:
                    break
                time.sleep(.005)
            self.assertTrue(self.lane.status()["waiting"])
            engine.cancel(6)
            self.assertIn("error", engine.deploy(app, upload=False))
            self.assertTrue(engine._is_cancelled(6))
            thread.join(2)
        self.assertFalse(thread.is_alive())
        self.assertEqual(observed, [])
        engine._inflight.clear()
        engine._deploy_worker_running = True
        self.assertTrue(engine.deploy(app, upload=False)["ok"])
        engine._deploy_worker()
        self.assertEqual(observed, [False])
        self.assertEqual(engine._inflight, set())

    def test_concurrent_build_requests_accept_only_one(self):
        engine = self.engine()
        engine._deploy_worker_running = True
        app = types.SimpleNamespace(id=6, name="Fixture", app_type="flutter", package_name="example.fixture")
        gate = threading.Barrier(2)
        def submit():
            gate.wait(2)
            return engine.deploy(app)
        with ThreadPoolExecutor(2) as pool:
            results = list(pool.map(lambda _: submit(), range(2)))
        self.assertEqual(sum(bool(r.get("ok")) for r in results), 1)
        self.assertEqual(len(engine._deploy_queue), 1)

    def test_agent_prompt_title_path_and_pipeline_rule(self):
        folder = self.path / "Auto Game Builder"
        folder.mkdir()
        env = {"os": os, "to_unix_path": lambda p: str(p).replace("\\", "/"),
               "_get_tool_paths": lambda: {k + "_bin": k for k in ("claude", "gemini", "codex", "aider")},
               "_load_studio_knowledge": lambda _: "", "_load_automation_instructions": lambda: "",
               "get_settings": lambda: {}, "_resolve_mcp_config": lambda *a: "", "AUTOMATIONS_DIR": str(folder), "agent_docs": agent_docs}
        extract(ROOT / "api/server.py", {"_build_ai_command", "_generate_task_script"}, env)
        app = types.SimpleNamespace(project_path=str(folder), name="Fixture", app_type="flutter", slug="fixture")
        title = 'Keep literal $(echo SHOULD_NOT_EXECUTE) and `backticks`'
        script = env["_generate_task_script"](app, {"ai_agent": "codex"}, {"id": 42, "title": title})
        prompt_path = folder / "fixture_task_42.prompt.txt"
        prompt = prompt_path.read_text(encoding="utf-8")
        self.assertIn("Task #42: " + title, prompt)
        self.assertIn("gpu_lane", prompt)
        self.assertNotIn("timeout 300 <godot/flutter build command>", prompt)
        for agent in ("codex", "gemini", "local"):
            command = env["_build_ai_command"](agent, 10, "claude", "gemini", "codex", str(folder), app)
            self.assertIn('"$(cat "$PROMPT_FILE")"', command)
        bash = shutil.which("bash")
        if bash and Path(bash).exists():
            result = subprocess.run([bash, "--noprofile", "--norc", "-c",
                'PROMPT_FILE="$1"; printf "%s" "$(cat "$PROMPT_FILE")"', "test", str(prompt_path).replace("\\", "/")],
                capture_output=True, text=True, encoding="utf-8", timeout=10)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual(result.stdout, prompt.rstrip("\n"))

    def test_snapshot_cursor_does_not_ack_unseen_event(self):
        log = types.SimpleNamespace(current_seq=10)
        class DB:
            def count_issues_by_app(self, **kw): return {}
            def get_all_apps(self, **kw): return [{"id": 6, "status": "idle"}]
            def get_all_issues(self):
                log.current_seq = 11
                return []
            def get_all_builds(self): return []
            def get_all_sessions(self): return []
        env = {"_reconcile_tasklist_mtimes": lambda: None, "db": DB,
               "_app_dict": lambda a, **kw: dict(a), "event_log": log,
               "_utc_now_str": lambda: "2026-09-11 10:00:01"}
        extract(ROOT / "api/server.py", {"sync_delta"}, env)
        result = env["sync_delta"]()
        self.assertEqual(result["event_seq"], 10)
        self.assertEqual(log.current_seq, 11)

    def test_delta_includes_updates_at_cursor_second(self):
        conn = sqlite3.connect(":memory:")
        self.addCleanup(conn.close)
        conn.row_factory = sqlite3.Row
        conn.execute("CREATE TABLE apps (id INTEGER, updated_at TEXT, created_at TEXT)")
        conn.execute("INSERT INTO apps VALUES (1, '2026-09-11 10:00:01', '2026-01-01 00:00:00')")
        env = {}
        path = ROOT / "database/db_manager.py"
        extract(path, {"_normalize_since"}, env)
        extract(path, {"get_apps_since"}, env, "DBManager")
        db = types.SimpleNamespace(_get_conn=lambda: conn, _row_to_app=dict)
        self.assertEqual(env["get_apps_since"](db, "2026-09-11T10:00:01.900Z")[0]["id"], 1)

    def test_git_push_event_carries_failure_tail(self):
        import re
        env = {"re": re, "GIT_PUSH_ERROR_TAIL_LINES": 15,
               "_URL_CREDENTIALS": re.compile(r"(https?://)[^/\s@]+@")}
        extract(CORE / "deploy_engine.py", {"git_push_event"}, env)
        make = env["git_push_event"]
        ok = make(6, "1.0.1+2", "internal", 0, "pushed abc123")
        self.assertEqual(ok, {"app_id": 6, "ok": True, "version": "1.0.1+2", "track": "internal"})
        out = "\n".join(f"line {i}" for i in range(30)) + "\nfatal: https://user:tok@github.com/x.git denied\n"
        failed = make(6, "1.0.1+2", "internal", 1, out)
        self.assertFalse(failed["ok"])
        lines = failed["error"].splitlines()
        self.assertEqual(len(lines), 15)
        self.assertEqual(lines[0], "line 16")
        self.assertNotIn("tok", failed["error"])
        self.assertIn("https://***@github.com", failed["error"])
        self.assertIn("code 1", make(6, "v", "internal", 1, "")["error"])


if __name__ == "__main__":
    unittest.main()
