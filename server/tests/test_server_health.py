"""The server's own health: launcher, stop, logs, event log, pairing gate."""

import http.server
import json
import logging
import os
import shutil
import signal
import socket
import subprocess
import sys
import tempfile
import textwrap
import threading
import time
import unittest
from pathlib import Path
from unittest import mock

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "server"))

from core import event_log as event_log_module  # noqa: E402
from core import server_log, store_status  # noqa: E402

POSIX = os.name != "nt"


def free_port() -> int:
    with socket.socket() as s:
        s.bind(("127.0.0.1", 0))
        return s.getsockname()[1]


class HealthServer:
    """Answers 200 on every address until stopped."""

    def __init__(self, port: int):
        class Handler(http.server.BaseHTTPRequestHandler):
            def do_GET(self):
                self.send_response(200)
                self.end_headers()

            def log_message(self, *args):
                pass

        self.httpd = http.server.HTTPServer(("127.0.0.1", port), Handler)
        threading.Thread(target=self.httpd.serve_forever, daemon=True).start()

    def stop(self):
        self.httpd.shutdown()
        self.httpd.server_close()


@unittest.skipUnless(POSIX and shutil.which("curl") and shutil.which("lsof"), "needs bash, curl and lsof")
class LauncherTests(unittest.TestCase):
    def setUp(self):
        self.dir = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.dir, True)
        (self.dir / "server").mkdir()
        shutil.copy(ROOT / "start_agb.sh", self.dir / "start_agb.sh")
        (self.dir / "server" / "main.py").write_text("print('MAIN STARTED')\n", encoding="utf-8")
        self.port = free_port()

    def start(self, **env):
        return subprocess.Popen(
            ["bash", str(self.dir / "start_agb.sh")], stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True,
            env={**os.environ, "AGB_PYTHON": sys.executable, "AGB_PORT": str(self.port), **env})

    def test_starts_when_nothing_answers(self):
        self.assertIn("MAIN STARTED", self.start().communicate(timeout=30)[0])

    def test_by_hand_it_leaves_a_running_server_alone(self):
        server = HealthServer(self.port)
        self.addCleanup(server.stop)
        proc = self.start()
        out = proc.communicate(timeout=30)[0]
        self.assertIn("already running", out)
        self.assertNotIn("MAIN STARTED", out)
        self.assertEqual(proc.returncode, 0)

    def test_as_a_service_it_waits_for_the_old_server_and_then_starts(self):
        """The restart race: the old server still answers while the new launcher starts."""
        server = HealthServer(self.port)
        proc = self.start(AGB_WAIT="1", AGB_WAIT_SECONDS="0")
        time.sleep(3)
        self.assertIsNone(proc.poll(), "the launcher gave up while the old server was still up")
        server.stop()
        self.assertIn("MAIN STARTED", proc.communicate(timeout=30)[0])


@unittest.skipUnless(POSIX, "signals")
class StopTests(unittest.TestCase):
    def run_main(self, body: str) -> subprocess.Popen:
        code = textwrap.dedent("""
            import subprocess, sys
            sys.path.insert(0, {server!r})
            import main
            main.settings_exist = lambda: True
            main._ensure_security_keys = lambda: None
            main.archive_old_logs = lambda: None
            def fake_services():
                p = subprocess.Popen([sys.executable, "-c", {child!r}], stdout=subprocess.PIPE)
                p.stdout.readline()
                main._background_procs.append(p)
                print("CHILD", p.pid, flush=True)
            main.start_background_services = fake_services
            main.main()
        """).format(server=str(ROOT / "server"), child=body)
        return subprocess.Popen([sys.executable, "-c", code], stdout=subprocess.PIPE, text=True)

    def assert_gone(self, pid: int):
        for _ in range(50):
            try:
                os.kill(pid, 0)
            except ProcessLookupError:
                return
            time.sleep(0.1)
        os.kill(pid, signal.SIGKILL)
        self.fail("the child outlived main.py")

    def test_sigterm_stops_the_children_too(self):
        proc = self.run_main("import time; print('up', flush=True); time.sleep(60)")
        pid = int(proc.stdout.readline().split()[1])
        proc.send_signal(signal.SIGTERM)
        proc.communicate(timeout=30)
        self.assertEqual(proc.returncode, 128 + signal.SIGTERM)  # not 0: launchd starts it again
        self.assert_gone(pid)

    def test_every_name_main_uses_is_imported(self):
        """`signal` was used without an import, so an old server was never cleared from the port."""
        source = (ROOT / "server" / "main.py").read_text(encoding="utf-8")
        self.assertIn("\nimport signal\n", source)
        self.assertIn("-sTCP:LISTEN", source)


