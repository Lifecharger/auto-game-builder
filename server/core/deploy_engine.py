"""Deploy engine: build apps (Flutter/Godot/Unity/Phaser), auto-fix on failure, upload to Google Play."""

import logging
import os
import re
import shlex
import subprocess
import threading
import time
import json
import traceback

logger = logging.getLogger(__name__)
from datetime import datetime
from typing import Callable, Optional

from google.oauth2 import service_account
from googleapiclient.discovery import build as google_build
from googleapiclient.http import MediaFileUpload

from database.db_manager import DBManager
from database.models import App
from config.path_utils import to_unix_path
from core.event_log import event_log
from core import unity_project
from core import play_levelling
from core import play_retry
from core import agent_docs
SCOPES = ["https://www.googleapis.com/auth/androidpublisher"]

# Valid Google Play tracks
VALID_TRACKS = ["internal", "alpha", "beta", "production"]

# Wall-clock ceilings for the engines that build via a polled log file.
GODOT_MAX_BUILD_SECONDS = 900     # 15 min
UNITY_MAX_BUILD_SECONDS = 2700    # 45 min — IL2CPP Android builds are slow
# 12-16: a Flutter build hung silently for 5.7 h (Android Studio's  stuck before it started) and
# blocked the whole queue: the 600 s wait only began once the build's output closed. Normal builds: p90 2 min, max 9.
FLUTTER_MAX_BUILD_SECONDS = 2700  # 45 min in all
FLUTTER_SILENT_SECONDS = 900      # 15 min without a line of output

# Lines of the git-push agent's output kept as the event's `error` on failure.
GIT_PUSH_ERROR_TAIL_LINES = 15
_URL_CREDENTIALS = re.compile(r"(https?://)[^/\s@]+@")


def git_push_event(app_id, version, track, returncode, stdout):
    """Payload for the app.git_push event; a failed run carries the end of
    the agent's output as `error` (URL credentials masked) so clients can
    show why it failed."""
    payload = {"app_id": app_id, "ok": returncode == 0, "version": version, "track": track}
    if returncode != 0:
        lines = [ln for ln in (stdout or "").splitlines() if ln.strip()]
        tail = "\n".join(lines[-GIT_PUSH_ERROR_TAIL_LINES:])
        tail = _URL_CREDENTIALS.sub(r"\1***@", tail)
        payload["error"] = tail or f"git push agent exited with code {returncode} and no output"
    return payload

# Build targets per app type
BUILD_TARGETS = {
    "flutter": {
        "apk": {
            "label": "APK",
            # #332: --split-debug-info -> Dart symbols archived per versionCode
            "cmd_args": ["build", "apk", "--release", "--split-debug-info=build/symbols"],
            "output": "build/app/outputs/flutter-apk/app-release.apk",
        },
        "aab": {
            "label": "AAB",
            "cmd_args": ["build", "appbundle", "--release", "--split-debug-info=build/symbols"],
            "output": "build/app/outputs/bundle/release/app-release.aab",
        },
        "exe": {
            "label": "Windows",
            "cmd_args": ["build", "windows", "--release"],
            "output": "build/windows/x64/runner/Release",
        },
        "web": {
            "label": "Web",
            "cmd_args": ["build", "web", "--release"],
            "output": "build/web",
        },
        "ios": {
            "label": "iOS",
            "cmd_args": ["build", "ipa", "--release"],
            "output": "build/ios/ipa",
        },
        "dual": {
            "label": "Dual (AAB + iOS)",
            "cmd_args": ["dual"],
            "output": "build",
        },
    },
    "godot": {
        "apk": {
            "label": "APK",
            "preset": "Android APK",
            "output": "build/{slug}.apk",
        },
        "aab": {
            "label": "AAB",
            "preset": "Android AAB",
            "output": "build/{slug}.aab",
        },
        "windows": {
            "label": "Windows",
            "preset": "Windows Desktop",
            "output": "build/{slug}.exe",
        },
        "web": {
            "label": "Web",
            "preset": "Web",
            "output": "build/{slug}.html",
        },
        "linux": {
            "label": "Linux",
            "preset": "Linux",
            "output": "build/{slug}.x86_64",
        },
        # 2026-11-23: built by AppleManager.build_godot_ipa (preset "iOS" is created on demand)
        "ios": {
            "label": "iOS",
            "preset": "iOS",
            "output": "build/ios/ipa",
        },
        "dual": {
            "label": "Dual (AAB + iOS)",
            "preset": "",
            "output": "build",
        },
    },
    # Unity has no CLI export command — every target runs a static C# method
    # inside the project (see core/unity_project.py). Output paths mirror what
    # Assets/Editor/BuildPlayer.cs writes.
    "unity": {
        "apk": {
            "label": "APK",
            "output": "build/{slug}.apk",
        },
        "aab": {
            "label": "AAB",
            "output": "build/{slug}.aab",
        },
        "debug": {
            "label": "Debug APK",
            "output": "build/{slug}.apk",
        },
    },
    "phaser": {
        "apk": {
            "label": "APK",
            "gradle_task": "assembleRelease",
            "output": "android/app/build/outputs/apk/release/app-release.apk",
        },
        "aab": {
            "label": "AAB",
            "gradle_task": "bundleRelease",
            "output": "android/app/build/outputs/bundle/release/app-release.aab",
        },
        "debug": {
            "label": "Debug APK",
            "gradle_task": "assembleDebug",
            "output": "android/app/build/outputs/apk/debug/app-debug.apk",
        },
        "web": {
            "label": "Web (dist/)",
            "gradle_task": None,  # web build only, no Android wrapping
            "output": "dist",
        },
    },
}



from config.settings_loader import platform_block, platform_enabled  # noqa: E402


def platform_target(build_target: str) -> tuple[str, str]:
    """The target to build under the platform switches (owner 12-08), and a refusal ('' = go).
    dual -> aab when Apple is off (ios when Android is off); ios refused without Apple; aab/apk refused without
    Android. Other targets (web, windows, linux, exe) are not store builds and always go."""
    android, apple = platform_enabled("android"), platform_enabled("apple")
    if build_target == "dual":
        if android and apple:
            return "dual", ""
        if android:
            return "aab", ""
        if apple:
            return "ios", ""
        return build_target, platform_block("android") + "; " + platform_block("apple")
    if build_target == "ios" and not apple:
        return build_target, platform_block("apple")
    if build_target in ("aab", "apk") and not android:
        return build_target, platform_block("android")
    return build_target, ""

