#!/usr/bin/env python3
"""AppManager - Central dashboard for managing app projects."""

import sys
import os
import shutil
import signal
import subprocess
import atexit
import time
import threading
import hmac
import hashlib
import secrets
import json
import psutil

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from config.settings_loader import get_settings, settings_exist
from core import server_log

_background_procs = []
_stopping = threading.Event()  # set once we are asked to end: the watchdogs start nothing new
_LOG_CHECK_SECONDS = 60
_STOP_GRACE_SECONDS = 8  # launchd kills the job after 20 s


def _kill_process_tree_by_pid(pid: int):
    """Kill a process and all its children by PID using psutil."""
    try:
        parent = psutil.Process(pid)
        children = parent.children(recursive=True)
        for child in reversed(children):
            try:
                child.kill()
            except (psutil.NoSuchProcess, psutil.AccessDenied):
                pass
        parent.kill()
    except (psutil.NoSuchProcess, psutil.AccessDenied):
        pass


def _kill_orphaned_processes():
    """Kill orphaned processes from previous AppManager sessions."""
    my_pid = os.getpid()
    killed = []

    # Patterns to match in command lines of orphaned processes
    orphan_cmdline_patterns = [
        "_auto.sh",        # automation scripts
        "_oneshot.sh",     # one-shot scripts
        "_task_",          # task scripts
        "claude.*-p",      # claude CLI in pipe mode
    ]
    orphan_name_patterns = [
        "cloudflared.exe",
        "cloudflared",
    ]

    # Never touch the processes this server was started from. Killing an
    # ancestor's tree kills this server too (it died silently, exit 15, when
    # started from an agent session).
    try:
        protected = {p.pid for p in psutil.Process(my_pid).parents()}
    except Exception:
        protected = set()

    try:
        for proc in psutil.process_iter(["pid", "name", "cmdline"]):
            try:
                if proc.pid == my_pid or proc.pid in protected:
                    continue
                name = (proc.info.get("name") or "").lower()
                cmdline = " ".join(proc.info.get("cmdline") or [])
                # The script patterns below are about shell scripts this server
                # generated. A bare "_task_" also sits inside ordinary tool
                # names (e.g. "mcp__scheduled-tasks__list_task_runs" on the
                # command line of every interactive agent session), so without
                # this guard each server start killed every open session.
                is_script = ".sh" in cmdline

                # Check name patterns
                for pattern in orphan_name_patterns:
                    if pattern.lower() in name:
                        print(f"[AutoGameBuilder] Killing orphaned {name} (pid={proc.pid})")
                        _kill_process_tree_by_pid(proc.pid)
                        killed.append(proc.pid)
                        break
                else:
                    # Check cmdline patterns
                    for pattern in orphan_cmdline_patterns:
                        if pattern in cmdline and is_script:
                            print(f"[AutoGameBuilder] Killing orphaned process (pid={proc.pid}): ...{pattern}...")
                            _kill_process_tree_by_pid(proc.pid)
                            killed.append(proc.pid)
                            break
            except (psutil.NoSuchProcess, psutil.AccessDenied):
                pass
    except Exception as e:
        print(f"[AutoGameBuilder] Orphan cleanup error: {e}")

    print(f"[AutoGameBuilder] Orphan process cleanup done ({len(killed)} killed)")