class ServerLogTests(unittest.TestCase):
    def test_private_query_values_are_hidden(self):
        line = "/api/events?client_id=a1&last_seq=5&email=someone%40example.com"
        self.assertEqual(server_log.redact(line), "/api/events?client_id=a1&last_seq=5&email=***")
        self.assertEqual(server_log.redact("/api/pair?code=AB12CD"), "/api/pair?code=***")
        self.assertEqual(server_log.redact("/api/apps?limit=3"), "/api/apps?limit=3")

    def test_access_record_is_redacted_and_still_formats(self):
        record = logging.LogRecord("uvicorn.access", logging.INFO, "", 0, '%s - "%s %s HTTP/%s" %d',
                                   ("1.2.3.4:5", "GET", "/api/events?email=a@b.c", "1.1", 200), None)
        self.assertTrue(server_log.RedactFilter().filter(record))
        self.assertEqual(record.getMessage(), '1.2.3.4:5 - "GET /api/events?email=*** HTTP/1.1" 200')

    def test_rotation_keeps_the_old_lines_and_the_open_file_goes_on(self):
        with tempfile.TemporaryDirectory() as d:
            path = os.path.join(d, "server.log")
            with open(path, "a", encoding="utf-8") as f:
                f.write("old " * 100)
                f.flush()
                self.assertFalse(server_log.rotate(path, max_bytes=10_000))
                self.assertTrue(server_log.rotate(path, max_bytes=100, keep=2))
                f.write("new")
                f.flush()
                self.assertEqual(Path(path).read_text(encoding="utf-8"), "new")
                self.assertTrue(server_log.rotate(path, max_bytes=1, keep=2))
            self.assertEqual(Path(path + ".1").read_text(encoding="utf-8"), "new")
            self.assertTrue(Path(path + ".2").read_text(encoding="utf-8").startswith("old "))

    def test_missing_log_is_no_error(self):
        self.assertFalse(server_log.rotate(os.path.join(tempfile.gettempdir(), "no_such_agb.log")))


class EventLogTests(unittest.TestCase):
    def setUp(self):
        self.dir = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.dir, True)
        for name, value in (("DATA_DIR", self.dir), ("ACTIVE_LOG_PATH", self.dir / "event_log.jsonl")):
            patcher = mock.patch.object(event_log_module, name, value)
            patcher.start()
            self.addCleanup(patcher.stop)
        patcher = mock.patch.object(event_log_module.event_bus, "publish")
        patcher.start()
        self.addCleanup(patcher.stop)
        # An archive whose last entry is longer than one 4 KB block, as app.updated often is.
        with open(self.dir / "event_log.20260101-000000.jsonl", "w", encoding="utf-8") as f:
            for seq in (1, 2, 3):
                f.write(json.dumps({"seq": seq, "type": "app.updated", "app": "ş" * 90_000}, ensure_ascii=False) + "\n")
        self.log = event_log_module.EventLog()
        self.log.append("app.status_changed")

    def archives(self):
        return list(self.dir.glob("event_log.*.jsonl"))

    def test_a_consumed_archive_with_long_lines_is_deleted(self):
        self.assertEqual(self.log.prune_archives(2), 0)
        self.assertEqual(len(self.archives()), 1)
        self.assertEqual(self.log.prune_archives(3), 1)
        self.assertEqual(self.archives(), [])

    def test_replay_skips_what_the_client_has(self):
        self.assertEqual([e["seq"] for e in self.log.replay_since(1)], [2, 3, 4])
        with mock.patch.object(self.log, "_replay_file", wraps=self.log._replay_file) as read:
            self.assertEqual([e["seq"] for e in self.log.replay_since(3)], [4])
            self.assertEqual(read.call_count, 1)  # the old segment is not read again
            self.assertEqual(list(self.log.replay_since(4)), [])
            self.assertEqual(read.call_count, 1)


class PlayEditCleanupTests(unittest.TestCase):
    def test_only_a_real_problem_is_a_warning(self):
        with self.assertLogs(store_status.logger, logging.DEBUG) as logs:
            store_status._log_edit_cleanup("a.b", RuntimeError("This Edit has been deleted."))
            store_status._log_edit_cleanup("a.b", RuntimeError("503 service unavailable"))
        self.assertEqual([r.levelname for r in logs.records], ["DEBUG", "WARNING"])


if __name__ == "__main__":
    unittest.main()