class DeployEngine:
    @staticmethod
    def _resolve_flutter_root(project_path: str) -> str:
        """Find the directory containing pubspec.yaml for Flutter projects.

        If pubspec.yaml is not at project_path, check common subdirectories.
        Returns the resolved path, or project_path unchanged as fallback.
        """
        if os.path.isfile(os.path.join(project_path, "pubspec.yaml")):
            return project_path
        for subdir in ("app", "src", "client", "frontend", "mobile"):
            candidate = os.path.join(project_path, subdir)
            if os.path.isfile(os.path.join(candidate, "pubspec.yaml")):
                return candidate
        return project_path

    def __init__(self, db: DBManager, settings: dict):
        self.db = db
        self.settings = settings
        try:
            from core.apple_manager import AppleManager
            self.apple = AppleManager(settings or {})
        except Exception:
            self.apple = None
        self._active_deploys: dict[int, dict] = {}  # app_id -> status
        self._active_processes: dict[int, subprocess.Popen] = {}  # app_id -> build subprocess
        self._cancelled: set[int] = set()  # app_ids with cancelled deploys
        # Who queued the current/last deploy of each app (users.id). Read when
        # the build row is created so builds.started_by_user_id is recorded.
        self._started_by: dict[int, Optional[int]] = {}
        self._shutting_down = False
        # Serialize Godot/Unity builds — both drive Gradle and collide on the
        # daemon (and Unity additionally on its single-editor project lock).
        self._engine_build_lock = threading.Lock()
        self._deploy_queue: list[tuple] = []  # sequential deploy queue
        self._deploy_queue_lock = threading.RLock()
        # A popped job still owns its app while waiting on gpu_lane or cleaning
        # up cancellation. A retry must not clear that job's cancellation flag.
        self._inflight: set[int] = set()
        self._deploy_worker_running = False
        self._callbacks: dict[str, list[Callable]] = {
            "deploy_status": [],
        }

    def on(self, event: str, callback: Callable):
        if event in self._callbacks:
            self._callbacks[event].append(callback)

    def _emit(self, event: str, *args):
        for cb in self._callbacks.get(event, []):
            try:
                cb(*args)
            except Exception:
                pass

    def _set_app_status(self, app_id: int, status: str, **extra):
        """Wrap db.update_app(status=...) and record an `app.status_changed`
        op in the event log so any connected dashboard flips the card
        colour immediately. The log persists the op — reconnecting clients
        catch up by seq instead of missing the transition."""
        if self._is_cancelled(app_id) and status != "idle":
            return
        self.db.update_app(app_id, status=status, **extra)
        event_log.append(
            "app.status_changed",
            {"app_id": app_id, "status": status},
        )

    def cancel(self, app_id: int) -> dict:
        """Cancel an active deploy/build for the given app."""
        with self._deploy_queue_lock:
            return self._cancel_locked(app_id)

    def _cancel_locked(self, app_id: int) -> dict:
        self._cancelled.add(app_id)
        from . import gpu_lane
        gpu_lane.cancel_ticket(job_id=f"build:{app_id}")

        # Drop any jobs still waiting in the queue for this app. Leaving them
        # in place resurrected cancelled deploys: the stale tuple kept its
        # original upload flag while a later deploy() call overwrote the
        # visible status, so a "build-only" request could silently upload.
        with self._deploy_queue_lock:
            self._deploy_queue = [
                job for job in self._deploy_queue if job[0].id != app_id
            ]

        # Kill active build subprocess and its entire process tree
        proc = self._active_processes.get(app_id)
        if proc and proc.poll() is None:
            try:
                import psutil
                parent = psutil.Process(proc.pid)
                children = parent.children(recursive=True)
                for child in reversed(children):
                    try:
                        child.kill()
                    except (psutil.NoSuchProcess, psutil.AccessDenied):
                        pass
                try:
                    parent.kill()
                except (psutil.NoSuchProcess, psutil.AccessDenied):
                    pass
                psutil.wait_procs(children + [parent], timeout=5)
            except Exception:
                try:
                    proc.kill()
                except Exception:
                    pass

        self._update_status(app_id, phase="failed", message="Build cancelled by user")
        self._active_processes.pop(app_id, None)
        self._set_app_status(app_id, "idle")
        return {"ok": True, "message": "Build cancelled"}

    def _is_cancelled(self, app_id: int) -> bool:
        return app_id in self._cancelled

    def get_status(self, app_id: int) -> Optional[dict]:
        return self._active_deploys.get(app_id)

    def get_targets(self, app_type: str) -> dict:
        """Return available build targets for an app type."""
        return BUILD_TARGETS.get(app_type, {})

    def shutdown(self):
        """Gracefully terminate all active build subprocesses."""
        self._shutting_down = True
        for app_id, proc in list(self._active_processes.items()):
            try:
                if proc.poll() is None:
                    print(f"[DeployEngine] Terminating build process for app {app_id} (pid={proc.pid})")
                    try:
                        import psutil
                        parent = psutil.Process(proc.pid)
                        children = parent.children(recursive=True)
                        for child in reversed(children):
                            try:
                                child.kill()
                            except (psutil.NoSuchProcess, psutil.AccessDenied):
                                pass
                        parent.kill()
                        psutil.wait_procs(children + [parent], timeout=5)
                    except Exception:
                        proc.kill()
            except Exception:
                pass
        self._active_processes.clear()

    def deploy(self, app: App, track: str = "internal", build_target: str = "aab",
               upload: bool = False, max_retries: int = 2,
               started_by_user_id: Optional[int] = None) -> dict:
        """Start build (and optional deploy) in background.

        The queue is global (one build machine); `started_by_user_id` only
        records who asked for it."""
        with self._deploy_queue_lock:
            result = self._enqueue_deploy(app, track, build_target, upload, max_retries)
            if result.get("ok"):
                self._started_by[app.id] = started_by_user_id
                if app.id in self._active_deploys:
                    self._active_deploys[app.id]["started_by_user_id"] = started_by_user_id
            return result

    def _enqueue_deploy(self, app: App, track: str, build_target: str,
                        upload: bool, max_retries: int) -> dict:
        if self._shutting_down:
            return {"error": "Build service is shutting down"}
        if upload and track not in VALID_TRACKS:
            return {"error": f"Invalid track: {track}. Must be one of {VALID_TRACKS}"}

        targets = BUILD_TARGETS.get(app.app_type, {})
        if build_target not in targets:
            return {"error": f"Invalid target '{build_target}' for {app.app_type}. Valid: {list(targets.keys())}"}

        # Owner 12-08: a platform switched off in settings refuses its builds and uploads, whoever asked.
        build_target, refused = platform_target(build_target)
        if refused:
            return {"error": refused}

        if upload and not app.package_name:
            return {"error": "App has no package_name set"}

        if app_id := app.id:
            if app_id in self._inflight:
                return {"error": "Build still active or finishing cancellation; retry when it stops"}
            if app_id in self._active_deploys and self._active_deploys[app_id].get("phase") not in ("done", "failed"):
                return {"error": "Build already in progress"}
            # A queued tuple can outlive its visible status (e.g. after a
            # cancel), so check the queue itself — a second job for the same
            # app would overwrite the status record and mask the first job's
            # actual track/upload flags.
            with self._deploy_queue_lock:
                if any(job[0].id == app_id for job in self._deploy_queue):
                    return {"error": "Build already queued"}
            # All previous work is now finished; only this accepted request
            # may reset cancellation.
            self._cancelled.discard(app_id)

        target_label = targets[build_target]["label"]
        status = {
            "app_id": app.id,
            "track": track,
            "build_target": build_target,
            "upload": upload,
            "phase": "starting",
            "message": f"Starting {target_label} build...",
            "started_at": datetime.now().isoformat(),
            "build_id": None,
            "attempt": 0,
            "max_retries": max_retries,
        }
        self._active_deploys[app.id] = status

        # Queue the deploy instead of spawning a thread per request.
        # A single worker thread processes them one-by-one, preventing
        # network overload when many deploys are triggered at once.
        #
        # queue_pos and worker_was_running must be captured INSIDE the
        # lock — reading len() outside the lock produced duplicate
        # position numbers when multiple requests raced.
        #
        # The 'queued' status + deploy_status update also happen inside
        # the lock. If we released the lock first and set status after,
        # the worker could pop this job and flip the DB status to
        # 'building' before our 'queued' write landed, overwriting it
        # and leaving the card stuck on 'queued' forever. Holding the
        # lock guarantees we win the ordering: queued is written, lock
        # releases, then the worker is free to run and flip to building.
        with self._deploy_queue_lock:
            worker_was_running = self._deploy_worker_running
            self._deploy_queue.append((app, track, build_target, upload, max_retries))
            queue_pos = len(self._deploy_queue)
            self._update_status(app.id, phase="queued", message=f"Queued (position {queue_pos})")
            self._set_app_status(app.id, "queued")
            if not self._deploy_worker_running:
                self._deploy_worker_running = True
                threading.Thread(target=self._deploy_worker, daemon=True).start()

        msg = f"Building {target_label}"
        if upload:
            msg += f" + upload to {track}"
        if worker_was_running:
            msg += f" (queued #{queue_pos})"
        return {"ok": True, "message": msg}

    # Memory guard (owner 12-08, after the Mac went down): settings deploy.min_free_gb (default 2.0) and
    # deploy.memory_wait_minutes (default 20). Past the wait the build runs anyway: a slow build beats none.
    def _wait_for_memory(self, app: App) -> bool:
        try:
            import psutil
            from config.settings_loader import get_live_setting
            need = float(get_live_setting("deploy", "min_free_gb", 2.0))
            limit = float(get_live_setting("deploy", "memory_wait_minutes", 20)) * 60
        except Exception:
            return True
        waited = 0.0
        while True:
            free = psutil.virtual_memory().available / 2 ** 30
            if free >= need or waited >= limit:
                return True
            if self._is_cancelled(app.id):
                return False
            self._update_status(app.id, phase="waiting",
                                message=f"Waiting for free memory ({free:.1f} GB free, {need:.1f} GB needed)")
            time.sleep(15)
            waited += 15

    def _deploy_worker(self):
        """Process queued deploys one at a time."""
        while True:
            with self._deploy_queue_lock:
                if not self._deploy_queue:
                    self._deploy_worker_running = False
                    return
                job = self._deploy_queue.pop(0)
                self._inflight.add(job[0].id)
                remaining = list(self._deploy_queue)
            # Refresh queued-position messages for items still waiting.
            # Positions shift down as each job is popped; without this
            # refresh, stale numbers collided (two cards reading #8).
            for pos, q_job in enumerate(remaining, start=1):
                q_app = q_job[0]
                self._update_status(
                    q_app.id,
                    phase="queued",
                    message=f"Queued (position {pos})",
                )
            try:
                self._run_deploy(*job)
            except Exception as e:
                import logging
                logging.getLogger(__name__).error("deploy worker error: %s", e)
                self._update_status(job[0].id, phase="failed", message=str(e))
                self._set_app_status(job[0].id, "idle")
            finally:
                with self._deploy_queue_lock:
                    self._inflight.discard(job[0].id)

    def retry_upload(self, app: App, track: str,
                     started_by_user_id: Optional[int] = None) -> dict:
        """Upload the last built AAB again, without a build, in the background."""
        if track not in VALID_TRACKS:
            return {"error": f"Invalid track: {track}. Must be one of {VALID_TRACKS}"}
        aab_path = self._get_build_output(app, "aab")
        if not aab_path or not os.path.isfile(aab_path):
            return {"error": f"No AAB found at {aab_path}. Build first.", "missing": True}
        with self._deploy_queue_lock:
            active = (self._active_deploys.get(app.id) or {}).get("phase")
            if (app.id in self._inflight or active not in (None, "done", "failed")
                    or any(job[0].id == app.id for job in self._deploy_queue)):
                return {"error": "A build or upload of this app is already in progress"}
            # An earlier cancel must not mute this upload's status.
            self._cancelled.discard(app.id)
            self._inflight.add(app.id)
            self._started_by[app.id] = started_by_user_id
            self._active_deploys[app.id] = {
                "app_id": app.id, "track": track, "build_target": "aab", "upload": True,
                "phase": "uploading", "message": f"Re-uploading to {track}...",
                "started_at": datetime.now().isoformat(),
                "started_by_user_id": started_by_user_id,
            }
        threading.Thread(target=self._run_retry_upload, args=(app, aab_path, track),
                         daemon=True, name=f"retry-upload-{app.id}").start()
        return {"ok": True, "message": f"Re-uploading AAB to {track}"}

    def _run_retry_upload(self, app: App, aab_path: str, track: str):
        try:
            result = self._upload_to_play(app, aab_path, track)
        except Exception as e:
            logger.exception("retry upload of app %s failed", app.id)
            result = {"error": str(e)}
        finally:
            with self._deploy_queue_lock:
                self._inflight.discard(app.id)
        if result.get("ok"):
            self.db.update_app(app.id, last_upload_track=track,
                               last_upload_at=datetime.now().isoformat())
            self._set_app_status(app.id, "idle")
            self._update_status(app.id, phase="done",
                                message=f"Upload succeeded to {track}"
                                        + play_levelling.message_suffix(result))
        else:
            self._update_status(app.id, phase="failed",
                                message=f"Upload failed: {result.get('error', '?')}")

    def _update_status(self, app_id: int, **kwargs):
        if self._is_cancelled(app_id) and kwargs.get("phase") != "failed":
            return
        if app_id in self._active_deploys:
            self._active_deploys[app_id].update(kwargs)
            self._emit("deploy_status", app_id, self._active_deploys[app_id])

    def _run_deploy(self, app: App, track: str, build_target: str, upload: bool, max_retries: int):
        """Run one build in the shared lane (`gpu_lane`).

        A build waits until the lane is free, so two heavy jobs never run at the
        same time, and it is visible on the queue screen like any other job.
        """
        etiket = "build: %s %s" % (app.name or app.id, build_target)
        from . import gpu_lane
        with self._deploy_queue_lock:
            if self._is_cancelled(app.id):
                return
            ticket = gpu_lane.reserve(etiket, kind="build", job_id=f"build:{app.id}")
        try:
            with gpu_lane.hold_reserved(ticket):
                if self._is_cancelled(app.id):
                    return
                return self._run_deploy_inner(app, track, build_target, upload, max_retries)
        except gpu_lane.LaneCancelled:
            self._update_status(app.id, phase="failed", message="Build cancelled by user")
            self._set_app_status(app.id, "idle")

    def _run_deploy_inner(self, app: App, track: str, build_target: str, upload: bool,
                          max_retries: int):
        try:

            # The switch is read again when the job runs: it may have been turned off while the job waited.
            build_target, refused = platform_target(build_target)
            if refused:
                self._update_status(app.id, phase="failed", message=refused)
                self._set_app_status(app.id, "idle")
                return

            # A build needs several GB (Gradle, Xcode); with the Mac nearly out of memory (another session's
            # simulation, a stuck process) it waits a little instead of pushing the machine into a freeze.
            if not self._wait_for_memory(app):
                return

            targets = BUILD_TARGETS.get(app.app_type, {})
            target_info = targets.get(build_target, {})
            target_label = target_info.get("label", build_target)

            # Step 1: Bump version
            new_version = None
            if build_target in ("aab", "apk", "ios", "dual"):
                if self._is_cancelled(app.id):
                    return
                self._update_status(app.id, phase="versioning", message="Bumping version...")
                new_version = self._bump_version(app)
                if new_version:
                    self._update_status(app.id, message=f"Version bumped to {new_version}")
                    self.db.update_app(app.id, current_version=new_version)

            # Step 1.5: Dual Deploy (Sequential AAB + iOS IPA)
            if build_target == "dual":
                return self._run_deploy_dual(app, track, upload, max_retries, new_version)

            # Step 2: Build (with retry on failure)
            output_path = None
            for attempt in range(1, max_retries + 2):
                if self._is_cancelled(app.id):
                    return
                self._update_status(
                    app.id, phase="building", attempt=attempt,
                    message=f"Building {target_label} (attempt {attempt})..."
                )

                if build_target == "ios":
                    build_id = self._run_build_ios(app, version=new_version)
                else:
                    build_id = self._run_build(app, build_target, version=new_version)
                self._update_status(app.id, build_id=build_id)

                build = self._wait_for_build(build_id, timeout=900)
                if build and build.status == "success":
                    output_path = build.output_path
                    # Mark all completed tasks as "built"
                    self._mark_tasks_built(app, new_version or app.current_version)
                    # Cap the built-task pile so the tasklist doesn't bloat to
                    # 500+ entries (which makes mobile pulls slow over Cloudflare).
                    self._archive_built_overflow(app)
                    break

                # Check if build hung vs failed
                was_hung = build and build.log_output and "[HUNG]" in build.log_output

                # Don't auto-fix if build was cancelled by user
                if self._is_cancelled(app.id):
                    return

                if attempt <= max_retries:
                    if was_hung:
                        self._update_status(
                            app.id, phase="fixing",
                            message=f"Build hung. Diagnosing scripts (attempt {attempt}/{max_retries})..."
                        )
                        fixed = self._auto_fix_hung_build(app)
                    else:
                        self._update_status(
                            app.id, phase="fixing",
                            message=f"Build failed. Auto-fixing (attempt {attempt}/{max_retries})..."
                        )
                        fixed = self._auto_fix_build(app, build)
                    if not fixed:
                        # Don't give up on first auto-fix failure — still retry the build
                        # (failure might be transient: stale process, file lock, network, etc.)
                        if was_hung:
                            self._update_status(
                                app.id, phase="retrying",
                                message=f"No script errors found. Retrying build (attempt {attempt + 1})..."
                            )
                        else:
                            self._update_status(
                                app.id, phase="retrying",
                                message=f"Auto-fix could not apply changes. Retrying build (attempt {attempt + 1})..."
                            )
                        continue
                else:
                    self._update_status(
                        app.id, phase="failed",
                        message=f"Build {'hung' if was_hung else 'failed'} after {max_retries + 1} attempts"
                    )
                    self._set_app_status(app.id, "error")
                    return

            if not output_path or not os.path.exists(output_path):
                self._update_status(
                    app.id, phase="failed",
                    message=f"Build output not found at {output_path}"
                )
                self._set_app_status(app.id, "error")
                return

            # Step 3: Upload to Google Play (only if upload=True and target is aab)
            if upload and build_target == "aab":
                if self._is_cancelled(app.id):
                    return
                # Flip the persisted app.status from 'building' to 'uploading'
                # so the dashboard card reflects the distinct phase — the
                # binary is done, we're now waiting on Google Play.
                self._set_app_status(app.id, "uploading")
                upload_result = None
                for upload_attempt in range(1, 4):
                    if self._is_cancelled(app.id):
                        return
                    self._update_status(
                        app.id, phase="uploading",
                        message=f"Uploading to Google Play ({track})... attempt {upload_attempt}/3"
                    )
                    upload_result = self._upload_to_play(app, output_path, track)
                    # "final": trying again can't help (release gate, platform
                    # switched off) or would send the same bundle twice.
                    if upload_result.get("ok") or upload_result.get("final"):
                        break
                    if upload_attempt < 3:
                        self._update_status(
                            app.id, phase="upload_retry",
                            message=f"Upload failed: {upload_result.get('error', '?')}. Retrying in 10s..."
                        )
                        time.sleep(10)

                if upload_result and upload_result.get("ok"):
                    self._update_status(
                        app.id, phase="done",
                        message=f"Deployed to {track}: v{new_version or app.current_version}"
                                + play_levelling.message_suffix(upload_result)
                                + (" (draft release: send it for review in Play Console)"
                                   if upload_result.get("release_status") == "draft" and track != "internal" else "")
                    )
                    publish_map = {
                        "internal": "internal_test",
                        "alpha": "external_test",
                        "beta": "external_test",
                        "production": "published",
                    }
                    self._set_app_status(
                        app.id,
                        "idle",
                        publish_status=publish_map.get(track, "internal_test"),
                        last_upload_track=track,
                        last_upload_at=datetime.now().isoformat(),
                    )
                    # Fire-and-forget: if the app has a GitHub remote configured,
                    # spawn a Claude agent in a daemon thread to commit and push.
                    # Runs off the deploy queue so the next deploy isn't blocked.
                    self._maybe_git_push(app, new_version or app.current_version, track)
                else:
                    err = upload_result.get("error", "Unknown") if upload_result else "No result"
                    self._update_status(
                        app.id, phase="failed",
                        message=f"Upload failed: {err}" if (upload_result or {}).get("final")
                                else f"Upload failed after 3 attempts: {err}"
                    )
                    self._set_app_status(app.id, "error")
            elif upload and build_target == "ios":
                if self._is_cancelled(app.id):
                    return
                self._set_app_status(app.id, "uploading")
                self._update_status(
                    app.id, phase="uploading",
                    message=f"Uploading to Apple App Store Connect / TestFlight ({track})..."
                )
                upload_result = self.apple.upload_to_app_store(output_path, track=track)
                if upload_result.get("ok"):
                    self._update_status(
                        app.id, phase="done",
                        message=f"Deployed to iOS ({track}): v{new_version or app.current_version}"
                    )
                    publish_map = {
                        "internal": "internal_test",
                        "alpha": "external_test",
                        "beta": "external_test",
                        "production": "published",
                    }
                    self._set_app_status(
                        app.id,
                        "idle",
                        publish_status=publish_map.get(track, "internal_test"),
                        last_ios_upload_track=track,
                        last_ios_upload_at=datetime.now().isoformat(),
                        last_ios_build_status="success",
                    )
                    self._maybe_git_push(app, new_version or app.current_version, track)
                else:
                    err = upload_result.get("error", "Unknown error")
                    self._update_status(
                        app.id, phase="failed",
                        message=f"iOS Upload failed: {err}"
                    )
                    self._set_app_status(app.id, "error", last_ios_build_status="failed")
            else:
                # Build-only complete
                self._update_status(
                    app.id, phase="done",
                    message=f"{target_label} build complete: {output_path}"
                )
                if build_target == "ios":
                    self.db.update_app(app.id, last_ios_build_status="success")
                self._set_app_status(app.id, "idle")

        except Exception as e:
            self._update_status(
                app.id, phase="failed",
                message=f"Deploy error: {str(e)}"
            )
            self._set_app_status(app.id, "error")
        finally:
            self._active_processes.pop(app.id, None)

    def _run_deploy_dual(self, app: App, track: str, upload: bool, max_retries: int, new_version: Optional[str]):
        """Run sequential Dual Deploy: Android AAB (+ Google Play upload), then iOS IPA (+ App Store upload).
        Apple switched off in settings (platforms.apple) stops before the iOS phase (apple_manager refuses too)."""
        target_version = new_version or app.current_version
        try:
            # ── 1. Android Phase ──
            self._update_status(app.id, phase="building", message="Dual Deploy (1/2): Building Android AAB...")
            aab_path = None
            for attempt in range(1, max_retries + 2):
                if self._is_cancelled(app.id):
                    return
                self._update_status(
                    app.id, phase="building", attempt=attempt,
                    message=f"Dual Deploy (1/2): Building AAB (attempt {attempt})..."
                )
                build_id = self._run_build(app, "aab", version=target_version)
                self._update_status(app.id, build_id=build_id)
                build = self._wait_for_build(build_id, timeout=900)
                if build and build.status == "success":
                    aab_path = build.output_path
                    break
                if attempt <= max_retries:
                    self._update_status(app.id, phase="fixing", message=f"Android build failed. Auto-fixing (attempt {attempt}/{max_retries})...")
                    self._auto_fix_build(app, build)
                else:
                    self._update_status(app.id, phase="failed", message="Dual Deploy failed during Android build")
                    self._set_app_status(app.id, "error")
                    return

            levelling_suffix = ""
            if upload and aab_path and os.path.exists(aab_path):
                self._set_app_status(app.id, "uploading")
                self._update_status(app.id, phase="uploading", message=f"Dual Deploy (1/2): Uploading AAB to Google Play ({track})...")
                upload_result = self._upload_to_play(app, aab_path, track)
                if upload_result.get("ok"):
                    levelling_suffix = play_levelling.message_suffix(upload_result)
                    self.db.update_app(
                        app.id,
                        last_upload_track=track,
                        last_upload_at=datetime.now().isoformat(),
                    )
                else:
                    err = upload_result.get("error", "Unknown")
                    self._update_status(app.id, phase="failed", message=f"Dual Deploy: Google Play upload failed: {err}")
                    self._set_app_status(app.id, "error")
                    return

            # ── 2. iOS Phase ──
            self._update_status(app.id, phase="building", message="Dual Deploy (2/2): Building iOS IPA...")
            ipa_path = None
            for attempt in range(1, max_retries + 2):
                if self._is_cancelled(app.id):
                    return
                self._update_status(
                    app.id, phase="building", attempt=attempt,
                    message=f"Dual Deploy (2/2): Building IPA (attempt {attempt})..."
                )
                build_id = self._run_build_ios(app, version=target_version)
                self._update_status(app.id, build_id=build_id)
                build = self._wait_for_build(build_id, timeout=900)
                if build and build.status == "success":
                    ipa_path = build.output_path
                    break
                if attempt <= max_retries:
                    self._update_status(app.id, phase="fixing", message=f"iOS build failed. Auto-fixing (attempt {attempt}/{max_retries})...")
                    self._auto_fix_build(app, build)
                else:
                    self._update_status(app.id, phase="failed", message="Dual Deploy failed during iOS build")
                    self._set_app_status(app.id, "error", last_ios_build_status="failed")
                    return

            if upload and ipa_path and os.path.exists(ipa_path):
                self._set_app_status(app.id, "uploading")
                self._update_status(app.id, phase="uploading", message=f"Dual Deploy (2/2): Uploading IPA to Apple App Store Connect ({track})...")
                ios_upload = self.apple.upload_to_app_store(ipa_path, track=track)
                if ios_upload.get("ok"):
                    self.db.update_app(
                        app.id,
                        last_ios_upload_track=track,
                        last_ios_upload_at=datetime.now().isoformat(),
                        last_ios_build_status="success",
                    )
                else:
                    err = ios_upload.get("error", "Unknown")
                    self._update_status(app.id, phase="failed", message=f"Dual Deploy: Apple App Store upload failed: {err}")
                    self._set_app_status(app.id, "error", last_ios_build_status="failed")
                    return
            elif ipa_path and os.path.exists(ipa_path):
                self.db.update_app(app.id, last_ios_build_status="success")

            # ── 3. Finalize ──
            self._mark_tasks_built(app, target_version)
            self._archive_built_overflow(app)
            publish_map = {
                "internal": "internal_test",
                "alpha": "external_test",
                "beta": "external_test",
                "production": "published",
            }
            self._set_app_status(
                app.id, "idle",
                publish_status=publish_map.get(track, "internal_test"),
            )
            msg = f"Dual build complete: v{target_version}"
            if upload:
                msg = f"Dual deployed to Android ({track}) & iOS ({track}): v{target_version}{levelling_suffix}"
            self._update_status(app.id, phase="done", message=msg)
            if upload:
                self._maybe_git_push(app, target_version, track)

        except Exception as e:
            self._update_status(app.id, phase="failed", message=f"Dual deploy error: {str(e)}")
            self._set_app_status(app.id, "error")
        finally:
            self._active_processes.pop(app.id, None)

    def _bump_version(self, app: App) -> Optional[str]:
        """Bump patch version and build number."""
        try:
            if app.app_type == "flutter":
                return self._bump_flutter_version(app)
            elif app.app_type == "godot":
                return self._bump_godot_version(app)
            elif app.app_type == "unity":
                return self._bump_unity_version(app)
            elif app.app_type == "phaser":
                return self._bump_phaser_version(app)
        except Exception as e:
            self._update_status(app.id, message=f"Version bump warning: {e}")
        return None

    def _bump_flutter_version(self, app: App) -> Optional[str]:
        flutter_root = self._resolve_flutter_root(app.project_path)
        pubspec = os.path.join(flutter_root, "pubspec.yaml")
        if not os.path.isfile(pubspec):
            return None
        with open(pubspec, "r", encoding="utf-8") as f:
            content = f.read()
        match = re.search(r"version:\s*(\d+)\.(\d+)\.(\d+)\+(\d+)", content)
        if not match:
            return None
        major, minor, patch, build_num = int(match.group(1)), int(match.group(2)), int(match.group(3)), int(match.group(4))
        patch += 1
        build_num += 1
        new_version = f"{major}.{minor}.{patch}+{build_num}"
        content = re.sub(r"version:\s*\d+\.\d+\.\d+\+\d+", f"version: {new_version}", content)
        with open(pubspec, "w", encoding="utf-8") as f:
            f.write(content)
        return new_version

    def _bump_phaser_version(self, app: App) -> Optional[str]:
        """Bump patch version in package.json + Android versionCode/versionName.

        Google Play requires a strictly-increasing versionCode per upload, so we
        bump android/app/build.gradle each build (once it exists from cap add android).
        """
        pkg_json = os.path.join(app.project_path, "package.json")
        if not os.path.isfile(pkg_json):
            return None
        with open(pkg_json, "r", encoding="utf-8") as f:
            content = f.read()
        match = re.search(r'"version":\s*"(\d+)\.(\d+)\.(\d+)"', content)
        if not match:
            return None
        major, minor, patch = int(match.group(1)), int(match.group(2)), int(match.group(3))
        patch += 1
        new_version = f"{major}.{minor}.{patch}"
        content = re.sub(
            r'"version":\s*"\d+\.\d+\.\d+"',
            f'"version": "{new_version}"',
            content, count=1,
        )
        with open(pkg_json, "w", encoding="utf-8") as f:
            f.write(content)

        # Bump Android versionCode + versionName if the Android project exists.
        # (First build is pre-cap-add-android, so this is skipped then.)
        gradle = os.path.join(app.project_path, "android", "app", "build.gradle")
        if os.path.isfile(gradle):
            with open(gradle, "r", encoding="utf-8") as f:
                gc = f.read()
            vcode_match = re.search(r'versionCode\s+(\d+)', gc)
            if vcode_match:
                new_vcode = int(vcode_match.group(1)) + 1
                gc = re.sub(r'versionCode\s+\d+', f'versionCode {new_vcode}', gc, count=1)
            gc = re.sub(r'versionName\s+"[^"]*"', f'versionName "{new_version}"', gc, count=1)
            with open(gradle, "w", encoding="utf-8") as f:
                f.write(gc)
        return new_version

    def _bump_godot_version(self, app: App) -> Optional[str]:
        export_cfg = os.path.join(app.project_path, "export_presets.cfg")
        if not os.path.isfile(export_cfg):
            return None
        with open(export_cfg, "r", encoding="utf-8") as f:
            content = f.read()
        code_match = re.search(r'version/code=(\d+)', content)
        name_match = re.search(r'version/name="(\d+\.\d+\.\d+)"', content)
        if not code_match:
            return None
        code = int(code_match.group(1)) + 1
        content = re.sub(r'version/code=\d+', f'version/code={code}', content)
        if name_match:
            parts = name_match.group(1).split(".")
            parts[-1] = str(int(parts[-1]) + 1)
            new_name = ".".join(parts)
            content = re.sub(r'version/name="[^"]*"', f'version/name="{new_name}"', content)
        else:
            new_name = f"1.0.{code}"
        with open(export_cfg, "w", encoding="utf-8") as f:
            f.write(content)
        self._sync_godot_project_version(app.project_path, new_name)
        return f"{new_name}+{code}"

    def _sync_godot_project_version(self, project_path: str, version_name: str) -> None:
        """Mirror the export preset's version/name into project.godot.

        In-game UI (settings screens, report payloads) reads
        ProjectSettings "application/config/version" — if only the export
        preset is bumped, the game displays a stale version forever.
        """
        project_file = os.path.join(project_path, "project.godot")
        if not os.path.isfile(project_file):
            return
        with open(project_file, "r", encoding="utf-8") as f:
            content = f.read()
        if re.search(r'^config/version=".*"$', content, re.MULTILINE):
            content = re.sub(
                r'^config/version=".*"$',
                f'config/version="{version_name}"',
                content, count=1, flags=re.MULTILINE,
            )
        elif re.search(r"^\[application\]$", content, re.MULTILINE):
            content = re.sub(
                r"^\[application\]$",
                f'[application]\n\nconfig/version="{version_name}"',
                content, count=1, flags=re.MULTILINE,
            )
        else:
            return
        with open(project_file, "w", encoding="utf-8") as f:
            f.write(content)

    def _bump_unity_version(self, app: App) -> Optional[str]:
        """Bump bundleVersion + AndroidBundleVersionCode in ProjectSettings.asset.

        Unity's YAML keeps the two apart: bundleVersion is the display semver
        ("1.0.23") and AndroidBundleVersionCode is the integer Play orders
        uploads by. Both must move or the next upload is rejected.
        """
        settings_path = os.path.join(app.project_path, "ProjectSettings", "ProjectSettings.asset")
        if not os.path.isfile(settings_path):
            return None
        with open(settings_path, "r", encoding="utf-8") as f:
            content = f.read()

        name_match = re.search(r"^(\s*)bundleVersion:\s*(\S+)\s*$", content, re.MULTILINE)
        code_match = re.search(r"^(\s*)AndroidBundleVersionCode:\s*(\d+)\s*$", content, re.MULTILINE)
        if not name_match or not code_match:
            return None

        # bundleVersion is free-form text in Unity; only bump it when it is a
        # semver we can reason about, otherwise leave the name and move the code.
        new_name = name_match.group(2)
        parts = new_name.split(".")
        if all(p.isdigit() for p in parts) and parts:
            while len(parts) < 3:
                parts.append("0")
            parts[-1] = str(int(parts[-1]) + 1)
            new_name = ".".join(parts)
            content = re.sub(
                r"^(\s*)bundleVersion:\s*\S+\s*$",
                lambda m: f"{m.group(1)}bundleVersion: {new_name}",
                content, count=1, flags=re.MULTILINE,
            )

        new_code = int(code_match.group(2)) + 1
        content = re.sub(
            r"^(\s*)AndroidBundleVersionCode:\s*\d+\s*$",
            lambda m: f"{m.group(1)}AndroidBundleVersionCode: {new_code}",
            content, count=1, flags=re.MULTILINE,
        )

        with open(settings_path, "w", encoding="utf-8", newline="") as f:
            f.write(content)
        return f"{new_name}+{new_code}"

    def _prepare_godot_android(self, app: App):
        """Sync Android build template with the Godot binary to prevent version mismatch."""
        godot = self.settings.get("godot_path", "") or "godot"
        try:
            result = subprocess.run(
                [godot, "--version"],
                capture_output=True, text=True, timeout=15,
            )
            # e.g. "4.6.1.stable.official.14d19694e" -> "4.6.1.stable"
            full_ver = result.stdout.strip()
            parts = full_ver.split(".")
            # Take up to "stable" or "stable.mono" (before "official")
            ver_parts = []
            for p in parts:
                if p == "official":
                    break
                ver_parts.append(p)
            build_version = ".".join(ver_parts)  # e.g. "4.6.1.stable" or "4.6.1.stable.mono"
        except Exception:
            build_version = None

        if build_version:
            version_changed = False
            for bv_path in [
                os.path.join(app.project_path, "android", ".build_version"),
                os.path.join(app.project_path, "android", "build", ".build_version"),
            ]:
                if os.path.isdir(os.path.dirname(bv_path)):
                    try:
                        existing = ""
                        if os.path.isfile(bv_path):
                            with open(bv_path, "r", encoding="utf-8") as f:
                                existing = f.read().strip()
                        if existing != build_version:
                            version_changed = True
                            with open(bv_path, "w", encoding="utf-8") as f:
                                f.write(build_version)
                    except Exception:
                        pass

            # Only clean gradle cache when there was a version mismatch
            if version_changed:
                gradle_build = os.path.join(app.project_path, "android", "build", "build")
                if os.path.isdir(gradle_build):
                    import shutil
                    try:
                        shutil.rmtree(gradle_build)
                    except Exception:
                        pass

    def _kill_stale_godot_processes(self, app: App):
        """Kill any leftover Godot processes for this app before starting a new build."""
        import psutil
        project_path = app.project_path.replace("\\", "/")
        for proc in psutil.process_iter(["pid", "name", "cmdline"]):
            try:
                name = proc.info.get("name", "") or ""
                if "godot" not in name.lower():
                    continue
                cmdline = " ".join(proc.info.get("cmdline") or [])
                # Kill if it references this app's build output
                if app.slug in cmdline or project_path in cmdline.replace("\\", "/"):
                    print(f"[DeployEngine] Killing stale Godot process pid={proc.pid}: {cmdline}")
                    children = proc.children(recursive=True)
                    for child in reversed(children):
                        try:
                            child.kill()
                        except (psutil.NoSuchProcess, psutil.AccessDenied):
                            pass
                    proc.kill()
            except (psutil.NoSuchProcess, psutil.AccessDenied):
                pass

    def _run_build_ios(self, app: App, version: Optional[str] = None) -> int:
        """Build iOS IPA using AppleManager and return build_id."""
        build_id = self.db.create_build(
            app_id=app.id,
            build_type="ios",
            version=version or app.current_version,
            status="running",
            started_at=datetime.now().isoformat(),
            started_by_user_id=self._started_by.get(app.id),
        )
        self._set_app_status(app.id, "building")
        start = time.time()

        def _on_log(line: str):
            self._update_status(app.id, message=line[:120])

        try:
            if app.app_type == "godot":
                # 2026-11-23: Godot iOS = export Xcode project, archive, App Store export.
                godot = self.settings.get("godot_path", "") or "godot"
                success, ipa_path, log_output = self.apple.build_godot_ipa(
                    app.project_path, app.package_name, app.name, godot, log_callback=_on_log
                )
            else:
                flutter_root = self._resolve_flutter_root(app.project_path)
                success, ipa_path, log_output = self.apple.build_ipa(
                    flutter_root, app.package_name, app.name, log_callback=_on_log
                )
        except Exception as e:  # a crash here must still close the build record
            success, ipa_path, log_output = False, "", f"iOS build error: {e}\n{traceback.format_exc()}"
        duration = int(time.time() - start)
        self.db.update_build(
            build_id,
            status="success" if success else "failed",
            output_path=ipa_path if success else "",
            log_output=log_output,
            duration_seconds=duration,
            completed_at=datetime.now().isoformat(),
        )
        return build_id

    def _run_build(self, app: App, build_target: str, version: Optional[str] = None) -> int:
        """Build the specified target and return build_id."""
        cmd = self._get_build_cmd(app, build_target)
        output_path = self._get_build_output(app, build_target)

        # Godot and Unity both export into build/ and both spawn Gradle, so they
        # share the log-file build path below; only the pre-build prep differs.
        is_godot = app.app_type == "godot"
        is_unity = app.app_type == "unity"
        uses_log_file = is_godot or is_unity
        if uses_log_file:
            build_dir = os.path.join(app.project_path, "build")
            os.makedirs(build_dir, exist_ok=True)
        if is_godot:
            # Kill any stale Godot processes for this app
            self._kill_stale_godot_processes(app)
            # Sync Android template version with Godot binary to prevent mismatch
            if build_target in ("aab", "apk"):
                self._prepare_godot_android(app)

        build_id = self.db.create_build(
            app_id=app.id,
            build_type=build_target,
            version=version or app.current_version,
            status="running",
            started_at=datetime.now().isoformat(),
            started_by_user_id=self._started_by.get(app.id),
        )

        self._set_app_status(app.id, "building")
        start = time.time()
        output_lines = []
        hung = False
        export_error = None
        process = None
        flutter_cwd = app.project_path
        stop_watchdog = lambda: None  # noqa: E731

        acquired_engine_lock = False
        # Godot and Unity builds serialize via lock to avoid gradle daemon conflicts
        if uses_log_file:
            self._update_status(app.id, message=f"Waiting for build slot...")
            if not self._engine_build_lock.acquire(timeout=300):
                logger.warning("Engine build lock stuck for 5 min, creating new lock for app %s", app.id)
                self._engine_build_lock = threading.Lock()
                self._engine_build_lock.acquire()
            acquired_engine_lock = True

        try:
            if uses_log_file:
                self._update_status(app.id, message=f"Building...")

            if uses_log_file:
                # GODOT / UNITY BUILDS: Write to log file instead of pipe.
                # Both spawn Gradle, which inherits pipe handles — the pipe
                # never gets EOF because the Gradle daemon holds it open.
                # This caused builds to hang forever despite the AAB being ready.
                # Hard guard: refuse to build if the project marker is missing.
                marker = "export_presets.cfg" if is_godot else os.path.join(
                    "ProjectSettings", "ProjectVersion.txt")
                if not os.path.isfile(os.path.join(app.project_path, marker)):
                    raise RuntimeError(
                        f"Refusing to build: {marker} not found in {app.project_path}. "
                        f"Fix the project_path for app id={app.id} ({app.name})."
                    )
                if is_unity:
                    # Unity refuses to open a project the editor already holds;
                    # without this the log is 500 lines of licence/lock noise.
                    lock = unity_project.editor_lock_holder(app.project_path)
                    if lock:
                        raise RuntimeError(
                            f"Refusing to build: the Unity editor has {app.name} open "
                            f"({lock}). Close the editor and retry."
                        )
                log_file_path = os.path.join(app.project_path, "build", "build_log.txt")
                with open(log_file_path, "w", encoding="utf-8") as log_f:
                    process = subprocess.Popen(
                        cmd,
                        stdout=log_f,
                        stderr=subprocess.STDOUT,
                        cwd=app.project_path,
                    )
                self._active_processes[app.id] = process

                # Monitor: poll for build output file + process exit
                # The build is done when the output file appears and stabilizes.
                # Unity gets a longer ceiling — an IL2CPP Android build compiles
                # the whole scripting runtime and routinely runs past 15 min.
                max_build_time = UNITY_MAX_BUILD_SECONDS if is_unity else GODOT_MAX_BUILD_SECONDS
                output_stable_time = None

                while time.time() - start < max_build_time:
                    if self._shutting_down or self._is_cancelled(app.id):
                        self._kill_build_tree(process)
                        break

                    # Check if process exited on its own
                    if process.poll() is not None:
                        break

                    # Godot leaves the editor running after a failed export, so
                    # without this the loop waits out the whole ceiling and the
                    # build is reported as "[HUNG]" instead of the real reason —
                    # a config error costs 15 minutes and tells you nothing.
                    if not is_unity:
                        export_error = self._godot_export_error(log_file_path)
                        if export_error:
                            self._update_status(app.id, phase="export_failed",
                                                message=export_error[:200])
                            self._kill_build_tree(process)
                            break

                    # Check if build output file exists and has stabilized
                    if os.path.isfile(output_path):
                        try:
                            size = os.path.getsize(output_path)
                            mtime = os.path.getmtime(output_path)
                        except OSError:
                            size, mtime = 0, 0

                        if size > 0 and mtime > start:
                            if output_stable_time is None:
                                output_stable_time = time.time()
                            elif time.time() - output_stable_time > 15:
                                # AAB file hasn't changed for 15s — build is done
                                self._update_status(app.id, message="Build output ready, cleaning up...")
                                self._kill_build_tree(process)
                                break
                        else:
                            output_stable_time = None
                    else:
                        output_stable_time = None

                    time.sleep(5)
                else:
                    # Max time exceeded
                    hung = True
                    self._update_status(
                        app.id, phase="hang_detected",
                        message=f"Build timed out after {max_build_time // 60} min — killing..."
                    )
                    self._kill_build_tree(process)

                # Read the log file for build output
                try:
                    with open(log_file_path, "r", encoding="utf-8", errors="replace") as f:
                        raw = f.read()
                    output_lines = [re.sub(r"\x1b\[[0-9;]*m", "", l) for l in raw.splitlines()]
                except Exception:
                    pass

                process.wait(timeout=15)

            else:
                # FLUTTER BUILDS: Use pipes (Flutter doesn't have the daemon problem)
                # Resolve the actual Flutter root (pubspec.yaml may be in a subdirectory)
                flutter_cwd = self._resolve_flutter_root(app.project_path) if app.app_type == "flutter" else app.project_path
                # Hard guard: refuse to build if the cwd is missing the project marker.
                # Without this, a stale/wrong project_path silently produces builds in
                # the wrong place (e.g. <drive>\Hot Idle\build instead of <projects_root>\Hot Idle\build).
                marker = {
                    "flutter": "pubspec.yaml",
                    "phaser": "package.json",
                }.get(app.app_type)
                if marker and not os.path.isfile(os.path.join(flutter_cwd, marker)):
                    raise RuntimeError(
                        f"Refusing to build: {marker} not found in {flutter_cwd}. "
                        f"Fix the project_path for app id={app.id} ({app.name})."
                    )
                process = subprocess.Popen(
                    cmd,
                    stdout=subprocess.PIPE,
                    stderr=subprocess.STDOUT,
                    text=True,
                    encoding="utf-8",
                    errors="replace",
                    cwd=flutter_cwd,
                )
                self._active_processes[app.id] = process
                watch = {"last": time.time(), "hung": False, "done": False}

                def _watchdog():
                    while not watch["done"]:
                        now = time.time()
                        silent = now - watch["last"] > FLUTTER_SILENT_SECONDS
                        if silent or now - start > FLUTTER_MAX_BUILD_SECONDS:
                            watch["hung"] = True
                            why = (f"no output for {FLUTTER_SILENT_SECONDS // 60} min" if silent
                                   else f"over {FLUTTER_MAX_BUILD_SECONDS // 60} min")
                            logger.warning("build %s hung (%s): killing", app.name, why)
                            self._update_status(app.id, phase="hang_detected",
                                                message=f"Build hung ({why}) — killing...")
                            self._kill_build_tree(process)
                            return
                        time.sleep(10)

                threading.Thread(target=_watchdog, daemon=True, name=f"build-watchdog-{app.id}").start()
                stop_watchdog = lambda: watch.update(done=True)  # noqa: E731

                for line in process.stdout:
                    watch["last"] = time.time()
                    if self._shutting_down or self._is_cancelled(app.id):
                        process.terminate()
                        try:
                            process.wait(timeout=5)
                        except subprocess.TimeoutExpired:
                            process.kill()
                        break
                    clean = re.sub(r"\x1b\[[0-9;]*m", "", line.rstrip())
                    output_lines.append(clean)

                try:
                    process.wait(timeout=600)
                except subprocess.TimeoutExpired:
                    hung = True
                    self._kill_build_tree(process)
                watch["done"] = True
                if watch["hung"]:
                    hung = True

            duration = int(time.time() - start)
            # Godot/Unity: success = output file exists. The exit code is
            # meaningless here because we kill the process ourselves once the
            # artifact stops growing.
            if uses_log_file:
                build_file_exists = os.path.isfile(output_path) and os.path.getsize(output_path) > 0
                file_fresh = False
                if build_file_exists:
                    try:
                        file_fresh = os.path.getmtime(output_path) > start
                    except OSError:
                        pass
                success = build_file_exists and file_fresh and not self._shutting_down and not self._is_cancelled(app.id) and not hung
            else:
                success = process.returncode == 0 and not self._shutting_down and not self._is_cancelled(app.id) and not hung
            if success and app.app_type == "flutter" and build_target in ("apk", "aab"):
                try:
                    from core.build_engine import archive_symbols       # #332
                    note = archive_symbols(app.project_path, app.slug or "app")
                    if note:
                        output_lines.append(note)
                        self._update_status(app.id, message=note)
                except Exception as e:  # symbols are a bonus - never fail the build
                    logger.warning("symbol archive failed for %s: %s", app.name, e)

            self.db.update_build(
                build_id,
                status="success" if success else "failed",
                output_path=output_path if success else "",
                log_output="\n".join(output_lines[-200:])
                + (f"\n[EXPORT FAILED] {export_error}" if not is_unity and export_error else "")
                + ("\n[HUNG] Build killed after timeout" if hung else "")
                + ("" if success or hung else f"\n{self._why_build_ended(app.id, process)}"),
                duration_seconds=duration,
                completed_at=datetime.now().isoformat(),
            )
        except Exception as e:
            # Kill the build process if it's still running to prevent zombies
            try:
                if process and process.poll() is None:
                    self._kill_build_tree(process)
            except Exception:
                pass
            tb = traceback.format_exc()
            self.db.update_build(
                build_id,
                status="failed",
                log_output=f"Error: {e}\nCmd: {cmd}\nCwd: {flutter_cwd if not uses_log_file else app.project_path}\nTraceback:\n{tb}\n" + "\n".join(output_lines[-100:]),
                duration_seconds=int(time.time() - start),
                completed_at=datetime.now().isoformat(),
            )
        finally:
            # Also after an error: a watchdog left running would later kill
            # whatever process has this pid by then.
            stop_watchdog()
            self._active_processes.pop(app.id, None)
            if acquired_engine_lock:
                try:
                    self._engine_build_lock.release()
                except RuntimeError:
                    pass

        return build_id

    @staticmethod
    def _godot_export_error(log_path: str) -> str | None:
        """Godot log'unda export'in dustugunu bildiren satiri arar.

        Godot basarisiz bir export'tan sonra editoru kapatmiyor; bu isaretler
        gorulduyse beklemeye devam etmenin anlami yok. Bulunursa insan
        okuyabilir tek satirlik sebep doner, yoksa None.
        """
        try:
            with open(log_path, "r", encoding="utf-8", errors="replace") as f:
                text = f.read()
        except OSError:
            return None
        lines = text.splitlines()
        for i, line in enumerate(lines):
            if "Cannot export project with preset" not in line and                not ("Project export for preset" in line and "failed" in line):
                continue
            # sebep genelde bir sonraki satirda (ornegin eksik derleme sablonu)
            detail = ""
            for nxt in lines[i + 1:i + 4]:
                nxt = nxt.strip()
                if nxt and not nxt.startswith("at:"):
                    detail = nxt
                    break
            return (line.strip() + (" - " + detail if detail else ""))[:400]
        return None

    def _kill_build_tree(self, process: subprocess.Popen):
        """Kill a build process and all its children (Gradle daemons etc)."""
        import psutil
        try:
            parent = psutil.Process(process.pid)
            children = parent.children(recursive=True)
            for child in reversed(children):
                try:
                    child.kill()
                except (psutil.NoSuchProcess, psutil.AccessDenied):
                    pass
            try:
                parent.kill()
            except (psutil.NoSuchProcess, psutil.AccessDenied):
                pass
            psutil.wait_procs(children + [parent], timeout=10)
        except Exception:
            try:
                process.kill()
            except Exception:
                pass

    def _get_build_cmd(self, app: App, build_target: str) -> list:
        """Return command for the specified build target."""
        targets = BUILD_TARGETS.get(app.app_type, {})
        target_info = targets.get(build_target, {})

        if app.app_type == "flutter":
            cmd_args = target_info.get("cmd_args", ["build", "appbundle", "--release"])
            flutter = self.settings.get("flutter_path", "") or "flutter"
            # On Windows, resolve to .exe or .bat if the path has no extension
            if os.name == "nt" and not flutter.endswith((".exe", ".bat", ".cmd")):
                for ext in (".exe", ".bat", ".cmd"):
                    candidate = flutter + ext
                    if os.path.isfile(candidate):
                        flutter = candidate
                        break
                else:
                    # Bare command name (e.g. "flutter") — resolve via PATH
                    import shutil
                    resolved = shutil.which(flutter)
                    if resolved:
                        flutter = resolved
            # .bat/.cmd files can't be executed directly via CreateProcess on Windows;
            # they must go through cmd.exe (WinError 193 otherwise)
            if os.name == "nt" and flutter.endswith((".bat", ".cmd")):
                return ["cmd", "/c", flutter] + cmd_args
            return [flutter] + cmd_args
        elif app.app_type == "godot":
            godot = self.settings.get("godot_path", "") or "godot"
            preset = target_info.get("preset", "Android")
            output = target_info.get("output", f"build/{app.slug}.aab").format(slug=app.slug)
            return [godot, "--headless", "--export-release", preset, output]
        elif app.app_type == "unity":
            unity = self.settings.get("unity_path", "") or "Unity"
            method = unity_project.resolve_build_method(app.project_path, build_target)
            # `-logFile -` streams the editor log to stdout, which _run_build
            # redirects into build/build_log.txt — without it Unity writes to its
            # own per-user log and the failure reason never reaches the UI.
            return [
                unity,
                "-batchmode", "-quit", "-nographics",
                "-projectPath", app.project_path,
                "-executeMethod", method,
                "-logFile", "-",
            ]
        elif app.app_type == "phaser":
            # Phaser runs a shell pipeline: npm install → vite build → cap sync → gradle
            pp = shlex.quote(app.project_path)
            gradle_task = target_info.get("gradle_task")
            if gradle_task is None:
                # Web-only target — just build the dist/ folder
                shell_cmd = (
                    f'cd {pp} && '
                    f'npm install && '
                    f'npm run build'
                )
                bash_exe = self.settings.get("bash_path", "") or "bash"
                return [bash_exe, "-l", "-c", shell_cmd]
            else:
                # Android target — web build + cap sync + gradle
                # On Windows, Gradle 8.7's native-platform crashes with "could not
                # get console handle (errno 6)" when spawned from subprocess because
                # NativeServices checks the console BEFORE reading gradle.properties.
                # Fix: set GRADLE_OPTS so the gradlew script passes the flag to the
                # JVM at startup, before any Gradle code runs.
                shell_cmd = (
                    f'export TERM=dumb && '
                    f'export GRADLE_OPTS="-Dorg.gradle.native=false" && '
                    f'cd {pp} && '
                    f'npm install && '
                    f'npm run build && '
                    f'{{ [ -d "android" ] || npx cap add android; }} && '
                    f'npx cap sync android && '
                    f'cd android && '
                    f'./gradlew {gradle_task} --console=plain --no-daemon'
                )
            bash_exe = self.settings.get("bash_path", "") or "bash"
            return [bash_exe, "-l", "-c", shell_cmd]

        return ["echo", "Unsupported app type"]

    def _get_build_output(self, app: App, build_target: str) -> str:
        """Return expected output path for the build target."""
        targets = BUILD_TARGETS.get(app.app_type, {})
        target_info = targets.get(build_target, {})
        relative = target_info.get("output", "")

        if app.app_type in ("godot", "unity"):
            relative = relative.format(slug=app.slug)

        # Flutter build output is relative to the Flutter project root
        base = self._resolve_flutter_root(app.project_path) if app.app_type == "flutter" else app.project_path
        return os.path.normpath(
            os.path.join(base, relative)
        ).replace("\\", "/")

    def _wait_for_build(self, build_id: int, timeout: int = 600):
        """Poll DB until build is done."""
        start = time.time()
        while time.time() - start < timeout:
            build = self.db.get_build(build_id)
            if build and build.status in ("success", "failed"):
                return build
            time.sleep(3)
        return self.db.get_build(build_id)

    def _archive_built_overflow(self, app: App, keep: int = 200):
        """After a successful build, archive 'built' tasks beyond the last `keep`.
        Active tasks (idea/pending/in_progress/failed/etc.) are never touched —
        only the done pile is capped. No-op when nothing to archive.

        Called from the deploy flow right after _mark_tasks_built. Without this,
        autonomous Claude sessions writing tasklist.json directly bypass the
        per-task POST archiver and the file grows unbounded (Pixel Adventurer
        was sitting at 500 tasks / 542 KB before this hook landed)."""
        try:
            tl_path = os.path.join(app.project_path, "tasklist.json")
            if not os.path.isfile(tl_path):
                return
            # Lazy import avoids a circular import (server.py imports this module).
            from api.server import _mutate_tasklist

            archived_count = {"n": 0, "active": 0}

            def _mutate(tasks):
                done_statuses = ("completed", "built", "divided", "archived")
                active = [t for t in tasks if isinstance(t, dict) and t.get("status") not in done_statuses]
                done = [t for t in tasks if isinstance(t, dict) and t.get("status") in done_statuses]
                done.sort(key=lambda t: t.get("id", 0))
                if len(done) <= keep:
                    return tasks, False  # nothing to archive — leave untouched

                overflow = done[:-keep]
                keep_done = done[-keep:]

                archive_dir = os.path.join(app.project_path, "task_archives")
                os.makedirs(archive_dir, exist_ok=True)
                archive_file = os.path.join(
                    archive_dir,
                    f"archived_{datetime.now().strftime('%Y%m%d_%H%M%S_%f')}.json",
                )
                with open(archive_file, "w", encoding="utf-8") as af:
                    json.dump(
                        {"archived_tasks": overflow, "archived_at": datetime.now().isoformat()},
                        af, indent=2, ensure_ascii=False,
                    )

                new_tasks = active + keep_done
                new_tasks.sort(key=lambda t: t.get("id", 0))
                archived_count["n"] = len(overflow)
                archived_count["active"] = len(active)
                return new_tasks, True

            # The helper handles the per-path lock, atomic temp+replace write,
            # .bak backup, and touch_app/broadcast — no manual file write here.
            if _mutate_tasklist(app, _mutate):
                logger.info(
                    "[DeployEngine] Archived %d built tasks for %s (kept last %d active=%d)",
                    archived_count["n"], app.name, keep, archived_count["active"],
                )
        except Exception as e:
            logger.warning("[DeployEngine] Archive overflow failed for %s: %s", app.name, e)

    def _mark_tasks_built(self, app: App, version: str):
        """After successful build, mark all 'completed' tasks as 'built' with the build version.

        Routes the write through the api.server tasklist helpers so it shares
        their per-path lock, temp-file+os.replace atomic write, and .bak backup
        instead of doing a bare read-modify-truncating-write that races external
        writers and can corrupt the file."""
        try:
            tl_path = os.path.join(app.project_path, "tasklist.json")
            if not os.path.isfile(tl_path):
                return
            # Lazy import avoids a circular import (server.py imports this module).
            from api.server import _mutate_tasklist

            def _mutate(tasks):
                changed = False
                for t in tasks:
                    if isinstance(t, dict) and t.get("status") in ("completed", "divided"):
                        t["status"] = "built"
                        t["built_version"] = version
                        changed = True
                return tasks, changed

            _mutate_tasklist(app, _mutate)
        except Exception as e:
            print(f"[DeployEngine] Failed to mark tasks as built for {app.name}: {e}")

    def _why_build_ended(self, app_id: int, process) -> str:
        """Last line of a failed build's log. A build stopped from outside leaves
        a log that just ends, with nothing in it that looks like an error."""
        if self._is_cancelled(app_id):
            return "[CANCELLED] Build stopped on request"
        if self._shutting_down:
            return "[STOPPED] The AGB server was shutting down"
        code = process.returncode if process else None
        if isinstance(code, int) and code < 0:
            return f"[KILLED] The build process was ended from outside (signal {-code})"
        return f"[EXIT] The build ended with code {code} and no usable output file"

    def _auto_fix_hung_build(self, app: App) -> bool:
        """Spawn Claude to diagnose and fix a hung build (especially Godot)."""
        if self._is_cancelled(app.id):
            return False

        claude_path = self.settings.get("claude_path", "") or "claude"
        project_path_unix = to_unix_path(app.project_path)
        mcp_config_path = os.path.join(app.project_path, "mcp_config.json")
        mcp_flag = f"--mcp-config '{project_path_unix}/mcp_config.json'" if os.path.isfile(mcp_config_path) else ""

        engine_checks = {
            "godot": (
                "7. Verify no script uses := in lambdas (Godot 4.6.1 parser bug that can cause silent hangs).\n"
                "8. If you can't find any script errors, check for export preset issues in export_presets.cfg."
            ),
            "unity": (
                "7. Check Assets/Editor/BuildPlayer.cs — a compile error anywhere in an Editor script means\n"
                "   -executeMethod never resolves and Unity sits idle until it is killed.\n"
                "8. Check for editor scripts that block on a dialog (EditorUtility.DisplayDialog) or wait on\n"
                "   input — batchmode has no UI, so these hang forever.\n"
                "9. Check that every scene listed in EditorBuildSettings.asset still exists on disk."
            ),
        }.get(app.app_type, "7. If you can't find any script errors, check the build/packaging configuration.")

        prompt = agent_docs.read_first(app.project_path) + f"""The {app.app_type} build for {app.name} HUNG during export — the build process started but produced no output and had to be killed.

Project path: {app.project_path}
App type: {app.app_type}

This is a {app.app_type} project. The headless export hung silently.

DIAGNOSE AND FIX (Engine Specialist + DevOps Knowledge):
1. Check ALL script files (.gd for Godot, .cs for Unity, .dart for Flutter) for syntax errors, undefined references, missing imports, or circular dependencies.
2. Check scene files (.tscn for Godot, .unity for Unity) for broken references to scripts or resources that don't exist.
3. Check engine startup config (project.godot autoloads for Godot, RuntimeInitializeOnLoad / [InitializeOnLoad] for Unity) for missing scripts.
4. Check for any preload/load/Resources.Load paths that reference non-existent files.
5. Look for infinite loops in engine entry points (_ready()/_init() in Godot, Awake()/Start()/static constructors in Unity) that would hang the export.
6. Check for blocking I/O operations without timeouts (HTTP requests, file reads on missing paths).
{engine_checks}

Then: if you find errors, FIX THEM. Only fix build-breaking issues, do NOT change game logic.
Do NOT attempt to run the build yourself — just fix the code."""

        try:
            bash_exe = self.settings.get("bash_path", "") or "bash"
            claude_bin_unix = to_unix_path(claude_path)
            pp_q = shlex.quote(project_path_unix)
            cb_q = shlex.quote(claude_bin_unix)
            cmd = f'cd {pp_q} && {cb_q} -p --dangerously-skip-permissions --verbose {mcp_flag}'
            process = subprocess.Popen(
                [bash_exe, "-l", "-c", cmd],
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                encoding="utf-8",
                errors="replace",
                cwd=app.project_path,
            )
            stdout, _ = process.communicate(input=prompt, timeout=300)
            exit_code = process.returncode

            if exit_code == 0:
                try:
                    git_result = subprocess.run(
                        [bash_exe, "-c", f'cd {pp_q} && git status --porcelain 2>/dev/null'],
                        capture_output=True, text=True, encoding="utf-8",
                        errors="replace", timeout=10, cwd=app.project_path,
                    )
                    if git_result.returncode == 0 and git_result.stdout.strip():
                        has_changes = True
                    elif git_result.returncode != 0:
                        has_changes = True
                    else:
                        has_changes = False
                except Exception:
                    has_changes = True

                if has_changes:
                    self._update_status(app.id, message="Hang diagnosis found and fixed script errors, retrying build...")
                    return True
                else:
                    self._update_status(app.id, message="Hang diagnosis found no script errors — may be transient")
                    return False
            else:
                self._update_status(app.id, message=f"Hang diagnosis failed (exit {exit_code})")
                return False
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()
            self._update_status(app.id, message="Hang diagnosis timed out (5min)")
            return False
        except Exception as e:
            self._update_status(app.id, message=f"Hang diagnosis error: {e}")
            return False

    def _auto_fix_build(self, app: App, build) -> bool:
        """Run Claude to fix build errors. Returns True if fix was applied."""
        if self._is_cancelled(app.id):
            return False
        if not build or not build.log_output:
            return False

        error_log = "\n".join(build.log_output.split("\n")[-100:])

        claude_path = self.settings.get("claude_path", "") or "claude"
        project_path_unix = to_unix_path(app.project_path)
        mcp_config_path = os.path.join(app.project_path, "mcp_config.json")
        mcp_flag = f"--mcp-config '{project_path_unix}/mcp_config.json'" if os.path.isfile(mcp_config_path) else ""

        prompt = agent_docs.read_first(app.project_path) + f"""The build for {app.name} ({app.app_type}) failed. Fix the build errors.

Project path: {app.project_path}

Build error log (last 100 lines):
```
{error_log}
```

INSTRUCTIONS (Lead Programmer + Engine Specialist Knowledge):
1. Read the error log carefully and identify the root cause — understand WHY it failed.
2. Navigate to the failing file(s) and fix the code.
3. Only fix build-related errors. Do NOT change game/app logic.
4. Common build-breakers to check:
   - Missing imports or undefined references
   - Type mismatches (especially after refactoring)
   - Circular dependencies between scripts/modules
   - Invalid resource paths (preload/load of non-existent files)
   - Scene files referencing deleted/renamed scripts
   - Godot: := in lambdas (parser bug), missing typed variable declarations
   - Flutter: null safety violations, missing required parameters
5. After fixing, verify the fix makes sense (e.g. correct imports, matching types).
6. Check if the fix could break other files that depend on the changed code.
7. Do NOT attempt to run the build yourself — just fix the code."""

        try:
            bash_exe = self.settings.get("bash_path", "") or "bash"
            claude_bin_unix = to_unix_path(claude_path)
            pp_q = shlex.quote(project_path_unix)
            cb_q = shlex.quote(claude_bin_unix)
            cmd = f'cd {pp_q} && {cb_q} -p --dangerously-skip-permissions --verbose {mcp_flag}'
            process = subprocess.Popen(
                [bash_exe, "-l", "-c", cmd],
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                encoding="utf-8",
                errors="replace",
                cwd=app.project_path,
            )
            stdout, _ = process.communicate(input=prompt, timeout=300)
            exit_code = process.returncode

            if exit_code == 0:
                # Check if Claude actually modified any files
                try:
                    git_result = subprocess.run(
                        [bash_exe, "-c", f'cd {pp_q} && git status --porcelain 2>/dev/null'],
                        capture_output=True, text=True, encoding="utf-8",
                        errors="replace", timeout=10, cwd=app.project_path,
                    )
                    if git_result.returncode == 0 and git_result.stdout.strip():
                        has_changes = True
                    elif git_result.returncode != 0:
                        # Not a git repo — assume changes were made
                        has_changes = True
                    else:
                        has_changes = False
                except Exception:
                    has_changes = True  # Assume changes if we can't check

                if has_changes:
                    self._update_status(app.id, message="Auto-fix applied changes, retrying build...")
                    return True
                else:
                    self._update_status(app.id, message="Auto-fix ran but made no changes")
                    return False
            else:
                self._update_status(app.id, message=f"Auto-fix failed (exit {exit_code})")
                return False
        except subprocess.TimeoutExpired:
            process.kill()
            process.wait()
            self._update_status(app.id, message="Auto-fix timed out (5min)")
            return False
        except Exception as e:
            self._update_status(app.id, message=f"Auto-fix error: {e}")
            return False

    def _upload_to_play(self, app: App, aab_path: str, track: str) -> dict:
        """Check, then upload an AAB to Google Play.

        A broken connection or a Play outage is tried again here, twice, with a
        fresh client and a new edit: the release gate does not run again. A
        commit that got no answer is looked up on the track first."""
        refused = platform_block("android")
        if refused:
            return {"ok": False, "error": refused, "final": True}
        if track == "production":
            # Release gate (owner 2026-12-18): the exact bundle and the app's own
            # release_gate.sh must pass before anything reaches production.
            from core import release_gate
            gate = release_gate.check(app, aab_path, self.settings)
            logger.info("release gate for %s: %s", getattr(app, "name", "?"), gate.summary())
            if not gate.ok:
                return {"ok": False, "error": gate.summary(), "final": True}
        unanswered = {}  # result of a commit that Play never answered, kept across tries
        for wait in (*play_retry.RETRY_WAITS, None):
            res = self._upload_once(app, aab_path, track, unanswered)
            if res.get("ok") or res.get("final") or not res.get("transient"):
                return res
            if wait is None:
                # Tried enough; a caller's own retry would only start over.
                return {**res, "final": True}
            logger.warning("upload of %s to %s failed, trying again in %ss: %s",
                           getattr(app, "name", "?"), track, wait, res.get("error"))
            time.sleep(wait)
            if self._is_cancelled(app.id):
                return {**res, "final": True}

    def _upload_once(self, app: App, aab_path: str, track: str, unanswered: dict) -> dict:
        """One edit from open to commit, limited to 10 minutes."""
        result = {}
        upload_error = None

        def _do_upload():
            nonlocal result, upload_error
            make_client = None
            try:
                # Per-app Play account (apps.play_account -> settings
                # play_accounts); None keeps the default service_account_key.
                from core.users import play_service_account_path
                sa_key = play_service_account_path(self.settings, getattr(app, "play_account", None))
                if not sa_key:
                    raise ValueError("No service_account_key configured in settings.json")
                credentials = service_account.Credentials.from_service_account_file(
                    sa_key, scopes=SCOPES
                )
                # Play validates the whole bundle before answering the final
                # upload chunk; large (Godot) AABs take >60s, which blows the
                # google client's default 60s read timeout. Use a long
                # per-request timeout, and strip 308 from redirect codes like
                # googleapiclient.http.build_http does (resumable uploads
                # answer chunks with 308, which bare httplib2 treats as a
                # broken redirect).
                from core.play_http import PlayHttp
                import google_auth_httplib2

                def make_client():
                    authed_http = google_auth_httplib2.AuthorizedHttp(credentials, http=PlayHttp())
                    return google_build("androidpublisher", "v3", http=authed_http)

                service = make_client()

                package = app.package_name

                edit = service.edits().insert(packageName=package, body={}).execute()
                edit_id = edit["id"]

                media = MediaFileUpload(aab_path, mimetype="application/octet-stream",
                                        resumable=True, chunksize=10 * 1024 * 1024)
                upload_resp = service.edits().bundles().upload(
                    packageName=package, editId=edit_id, media_body=media
                ).execute()

                version_code = upload_resp["versionCode"]
                # Keep this exact bundle so a later promotion to production
                # can be checked by the release gate (core/release_gate.py).
                from core import release_gate
                release_gate.archive_bundle(app, aab_path, version_code, self.settings)

                # #344: internal surumu de DOGRUDAN yayina girsin. Eskiden internal
                # her zaman "draft" yaziliyordu ve Console'dan elle yayinlamak
                # gerekiyordu; o kural HIC YAYINLANMAMIS uygulamalar icin var (Play
                # API onlarda "completed" kabul etmez). Yayindaki bir uygulamada
                # internal test incelemesizdir ve dakikalar icinde canliya cikar.
                # Once "completed" denenir; API reddederse "draft"a dusulur.
                def _hedef_surum(durum: str) -> dict:
                    return {"versionCodes": [str(version_code)], "status": durum}

                def _track_yaz(durum: str) -> None:
                    service.edits().tracks().update(
                        packageName=package,
                        editId=edit_id,
                        track=track,
                        body={
                            "track": track,
                            "releases": [_hedef_surum(durum)],
                        },
                    ).execute()

                # A never-published ("draft") app accepts only DRAFT releases, on
                # every track. Play reports that either on tracks.update or only
                # at commit ("Only releases with status draft may be created on
                # draft app"), so both places fall back to a draft release. A
                # draft release is then sent for review from the Play Console.
                def _taslak_uygulama_hatasi(hata: Exception) -> bool:
                    return "status draft" in str(hata).lower() and "draft app" in str(hata).lower()

                # A transient Play outage (HTTP 429/5xx, a dropped connection, a
                # timeout) says nothing about the release: it must be retried as
                # it is, never turned into a draft. Only a real refusal may fall
                # back to a draft release.
                _gecici_hata = play_retry.is_transient

                def _yeni_baglanti() -> None:
                    """The edit lives on Play; only the dead connection is replaced."""
                    nonlocal service
                    service = make_client()
                    if seviye is not None:
                        seviye.edits = service.edits()

                def _gecici_tekrarla(adim, ad: str):
                    beklemeler = (5, 15, 30, 60)
                    for deneme, bekle in enumerate(beklemeler + (None,), start=1):
                        try:
                            return adim()
                        except Exception as hata:
                            if bekle is None or not _gecici_hata(hata):
                                raise
                            print("[deploy] %s %s: gecici hata, %ss sonra tekrar (%d/%d): %s"
                                  % (track, ad, bekle, deneme, len(beklemeler), str(hata)[:160]))
                            time.sleep(bekle)
                            _yeni_baglanti()

                seviye = None
                durum = "completed"
                try:
                    _gecici_tekrarla(lambda: _track_yaz("completed"), "tracks.update")
                except Exception as track_hata:
                    if _gecici_hata(track_hata):
                        raise
                    if track != "internal" and not _taslak_uygulama_hatasi(track_hata):
                        raise
                    print("[deploy] %s 'completed' reddedildi, draft'a dusuluyor: %s"
                          % (track, str(track_hata)[:200]))
                    durum = "draft"
                    _gecici_tekrarla(lambda: _track_yaz("draft"), "tracks.update(draft)")

                # Owner 2026-12-12: the lower tracks follow (core/play_levelling.py).
                # An alpha upload also puts internal on this build, a production
                # upload beta, alpha (+ custom closed tracks) and internal. Same
                # edit, before the commit; never a downgrade, never a higher track.
                if play_levelling.enabled():
                    seviye = play_levelling.Leveller(service.edits(), package, edit_id, track,
                                                     retry=_gecici_tekrarla)
                    seviye.read([version_code])

                def _seviyele() -> None:
                    """Lower tracks get the target's release. A draft-only app may
                    refuse "completed" here first: then the target and the lower
                    tracks are all written as drafts."""
                    nonlocal durum
                    if seviye is None or not seviye.plan:
                        return
                    try:
                        seviye.write(_hedef_surum(durum),
                                     fatal=lambda h: durum != "draft" and _taslak_uygulama_hatasi(h))
                    except Exception as hata:
                        print("[deploy] %s alt kanal 'completed' reddedildi, draft'a dusuluyor: %s"
                              % (track, str(hata)[:200]))
                        durum = "draft"
                        _gecici_tekrarla(lambda: _track_yaz("draft"), "tracks.update(draft)")
                        seviye.write(_hedef_surum("draft"))

                _seviyele()

                def _sonuc() -> dict:
                    return {"ok": True, "version_code": version_code, "release_status": durum,
                            "levelled": seviye.levelled_tracks() if seviye is not None else [],
                            "levelling": seviye.summary() if seviye is not None else ""}

                def _commit() -> None:
                    # Never repeated blindly: an unanswered commit is looked up
                    # on the track below, and if it is not there the next try
                    # uses a new edit (reading the track may close this one).
                    try:
                        service.edits().commit(packageName=package, editId=edit_id).execute()
                    except Exception as hata:
                        if _gecici_hata(hata):
                            unanswered.update(_sonuc())
                        raise

                try:
                    _commit()
                except Exception as commit_hata:
                    if durum != "draft" and _taslak_uygulama_hatasi(commit_hata):
                        print("[deploy] %s commit: taslak uygulama, surum draft olarak yaziliyor"
                              % track)
                        durum = "draft"
                        _gecici_tekrarla(lambda: _track_yaz("draft"), "tracks.update(draft)")
                        _seviyele()
                        _commit()
                    elif (seviye is not None and seviye.levelled
                          and not _gecici_hata(commit_hata)):
                        # Play refused the edit and lower tracks were part of it:
                        # put them back and ship the release on its own track.
                        print("[deploy] %s commit reddedildi, alt kanallar geri aliniyor: %s"
                              % (track, str(commit_hata)[:200]))
                        seviye.undo(commit_hata)
                        _commit()
                    else:
                        raise

                result = _sonuc()
                if result["levelling"]:
                    print("[deploy] %s: %s" % (track, result["levelling"]))

            except Exception as e:
                upload_error = {"error": str(e) or type(e).__name__,
                                "transient": play_retry.is_transient(e) or bool(unanswered)}
                if unanswered:
                    # A commit got no answer earlier, so this error (such as a
                    # used version code) may only mean that it went through.
                    time.sleep(play_retry.RETRY_WAITS[0])  # it may still be landing
                    try:
                        if play_retry.commit_went_through(make_client, app.package_name, track,
                                                          [unanswered["version_code"]]):
                            result, upload_error = dict(unanswered), None
                    except play_retry.CommitUnclear as unclear:
                        upload_error = {"error": str(unclear), "final": True}

        upload_thread = threading.Thread(target=_do_upload, daemon=True)
        upload_thread.start()
        upload_thread.join(timeout=600)  # 10 minute timeout for upload

        if upload_thread.is_alive():
            # The upload thread can't be stopped and may still finish; a second
            # try next to it would fight over the same version code.
            return {"error": "Upload is taking over 10 minutes and may still finish; "
                             "check the Play track before you retry", "final": True}
        return upload_error or result

    def _maybe_git_push(self, app: App, version: str, track: str):
        """If app has github_url configured, spawn a Claude agent (daemon thread)
        to audit .gitignore, commit safely, and push. Never blocks the deploy
        queue; failures are logged but do not affect the deploy status."""
        url = (getattr(app, "github_url", "") or "").strip()
        if not url:
            return
        threading.Thread(
            target=self._run_git_push_agent,
            args=(app, version, track),
            daemon=True,
            name=f"git-push-{app.id}",
        ).start()

    def _run_git_push_agent(self, app: App, version: str, track: str):
        """Run Claude to safely commit and push to app.github_url.

        The agent is instructed to verify .gitignore excludes secrets and large
        build artifacts before staging anything. Non-interactive git
        (GIT_TERMINAL_PROMPT=0) so missing credentials fail fast instead of
        hanging. Timeout is 10 minutes."""
        process = None
        try:
            claude_path = self.settings.get("claude_path", "") or "claude"
            bash_exe = self.settings.get("bash_path", "") or "bash"
            project_path_unix = to_unix_path(app.project_path)
            pp_q = shlex.quote(project_path_unix)
            cb_q = shlex.quote(to_unix_path(claude_path))
            mcp_config_path = os.path.join(app.project_path, "mcp_config.json")
            mcp_flag = f"--mcp-config '{project_path_unix}/mcp_config.json'" if os.path.isfile(mcp_config_path) else ""

            prompt = f"""You are finalizing a successful Google Play upload for {app.name} ({app.app_type}).
Track: {track}
Version: {version}
GitHub remote: {app.github_url}
Project path: {app.project_path}

TASK: Safely commit and push the current code to the GitHub remote above.
DO NOT change any source code. Your only job is gitignore + commit + push.

STEP 1 — INITIALIZE REPO IF NEEDED:
- If `.git/` does not exist, run `git init` and `git branch -M main`.

STEP 2 — VERIFY / UPDATE .gitignore (MANDATORY):
Read `.gitignore`. If missing, create one. Ensure it EXCLUDES all of the following (append any missing entries; do not remove existing entries):
- Build outputs: `build/`, `dist/`, `.gradle/`, `.dart_tool/`, `.flutter-plugins`, `.flutter-plugins-dependencies`, `node_modules/`, `__pycache__/`, `android/build/`, `android/app/build/`, `android/.gradle/`, `ios/build/`, `*.apk`, `*.aab`, `*.ipa`, `*.exe`, `*.app`, `*.so`, `*.dll`
- Signing / secrets: `*.keystore`, `*.jks`, `key.properties`, `local.properties`, `google-services.json`, `GoogleService-Info.plist`, `firebase-adminsdk*.json`, `service_account*.json`, `.env`, `.env.*`, `*.pem`, `*.key`, `mcp_config.json`, `mcp_servers.json`, `settings.json`
- Editor / OS: `.DS_Store`, `Thumbs.db`, `.idea/`, `.vscode/`, `*.iml`
- Anything else that looks like a secret or a large generated binary.

STEP 3 — SAFETY AUDIT (BEFORE STAGING):
Run `git status --porcelain`. For EACH changed or untracked file:
- REJECT (do not stage) if the path or name suggests a secret: contains `keystore`, `.jks`, `key.properties`, `service_account`, `firebase-adminsdk`, `google-services.json`, `.env`, `.pem`, `.key`, `mcp_config.json`, `mcp_servers.json`, `settings.json`, or any API token file.
- REJECT any binary build artifact under `build/`, `dist/`, `out/`, `android/app/build/`, `ios/build/` (apk, aab, ipa, exe, so, dll).
- REJECT any file larger than 10 MB (`git ls-files -s` / `du -b` / `stat -c %s`). Add it to `.gitignore` instead.
- If a rejected file is already tracked, run `git rm --cached <path>` and commit that removal as part of this commit.

STEP 4 — CONFIGURE REMOTE:
- `git remote get-url origin` — if it fails, run `git remote add origin {app.github_url}`.
- If origin is set but does NOT match `{app.github_url}`, STOP and report. DO NOT overwrite it.

STEP 5 — COMMIT (only if there is something safe to stage):
- Stage files by explicit path — NEVER use `git add -A` or `git add .` blindly. Add only files that passed the audit.
- Commit message exactly: `Release v{version} to {track}`
- If after the audit there is nothing to stage, skip the commit and continue to Step 6 (there may still be unpushed local commits).

STEP 6 — PUSH:
- Get current branch: `git rev-parse --abbrev-ref HEAD`. If on a detached HEAD, abort and report.
- Run `git push -u origin <branch>`.
- NEVER use `--force` or `--force-with-lease`.
- If push fails due to non-fast-forward, abort and report — DO NOT force.
- If push prompts for credentials (GIT_TERMINAL_PROMPT is disabled so it will just fail), report the auth failure.

HARD RULES:
- Do NOT modify source code.
- Do NOT delete files from the working tree (only `git rm --cached` to untrack).
- Do NOT commit secrets or large binaries under any circumstance.
- Do NOT run interactive commands.
- If anything is ambiguous or risky, abort and explain — do not guess.

At the end, print a one-paragraph summary of what you committed (commit SHA) and pushed, or why you skipped."""

            env = os.environ.copy()
            env["GIT_TERMINAL_PROMPT"] = "0"
            # Optional per-app deploy key (apps.git_ssh_key_path, admin-set).
            ssh_key = (getattr(app, "git_ssh_key_path", "") or "").strip()
            if ssh_key and os.path.isfile(os.path.expanduser(ssh_key)):
                env["GIT_SSH_COMMAND"] = (
                    f"ssh -i {shlex.quote(os.path.expanduser(ssh_key))} -o IdentitiesOnly=yes"
                )

            cmd = f'cd {pp_q} && {cb_q} -p --dangerously-skip-permissions --verbose {mcp_flag}'
            process = subprocess.Popen(
                [bash_exe, "-l", "-c", cmd],
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                text=True,
                encoding="utf-8",
                errors="replace",
                cwd=app.project_path,
                env=env,
            )
            try:
                stdout, _ = process.communicate(input=prompt, timeout=600)
            except subprocess.TimeoutExpired:
                try:
                    self._kill_build_tree(process)
                except Exception:
                    process.kill()
                logger.warning("git push agent timed out for app %s", app.id)
                event_log.append(
                    "app.git_push",
                    {"app_id": app.id, "ok": False, "version": version, "track": track, "error": "timeout"},
                )
                return

            tail = "\n".join((stdout or "").splitlines()[-20:])
            logger.info(
                "git push agent for app %s finished rc=%s\n%s",
                app.id, process.returncode, tail,
            )
            event_log.append(
                "app.git_push",
                git_push_event(app.id, version, track, process.returncode, stdout),
            )
        except Exception as e:
            logger.exception("git push agent crashed for app %s: %s", app.id, e)
            try:
                if process and process.poll() is None:
                    self._kill_build_tree(process)
            except Exception:
                pass
            event_log.append(
                "app.git_push",
                {"app_id": app.id, "ok": False, "version": version, "track": track, "error": str(e)},
            )