def start_background_services():
    """Start API server and Cloudflare tunnel in background."""
    settings = get_settings()
    api_dir = os.path.join(os.path.dirname(os.path.abspath(__file__)), "api")
    cloudflared = settings.get("cloudflared_path", "")

    # Kill orphaned processes from previous sessions before starting fresh
    _kill_orphaned_processes()

    # Start API server with auto-restart watchdog
    def _kill_port_holder(port):
        """Kill the process that listens on the given port (an old server)."""
        try:
            if os.name == "nt":
                result = subprocess.run(
                    ["netstat", "-ano"], capture_output=True, text=True,
                    creationflags=subprocess.CREATE_NO_WINDOW,
                )
                for line in result.stdout.splitlines():
                    if f":{port}" in line and "LISTENING" in line:
                        pid = int(line.strip().split()[-1])
                        if pid != os.getpid():
                            print(f"[AutoGameBuilder] Killing old process on port {port} (pid={pid})")
                            subprocess.run(
                                ["taskkill", "/PID", str(pid), "/F"],
                                capture_output=True,
                                creationflags=subprocess.CREATE_NO_WINDOW,
                            )
            else:
                result = subprocess.run(
                    # Listeners only: a plain ":port" also names every client
                    # of the server (the tunnel, a browser, a script).
                    ["lsof", "-nP", "-t", f"-iTCP:{port}", "-sTCP:LISTEN"],
                    capture_output=True, text=True,
                )
                for pid_str in result.stdout.strip().split():
                    if pid_str.isdigit():
                        pid = int(pid_str)
                        if pid != os.getpid():
                            print(f"[AutoGameBuilder] Killing old process on port {port} (pid={pid})")
                            try:
                                os.kill(pid, signal.SIGKILL)
                            except ProcessLookupError:
                                pass
        except Exception as e:
            print(f"[AutoGameBuilder] Port cleanup warning: {e}")

    log_path = os.path.join(api_dir, "server_crash.log")

    def _watch_log_size():
        while not _stopping.wait(_LOG_CHECK_SECONDS):
            try:
                server_log.rotate(log_path)
            except OSError as e:
                print(f"[AutoGameBuilder] Log rotation failed: {e}")

    threading.Thread(target=_watch_log_size, daemon=True).start()

    def _run_api_server():
        api_port = int(settings.get("port", 8000))
        _kill_port_holder(api_port)
        while not _stopping.is_set():
            # Append: the lines before a crash are the ones worth reading.
            log_file = open(log_path, "a", encoding="utf-8")
            log_file.write(f"--- server start {time.strftime('%Y-%m-%d %H:%M:%S')} ---\n")
            log_file.flush()
            try:
                host = settings.get("host", "0.0.0.0")
                port = str(settings.get("port", 8000))
                proc = subprocess.Popen(
                    [sys.executable, "-m", "uvicorn", "server:app", "--host", host, "--port", port,
                     # An open event stream (the phone app) would otherwise hold a stop forever.
                     "--timeout-graceful-shutdown", "5"],
                    cwd=api_dir,
                    stdout=log_file, stderr=log_file,
                    creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
                )
                _background_procs.append(proc)
                print(f"[AutoGameBuilder] API server started (pid={proc.pid})")
                exit_code = proc.wait()
                if proc in _background_procs:
                    _background_procs.remove(proc)
            finally:
                log_file.close()
            if _stopping.is_set():
                return
            print(f"[AutoGameBuilder] {time.strftime('%Y-%m-%d %H:%M:%S')} API server stopped "
                  f"(exit {exit_code}). Restarting in 5s...")
            if _stopping.wait(5):
                return
            # Clear the port before restarting
            _kill_port_holder(api_port)

    threading.Thread(target=_run_api_server, daemon=True).start()

    # Start Cloudflare tunnel with auto-restart watchdog
    def _run_tunnel():
        import re

        time.sleep(3)
        if not os.path.isfile(cloudflared):
            print("[AutoGameBuilder] cloudflared not found, tunnel skipped")
            return

        def _kv_put(key, value):
            """Write one KV key; True only when wrangler reports success."""
            kv_ns = settings.get("kv_namespace_id", "")
            if not kv_ns:
                return False
            wrangler = settings.get("wrangler_path", "") or shutil.which("wrangler") or "wrangler"
            try:
                done = subprocess.run(
                    [wrangler, "kv", "key", "put", "--namespace-id", kv_ns, key, value, "--remote"],
                    timeout=60, capture_output=True, text=True, encoding="utf-8", errors="replace",
                    creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
                )
            except Exception as e:
                print(f"[AutoGameBuilder] KV write of {key} failed: {e}")
                return False
            if done.returncode != 0:
                tail = (done.stderr or done.stdout or "").strip().splitlines()[-1:] or [""]
                print(f"[AutoGameBuilder] KV write of {key} failed (exit {done.returncode}): {tail[0][:200]}")
                return False
            return True

        def _register_tunnel(url):
            if not settings.get("kv_namespace_id", ""):
                print("[AutoGameBuilder] KV namespace ID not configured, skipping KV write")
                return True  # nothing to retry
            if not _kv_put("tunnel_url", url):
                return False
            hmac_secret = settings.get("hmac_secret", "")
            if hmac_secret:
                sig = hmac.new(hmac_secret.encode(), url.encode(), hashlib.sha256).hexdigest()
                if not _kv_put("tunnel_sig", sig):
                    return False
            print("[AutoGameBuilder] Tunnel URL + signature registered to KV")
            return True

        def _http_ok(url, timeout=10):
            import urllib.request
            try:
                with urllib.request.urlopen(url, timeout=timeout) as r:
                    return 200 <= r.status < 400
            except Exception:
                return False

        def _watch_tunnel(proc, url, kv_ok):
            """A quick tunnel can die while cloudflared keeps running (for
            example after the internet connection drops): the process-exit
            watchdog never notices and the phone keeps a dead address. Check
            the public address; when it stays unreachable while the local
            server and the internet are both fine, stop this cloudflared so
            the loop below starts a fresh tunnel and registers its address."""
            local = f"http://127.0.0.1:{settings.get('port', 8000)}/api/health"
            misses = 0
            time.sleep(45)  # let the new tunnel settle
            while proc.poll() is None:
                if not kv_ok:
                    kv_ok = _register_tunnel(url)
                if _http_ok(url + "/api/health"):
                    misses = 0
                elif not _http_ok(local, timeout=5):
                    misses = 0  # the API server itself is restarting: not a tunnel fault
                elif not _http_ok("https://www.cloudflare.com/cdn-cgi/trace"):
                    misses = 0  # no internet: a new tunnel would not help, wait for it
                else:
                    misses += 1
                    print(f"[AutoGameBuilder] Tunnel address not answering ({misses}/3)")
                    if misses >= 3:
                        print("[AutoGameBuilder] Tunnel is dead while cloudflared runs. Restarting it...")
                        _kill_process_tree_by_pid(proc.pid)
                        return
                time.sleep(60)

        restart_delay = 5  # seconds between restart attempts
        max_delay = 60     # max backoff delay
        consecutive_failures = 0

        while not _stopping.is_set():
            tunnel_port = settings.get("port", 8000)
            tunnel_proc = subprocess.Popen(
                [cloudflared, "tunnel", "--url", f"http://localhost:{tunnel_port}"],
                stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
            )
            _background_procs.append(tunnel_proc)
            print(f"[AutoGameBuilder] Cloudflare tunnel started (pid={tunnel_proc.pid})")

            # Read output lines to find the tunnel URL
            tunnel_url = None
            for _ in range(60):  # read up to 60 lines
                line = tunnel_proc.stdout.readline()
                if not line:
                    break
                text = line.decode("utf-8", errors="ignore")
                match = re.search(r"(https://[a-z0-9-]+\.trycloudflare\.com)", text)
                if match:
                    tunnel_url = match.group(1)
                    break

            if tunnel_url:
                print(f"[AutoGameBuilder] Tunnel URL: {tunnel_url}")
                consecutive_failures = 0  # reset on success
                # Push to Cloudflare KV so the phone app can find us. The write
                # is checked and repeated by the monitor below until it sticks:
                # a silent failure here leaves the phone on a dead address.
                kv_ok = _register_tunnel(tunnel_url)
                threading.Thread(
                    target=_watch_tunnel, args=(tunnel_proc, tunnel_url, kv_ok), daemon=True
                ).start()
            else:
                print("[AutoGameBuilder] Could not detect tunnel URL")
                consecutive_failures += 1

            # Drain output and wait for the process to exit
            try:
                while tunnel_proc.poll() is None:
                    tunnel_proc.stdout.readline()
            except Exception:
                pass

            # Process has exited — clean up and prepare to restart
            if tunnel_proc in _background_procs:
                _background_procs.remove(tunnel_proc)
            if _stopping.is_set():
                return
            exit_code = tunnel_proc.returncode
            if tunnel_url:
                # Tunnel was working but crashed — count as a failure now
                consecutive_failures += 1
            delay = min(restart_delay * (2 ** min(consecutive_failures, 4)), max_delay)
            print(f"[AutoGameBuilder] Cloudflare tunnel exited (code={exit_code}). Restarting in {delay}s...")
            time.sleep(delay)

    threading.Thread(target=_run_tunnel, daemon=True).start()


def cleanup():
    """Stop the API server and the tunnel, with everything they started."""
    _stopping.set()
    procs = list(_background_procs)
    tree = []
    for proc in procs:
        try:
            parent = psutil.Process(proc.pid)
            tree += [parent, *parent.children(recursive=True)]
            proc.terminate()  # lets the API server finish its own shutdown
        except (psutil.NoSuchProcess, psutil.AccessDenied, ProcessLookupError):
            pass
    _, alive = psutil.wait_procs(tree, timeout=_STOP_GRACE_SECONDS)
    for p in alive:
        try:
            p.kill()
        except (psutil.NoSuchProcess, psutil.AccessDenied):
            pass


def _on_stop_signal(signum, _frame):
    """launchd, a reboot and `kill` end us with SIGTERM. Python's exit hooks do
    not run then, and the API server and the tunnel would live on without us."""
    print(f"[AutoGameBuilder] {time.strftime('%Y-%m-%d %H:%M:%S')} Stopping (signal {signum})...")
    raise SystemExit(128 + signum)


def archive_old_logs():
    """Archive automation logs older than 1 month into zip files."""
    from datetime import datetime, timedelta
    import zipfile
    import glob

    cutoff = datetime.now() - timedelta(days=30)
    base_dir = os.path.dirname(os.path.abspath(__file__))

    # Scan all project auto_build_logs directories
    try:
        sys.path.insert(0, base_dir)
        from database.db_manager import DBManager
        db_path = os.path.join(base_dir, "app_manager.db")
        db = DBManager(db_path)
        apps = db.get_all_apps()
    except Exception as e:
        print(f"[AutoGameBuilder] Log archiver: can't load apps: {e}")
        return

    for app in apps:
        log_dir = os.path.join(app.project_path, "auto_build_logs")
        if not os.path.isdir(log_dir):
            continue
        old_logs = []
        for f in glob.glob(os.path.join(log_dir, "session_*.log")):
            try:
                mtime = datetime.fromtimestamp(os.path.getmtime(f))
                if mtime < cutoff:
                    old_logs.append(f)
            except Exception:
                pass
        if not old_logs:
            continue
        archive_path = os.path.join(log_dir, f"archived_logs_{datetime.now().strftime('%Y%m%d')}.zip")
        try:
            # Collect already-archived names to avoid duplicates
            existing_names = set()
            if os.path.isfile(archive_path):
                with zipfile.ZipFile(archive_path, "r") as zr:
                    existing_names = set(zr.namelist())
            with zipfile.ZipFile(archive_path, "a", zipfile.ZIP_DEFLATED) as zf:
                for f in old_logs:
                    basename = os.path.basename(f)
                    if basename not in existing_names:
                        zf.write(f, basename)
                    os.remove(f)
            print(f"[AutoGameBuilder] Archived {len(old_logs)} old logs for {app.name}")
        except Exception as e:
            print(f"[AutoGameBuilder] Log archive error ({app.name}): {e}")


def _ensure_security_keys():
    """Auto-generate API key and HMAC secret if not already set."""
    config_path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "config", "settings.json")
    try:
        with open(config_path, "r", encoding="utf-8") as f:
            config = json.load(f)
    except Exception:
        return

    security = config.setdefault("security", {})
    changed = False
    if not security.get("api_key"):
        security["api_key"] = secrets.token_urlsafe(32)
        changed = True
        print(f"[AutoGameBuilder] Generated new API key")
    if not security.get("hmac_secret"):
        security["hmac_secret"] = secrets.token_urlsafe(32)
        changed = True
        print(f"[AutoGameBuilder] Generated new HMAC secret")

    if changed:
        with open(config_path, "w", encoding="utf-8") as f:
            json.dump(config, f, indent=2)
        # Force settings reload so the rest of startup sees new keys
        get_settings(force_reload=True)


def main():
    if not settings_exist():
        # Run setup wizard from repo root
        root_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        sys.path.insert(0, root_dir)
        from setup_wizard import run_wizard
        run_wizard()

    _ensure_security_keys()
    archive_old_logs()
    atexit.register(cleanup)
    signal.signal(signal.SIGTERM, _on_stop_signal)
    if hasattr(signal, "SIGHUP"):
        signal.signal(signal.SIGHUP, _on_stop_signal)
    start_background_services()

    settings = get_settings()
    port = settings.get("port", 8000)
    print(f"[AutoGameBuilder] Server running at http://localhost:{port}")
    print("[AutoGameBuilder] Press Ctrl+C to stop")

    # Keep the process alive (API server runs in background thread)
    try:
        while True:
            time.sleep(1)
    except KeyboardInterrupt:
        print("\n[AutoGameBuilder] Shutting down...")


if __name__ == "__main__":
    main()
