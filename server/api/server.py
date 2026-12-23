"""AppManager REST API — exposes full DB to mobile app via Cloudflare Tunnel."""

import asyncio
import os
import re
import sys
import json
import logging
import secrets
import shlex
import subprocess
import signal
import threading
import tempfile
import shutil
import random
import urllib.request
import urllib.error
from pathlib import Path
import time
import psutil
from datetime import datetime, timezone
from typing import Optional
from contextlib import asynccontextmanager

from email.utils import formatdate, parsedate_to_datetime

from fastapi import Depends, FastAPI, HTTPException, Query, Request, Response
from fastapi.middleware.cors import CORSMiddleware
from fastapi.middleware.gzip import GZipMiddleware
from fastapi.responses import FileResponse, StreamingResponse
from starlette.middleware.base import BaseHTTPMiddleware
from starlette.responses import JSONResponse
from pydantic import BaseModel, Field

# Add parent to path for imports
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from database.db_manager import DBManager
from config.constants import TECH_STACKS
from config.settings_loader import get_settings, get_live_setting, platforms as _platforms, set_platforms as _set_platforms, PlatformDisabled
from config.path_utils import to_unix_path
from core import access as access_policy
from core import users as users_core
from core import store_status as store_status_core
from core import play_levelling

logger = logging.getLogger(__name__)

DB_PATH = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "app_manager.db")
# Where screenshots pulled from the game-reports worker are stored on disk. Kept
# next to the DB; served to the mobile app only through the reports endpoints.
REPORTS_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "report_attachments")
DEATHPIN_DIR = ""  # Legacy — disabled
DIRECTIVES_FILE = os.path.join(DEATHPIN_DIR, "user_directives.json")


def _get_tool_paths() -> dict:
    """Get resolved tool paths from settings."""
    s = get_settings()
    return {
        "claude_bin": s.get("claude_path", "") or "claude",
        "gemini_bin": s.get("gemini_path", "") or "gemini",
        "codex_bin": s.get("codex_path", "") or "codex",
        "aider_bin": s.get("aider_path", "") or "aider",
        "bash_exe": s.get("bash_path", "") or "bash",
        "flutter_path": s.get("flutter_path", "") or "flutter",
        "godot_path": s.get("godot_path", "") or "godot",
        "unity_path": s.get("unity_path", "") or "Unity",
    }


from core.app_detector import AppDetector
from core.autofix_engine import AutoFixEngine
from core.client_cursors import client_cursors
from core.deploy_engine import DeployEngine
from core.event_bus import event_bus
from core.event_log import event_log
from core.internet_monitor import InternetMonitor


def _cleanup_stale_db_state(db_inst: DBManager):
    """Reset DB records stuck from a previous crash (zombie state cleanup)."""
    # Reset apps stuck in "building", "fixing" or "uploading" back to "idle"
    try:
        for a in db_inst.get_all_apps():
            if a.status in ("building", "fixing", "uploading"):
                print(f"[Startup] Resetting stuck app '{a.name}' from '{a.status}' to 'idle'")
                db_inst.update_app(a.id, status="idle")
    except Exception as e:
        print(f"[Startup] App cleanup warning: {e}")

    # Reset builds stuck in "running" to "failed"
    try:
        for a in db_inst.get_all_apps():
            builds = db_inst.get_builds(app_id=a.id, limit=5)
            for b in builds:
                if b.status == "running":
                    print(f"[Startup] Marking stuck build #{b.id} as failed")
                    db_inst.update_build(b.id, status="failed",
                                         log_output=(b.log_output or "") + "\n[AppManager restarted - build interrupted]",
                                         completed_at=datetime.now().isoformat())
    except Exception as e:
        print(f"[Startup] Build cleanup warning: {e}")


def _detect_engine(a) -> Optional[str]:
    """Engine currently on disk for an app, or None if it can't be determined.

    Returns None (rather than "custom") when the project folder is missing or
    carries no marker file, so a temporarily-unreachable drive never rewrites a
    known-good app_type.
    """
    if not a.project_path or not os.path.isdir(a.project_path):
        return None
    detected = AppDetector().detect(a.project_path).get("app_type", "custom")
    return None if detected == "custom" else detected


def _resync_app_engines(db_inst: DBManager):
    """Re-detect each app's engine so a migrated project stops reporting the old one.

    app_type is written once at import and then never revisited, so a project
    ported between engines (Godot -> Unity) kept serving the stale engine to the
    dashboard AND to the build/deploy engines, which pick their command from it.
    """
    try:
        for a in db_inst.get_all_apps():
            detected = _detect_engine(a)
            if detected and detected != a.app_type:
                logger.info("Engine changed for '%s': %s -> %s", a.name, a.app_type, detected)
                print(f"[Startup] Engine changed for '{a.name}': {a.app_type} -> {detected}")
                db_inst.update_app(a.id, app_type=detected)
    except Exception as e:
        print(f"[Startup] Engine re-detect warning: {e}")


@asynccontextmanager
async def lifespan(app: FastAPI):
    # Capture the main event loop so event_bus.publish() works from worker
    # threads (FastAPI sync def handlers, deploy build subprocess threads).
    # Without this, asyncio.get_running_loop() raises RuntimeError from any
    # thread that's not the main one and events get silently dropped —
    # which would break live push for every sync endpoint in the server.
    event_bus.bind_loop(asyncio.get_running_loop())

    app.state.db = DBManager(DB_PATH)
    _cleanup_stale_db_state(app.state.db)
    _reset_orphaned_in_progress_tasks(app.state.db)
    _resync_app_engines(app.state.db)
    settings = get_settings()
    app.state.internet = InternetMonitor(
        check_url=settings.get("internet_check_url", "https://api.anthropic.com"),
        interval=int(settings.get("internet_check_interval", "30")),
    )
    app.state.internet.start()
    app.state.autofix = AutoFixEngine(app.state.db, app.state.internet, settings)
    app.state.autofix.load_queued_issues()
    app.state.deploy = DeployEngine(app.state.db, settings)

    # Store status memory (Play tracks, TestFlight / App Store): refreshed
    # after every finished upload, every 6 h in the background, and on demand.
    def _store_status_changed(changed_app_id: int):
        app.state.db.touch_app(changed_app_id)
        _publish_app_changed(changed_app_id)

    app.state.store_status = store_status_core.StoreStatusService(
        app.state.db, settings, on_changed=_store_status_changed)
    app.state.deploy.on("deploy_status", app.state.store_status.on_deploy_status)
    app.state.store_status.start_periodic(lambda: app.state.db.get_all_apps())

    # ComfyUI ve LAN sitesi AGB ile birlikte kalksin. Ayri thread'de: ComfyUI'nin
    # acilmasi dakikalar surebilir, sunucu bunu beklemesin. Ayakta olanlara
    # dokunulmaz, kapanista da oldurulmezler (settings.json -> side_services).
    if yan_servisler is not None:
        try:
            yan_servisler.start_all()
        except Exception as e:
            logger.warning("yan servisler baslatilamadi: %s", e)
    # Auto-setup MCP presets if not yet populated
    if not _load_mcp_servers():
        try:
            auto_setup_mcp_presets()
        except Exception as e:
            logger.warning("MCP auto-setup failed: %s", e)

    # Periodically prune archived event-log segments every active client has
    # already consumed. Without this, replay_since walks every archive on each
    # reconnect and the archives grow without bound. min_active_seq() returns 0
    # when no client has been heard from recently, which prunes nothing (seqs
    # start at 1) — so this only ever deletes fully-acknowledged segments.
    _event_prune_stop = threading.Event()

    def _prune_event_archives_loop():
        while not _event_prune_stop.wait(3600):  # hourly
            try:
                removed = event_log.prune_archives(client_cursors.min_active_seq())
                if removed:
                    logger.info("event_log: pruned %d archived segment(s)", removed)
            except Exception as e:
                logger.debug("event_log prune failed: %s", e)

    threading.Thread(target=_prune_event_archives_loop, daemon=True).start()

    # Periodically archive finished tasks for every app so tasklist.json stays
    # bounded even for apps that never go through the deploy pipeline.
    def _archive_tasks_loop():
        while not _event_prune_stop.wait(ARCHIVE_SWEEP_INTERVAL_S):
            _archive_sweep_all_apps()

    threading.Thread(target=_archive_tasks_loop, daemon=True).start()

    # Pull in-game bug reports / suggestions from the game-reports Cloudflare
    # Worker, store them locally, and erase them from the worker (transient
    # inbox). Only runs if the reports worker is configured in settings.
    os.makedirs(REPORTS_DIR, exist_ok=True)

    def _poll_reports_loop():
        cfg = _reports_config()
        interval = cfg["poll_seconds"] if cfg else 60
        while not _event_prune_stop.wait(interval):
            try:
                _pull_reports_once(app.state.db)
            except Exception as e:
                logger.debug("reports poll failed: %s", e)

    if _reports_config():
        threading.Thread(target=_poll_reports_loop, daemon=True).start()

    yield
    _event_prune_stop.set()
    app.state.store_status.stop()
    app.state.deploy.shutdown()
    app.state.internet.stop()
    app.state.autofix.stop_processing()


app = FastAPI(title="AppManager API", version="1.0.0", lifespan=lifespan)
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"], expose_headers=["*"])
# Compress JSON responses over a threshold. Tasklists and /api/sync payloads
# gzip to ~22-28% of their raw size — huge win on flaky mobile connections
# where every kilobyte costs an RTT in retransmits.
app.add_middleware(GZipMiddleware, minimum_size=1000)


class ApiKeyMiddleware(BaseHTTPMiddleware):
    """Validate X-API-Key header on all /api/* routes (except health & pair).

    Multi-user: the key resolves to a user (settings.json key = admin user 1,
    other keys = rows of the `users` table, matched by SHA-256). The user is
    put on `request.state.user` and core/access.py decides what it may call:
    admins everything, members only their own apps (others answer 404) and no
    server-wide tools (403).

    Docs (/docs, /openapi.json, /redoc) are ALSO gated behind the key — they
    are reachable over the public Cloudflare tunnel and would otherwise leak
    the full route map to anyone with the URL. /api/pair stays open at the
    middleware layer but enforces its own one-time pairing-code gate inside
    the handler (see the `pair` endpoint), so the tunnel URL alone can't
    harvest the API key.
    """

    # Routes that need no API key AND no pairing code.
    OPEN_PATHS = {"/", "/api/health"}
    # Pairing endpoint: open at the middleware, gated by a one-time code inside.
    PAIR_PATHS = {"/api/pair"}
    # API docs — must be gated (they expose the schema over the public tunnel).
    DOCS_PATHS = {"/docs", "/openapi.json", "/redoc", "/docs/oauth2-redirect"}

    async def dispatch(self, request: Request, call_next):
        path = request.url.path.rstrip("/")
        # OPTIONS (CORS preflight) and always-open routes need no auth.
        if request.method == "OPTIONS" or path in self.OPEN_PATHS or path in self.PAIR_PATHS:
            return await call_next(request)
        # Everything that needs the key: all /api routes plus the docs paths.
        # Any other non-API path (static, root variants) stays open.
        if not (path.startswith("/api") or path in self.DOCS_PATHS):
            return await call_next(request)

        settings = get_settings()
        expected_key = settings.get("api_key", "")
        if not expected_key:
            # No key configured yet — allow all (first-run grace)
            request.state.user = users_core.implicit_admin()
            return await call_next(request)

        provided_key = request.headers.get("X-API-Key", "")
        app_db = getattr(request.app.state, "db", None)
        user = users_core.resolve_user(app_db, provided_key, expected_key)
        if user is None:
            return JSONResponse(
                status_code=401,
                content={"error": "Unauthorized", "message": "Invalid or missing API key"},
            )
        request.state.user = user
        if not user.is_admin:
            denial = access_policy.check(app_db, user, request.method, path)
            if denial is not None:
                body = ({"detail": "Not found"} if denial.status == 404
                        else {"error": "Forbidden", "message": denial.message})
                return JSONResponse(status_code=denial.status, content=body)
        return await call_next(request)


app.add_middleware(ApiKeyMiddleware)


def db() -> DBManager:
    return app.state.db


# ── Users / access helpers ───────────────────────────────────

def _current_user(request: Optional[Request]) -> "users_core.User":
    """The caller. Internal calls (no request) and requests that bypassed the
    key middleware (open routes) count as the admin."""
    if request is None:
        return users_core.implicit_admin()
    return getattr(request.state, "user", None) or users_core.implicit_admin()


def admin_required(request: Request) -> "users_core.User":
    """Route dependency: refuse members. The middleware already default-denies
    members on every route core/access.py does not list; this keeps admin-only
    routes safe even if someone widens that list by mistake."""
    user = _current_user(request)
    if not user.is_admin:
        raise HTTPException(403, "Admin only")
    return user


def _owned_app_ids(request: Optional[Request]) -> Optional[set[int]]:
    """None for admins (no filter); the ids of the member's own apps otherwise."""
    user = _current_user(request)
    if user.is_admin:
        return None
    return db().get_app_ids_for_owner(user.id)


def _require_own_app(request: Optional[Request], app_id: int):
    """Load an app the caller may act on, else 404 (never 403: a member must
    not learn that another user's app exists)."""
    a = db().get_app(app_id)
    owned = _owned_app_ids(request)
    if not a or (owned is not None and a.id not in owned):
        raise HTTPException(404, "App not found")
    return a

def autofix() -> AutoFixEngine:
    return app.state.autofix


# ── Pydantic Models ──────────────────────────────────────────

class IssueCreate(BaseModel):
    app_id: int
    title: str
    description: str = ""
    category: str = "bug"
    priority: int = 3
    source: str = "mobile"
    assigned_ai: str = ""

class IssueUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    category: Optional[str] = None
    priority: Optional[int] = None
    status: Optional[str] = None
    assigned_ai: Optional[str] = None
    fix_prompt: Optional[str] = None

class ReportUpdate(BaseModel):
    status: Optional[str] = None  # open | closed

class NoticeCreate(BaseModel):
    source: str = ""         # e.g. weekly_report, play_reviews
    title: str
    body: str = ""
    key: Optional[str] = None  # same key = replace that notice (reruns)

class NoticeUpdate(BaseModel):
    read: Optional[bool] = None

class AppUpdate(BaseModel):
    name: Optional[str] = None
    notes: Optional[str] = None
    status: Optional[str] = None
    app_type: Optional[str] = None
    publish_status: Optional[str] = None
    fix_strategy: Optional[str] = None
    package_name: Optional[str] = None
    project_path: Optional[str] = None
    github_url: Optional[str] = None
    play_store_url: Optional[str] = None
    website_url: Optional[str] = None
    console_url: Optional[str] = None
    apple_app_id: Optional[str] = None
    app_store_url: Optional[str] = None
    # Admin only (see _ADMIN_ONLY_APP_FIELDS)
    owner_user_id: Optional[int] = None
    play_account: Optional[str] = None  # "" = default account
    git_ssh_key_path: Optional[str] = None

class DirectiveCreate(BaseModel):
    message: str
    priority: str = "normal"  # normal|urgent
    target_app: str = ""  # empty = general, or app slug

class TaskCreate(BaseModel):
    app_id: Optional[int] = None
    title: str
    description: str = ""
    task_type: str = "issue"  # issue|idea|feature|fix
    priority: str = "normal"  # normal|urgent
    attachments: Optional[list] = None  # base64-encoded images/PDFs from mobile
    depends_on: Optional[list] = None  # ids of tasks that must finish first

class GddUpdate(BaseModel):
    content: str

class AppCreate(BaseModel):
    name: str
    app_type: str = "flutter"  # flutter|godot|unity|phaser|python|web
    fix_strategy: str = "claude"

class AutomationCreate(BaseModel):
    app_id: int
    ai_agent: str = "claude"  # claude|gemini|codex
    interval_minutes: int = 10
    prompt: str = ""  # master prompt for each session
    max_session_minutes: int = 18
    mcp_servers: Optional[list] = None  # MCP server names to use

class AutomationUpdate(BaseModel):
    ai_agent: Optional[str] = None
    interval_minutes: Optional[int] = None
    prompt: Optional[str] = None
    max_session_minutes: Optional[int] = None
    mcp_servers: Optional[list] = None

class BuildTrigger(BaseModel):
    app_id: int
    build_type: str = "appbundle"

class DeployRequest(BaseModel):
    track: str = "internal"  # internal|alpha|beta|production
    build_target: str = "aab"  # flutter: apk|aab|exe|web|ios|dual / godot: apk|aab|windows|web|linux
                               # unity: apk|aab|debug / phaser: apk|aab|debug|web
    upload: bool = False  # upload to stores after build
    # False (default): an app that is on both Google Play and the App Store is
    # always built for both, so the two stores never drift to different
    # versions. True: build only the requested store.
    single_store: bool = False


def deploy_engine() -> DeployEngine:
    return app.state.deploy


# ── Root & Health ─────────────────────────────────────────────

@app.get("/")
def root():
    return {"name": "AppManager API", "version": "1.0.0", "status": "running", "docs": "/docs"}

try:
    from core import comfy_gen
except Exception as _e:  # ComfyUI kurulu degilse sunucu yine acilsin
    comfy_gen = None
    print(f"[AutoGameBuilder] comfy_gen yuklenemedi: {_e}")

try:  # Jigsaw dort akisli yayin hatti (r2manager boru hattinin sunucu tarafi)
    from core import jigsaw_flow
    try:
        from core import cbn_flow
    except Exception as _e2:  # noqa: BLE001
        cbn_flow = None
        print(f"[AutoGameBuilder] cbn_flow yuklenemedi: {_e2}")
    try:  # Karakter Modu (gorev #286) - ayni op defterini paylasir
        from core import character_flow
    except Exception as _e3:  # noqa: BLE001
        character_flow = None
        print(f"[AutoGameBuilder] character_flow yuklenemedi: {_e3}")
    try:  # Kart Modu (gorev #321) - Hot Card Games kart hatti, ayni op defteri
        from core import card_flow
    except Exception as _e4:  # noqa: BLE001
        card_flow = None
        print(f"[AutoGameBuilder] card_flow yuklenemedi: {_e4}")
except Exception as _e:
    jigsaw_flow = None
    cbn_flow = None
    character_flow = None
    card_flow = None
    print(f"[AutoGameBuilder] jigsaw_flow yuklenemedi: {_e}")

try:  # AGB ile birlikte kalkan yerel servisler (ComfyUI + LAN sitesi)
    from core import yan_servisler
except Exception as _e:
    yan_servisler = None
    print(f"[AutoGameBuilder] yan_servisler yuklenemedi: {_e}")


@app.get("/api/health")
def health():
    return {"status": "ok", "time": datetime.now().isoformat()}


def _utc_now_str() -> str:
    """Return 'YYYY-MM-DD HH:MM:SS' in UTC — matches SQLite's datetime('now')
    format exactly so string comparisons against updated_at columns are
    well-defined.

    Why UTC and not local time: SQLite's datetime('now') is UTC, so every
    touch_app/update_app write stores UTC. If the sync endpoint handed
    clients a local-time string for lastSyncTime, the client would round-trip
    it back as a `since` parameter that's ahead of every UTC row by the
    local UTC offset — and `WHERE updated_at > since` would then filter out
    everything forever. Using UTC throughout keeps client timestamps and
    server timestamps in the same clock."""
    return datetime.now(timezone.utc).strftime("%Y-%m-%d %H:%M:%S")


def _publish_app_changed(app_id: int) -> None:
    """Record an `app.updated` op in the event log AND fan it out to every
    live SSE subscriber. The log write is what survives server restarts and
    lets reconnecting clients catch up by `since_seq`; the fan-out is what
    gives currently-connected phones <1s latency. Payload is the same
    shape /api/sync returns, so the client can saveApps straight from it."""
    try:
        a = db().get_app(app_id)
        if not a:
            return
        counts = db().count_issues_by_app(status="open")
        event_log.append("app.updated", {"app": _app_dict(a, issue_counts=counts)})
    except Exception as e:
        logger.debug("_publish_app_changed failed for %s: %s", app_id, e)


def _reconcile_tasklist_mtimes():
    """Catch tasklist.json edits made outside the API (e.g. Claude editing
    the file directly during an autonomous session). _save_tasklist normally
    bumps app.updated_at via touch_app AND emits an `app.updated` op, but
    file-system writes that bypass the API leave both the DB clock stale
    AND the op log missing the change — so the dashboard never sees it.

    For every app whose tasklist.json mtime drifted ahead of the DB row,
    (1) bump updated_at so the legacy /api/sync delta query catches the
    change, and (2) emit an app.updated op so live SSE subscribers receive
    fresh task_status in ~100ms. Both paths are idempotent: the second
    reconcile call in a row finds no newer files and emits nothing."""
    try:
        for a in db().get_all_apps(include_archived=True):
            try:
                path = _tasklist_path(a)
                if not os.path.isfile(path):
                    continue
                # fromtimestamp with tz=utc gives us the file mtime in UTC
                # regardless of the host's local timezone. The DB stores UTC
                # as a naive string, so drop the tz to make them comparable.
                file_mtime = datetime.fromtimestamp(
                    os.path.getmtime(path), tz=timezone.utc
                ).replace(tzinfo=None)
                row_updated = a.updated_at
                if isinstance(row_updated, str):
                    try:
                        row_dt = datetime.strptime(row_updated, "%Y-%m-%d %H:%M:%S")
                    except ValueError:
                        row_dt = datetime.fromisoformat(row_updated.replace("T", " ").split(".")[0])
                else:
                    row_dt = row_updated
                if file_mtime > row_dt:
                    # Out-of-band edits are how Claude sessions complete
                    # tasks — sweep their mirrored issues closed here.
                    _close_linked_issues(a.id, _load_tasklist(a))
                    db().touch_app(a.id)
                    # Emit an op with fresh task_status so the op-log path
                    # delivers the change to SSE clients. _publish_app_changed
                    # re-reads the DB row (now with the bumped updated_at)
                    # and calls _app_dict which recomputes task_status from
                    # the on-disk tasklist, so the emitted event carries
                    # the latest counts.
                    _publish_app_changed(a.id)
            except Exception as e:
                logger.debug("tasklist mtime check failed for app %s: %s", a.id, e)
    except Exception as e:
        logger.debug("reconcile tasklist mtimes failed: %s", e)


def _filter_sync_for_member(owned: set[int], result: dict) -> dict:
    """A member's sync: own apps and their issues/builds/sessions only.

    Deletions are kept for own apps and for apps that no longer exist (the
    owner of a deleted app can't be looked up any more, and a bare id tells
    nothing); deletions under another user's live app are dropped."""
    result["apps"] = [a for a in result["apps"] if a.get("id") in owned]
    for key in ("issues", "builds", "sessions"):
        result[key] = [r for r in result[key] if r.get("app_id") in owned]
    result["deleted"] = [
        d for d in result["deleted"]
        if d.get("app_id") in owned
        or (d.get("app_id") is not None and db().get_app(d["app_id"]) is None)
    ]
    return result


@app.get("/api/sync")
def sync_delta(since: str = "", request: Request = None):
    """Return all records changed since the given ISO timestamp.
    If since is empty, returns everything (full sync)."""
    _reconcile_tasklist_mtimes()
    # Capture replay watermarks BEFORE the snapshot reads. Updates made while
    # reading must remain eligible for the next delta / SSE replay.
    snapshot_time = _utc_now_str()
    snapshot_seq = event_log.current_seq
    counts = db().count_issues_by_app(status="open")
    if since:
        apps = [_app_dict(a, issue_counts=counts) for a in db().get_apps_since(since)]
        issues = [_issue_dict(i) for i in db().get_issues_since(since)]
        builds = [_build_dict(b) for b in db().get_builds_since(since)]
        sessions = [_session_dict(s) for s in db().get_sessions_since(since)]
        deleted = db().get_deleted_since(since)
    else:
        apps = [_app_dict(a, issue_counts=counts) for a in db().get_all_apps(include_archived=True)]
        issues = [_issue_dict(i) for i in db().get_all_issues()]
        builds = [_build_dict(b) for b in db().get_all_builds()]
        sessions = [_session_dict(s) for s in db().get_all_sessions()]
        deleted = []
    result = {
        "apps": apps,
        "issues": issues,
        "builds": builds,
        "sessions": sessions,
        "deleted": deleted,
        "server_time": snapshot_time,
        "event_seq": snapshot_seq,
    }
    if request is not None:
        owned = _owned_app_ids(request)
        if owned is not None:
            result = _filter_sync_for_member(owned, result)
    return result


def _event_app_id(event: dict) -> Optional[int]:
    app_id = event.get("app_id")
    if app_id is None and isinstance(event.get("app"), dict):
        app_id = event["app"].get("id")
    try:
        return int(app_id) if app_id is not None else None
    except (TypeError, ValueError):
        return None


def _event_visible(user, event: dict) -> bool:
    """Admins get every op; members only ops about apps they own (an op with
    no app is server-wide and stays hidden)."""
    if user.is_admin:
        return True
    app_id = _event_app_id(event)
    if app_id is None:
        return False
    a = db().get_app(app_id)
    return a is not None and a.owner_user_id == user.id


def _sse_frame(event: dict) -> bytes:
    """Format one log entry as an SSE frame with an `id:` line so the
    client can remember `last_seq` without parsing the JSON body just
    to extract it."""
    seq = event.get("seq")
    body = json.dumps(event, ensure_ascii=False)
    if seq is not None:
        return f"id: {seq}\ndata: {body}\n\n".encode("utf-8")
    return f"data: {body}\n\n".encode("utf-8")


@app.get("/api/events")
async def events_stream(
    request: Request,
    client_id: str = Query(default="", description="Per-install UUID so the server can track per-client cursors."),
    last_seq: int = Query(default=0, description="Highest seq the client has successfully applied. Server replays everything after this."),
    email: str = Query(default="", description="Optional human-readable label (Google sign-in email) stored alongside the cursor for debugging."),
):
    """Operation-log SSE stream.

    Flow:
    1. Client identifies itself by `client_id` (a UUID it generated on
       first launch, stored in Hive). Optionally sends `last_seq` —
       the highest op it has successfully applied to its local cache.
    2. Server replays the persistent event log from `last_seq + 1`
       through the current head. Each entry ships as an SSE frame with
       an `id:` line carrying the seq.
    3. After the replay drains, the handler subscribes to the live
       event_bus and streams new ops as they're recorded.
    4. Heartbeats every 15s keep proxies (Cloudflare, phone OS) from
       killing an idle socket.

    On client disconnect the handler unsubscribes cleanly and the next
    reconnect picks up from wherever the client had ack'd — so a phone
    that goes offline for 20 minutes comes back, sends `last_seq=1247`,
    and only downloads the ops that happened in those 20 minutes.
    """
    if client_id:
        try:
            client_cursors.touch(client_id, email=email or None)
        except Exception as e:
            logger.debug("cursor touch failed for %s: %s", client_id, e)

    # Catch any out-of-band tasklist edits (Claude sessions, manual file
    # tweaks) before we decide what to replay. If a file is newer than
    # its DB row, reconcile emits an op which lands in the log — and the
    # replay loop below picks it up along with everything else, so the
    # client gets it without a separate code path.
    try:
        _reconcile_tasklist_mtimes()
    except Exception as e:
        logger.debug("events connect reconcile failed: %s", e)

    queue = await event_bus.subscribe()
    user = _current_user(request)

    async def iterator():
        # Track the highest seq we've sent on this connection so the live
        # drain below can filter out anything the client already saw via
        # replay or baseline. Starts at `last_seq` (what the client told
        # us it has) and advances as we yield.
        high_water = last_seq
        try:
            yield b": connected\n\n"

            # Replay the persistent log from wherever this client left off.
            try:
                for entry in event_log.replay_since(last_seq):
                    seq = entry.get("seq")
                    if _event_visible(user, entry):
                        yield _sse_frame(entry)
                    if isinstance(seq, int) and seq > high_water:
                        high_water = seq
            except Exception as e:
                logger.debug("event_log replay failed: %s", e)

            # First-ever connect (no persisted cursor, log has nothing
            # newer than what the client already has): synthesise a
            # baseline snapshot so the client can reconstruct current
            # state without the log needing historical entries.
            #
            # The baseline does NOT call event_log.append — it would bloat
            # the log with synthetic entries on every fresh install AND
            # each append would fan out through event_bus into our own
            # queue, producing duplicate events. Instead we tag each
            # baseline frame with the log's *current head* seq. After the
            # client applies them, its last_seq == head, so the next
            # reconnect returns zero replay rows and picks up from the
            # real live stream.
            if high_water == last_seq and last_seq == 0:
                try:
                    baseline_seq = event_log.current_seq
                    counts = db().count_issues_by_app(status="open")
                    for a in db().get_all_apps(include_archived=True):
                        if not user.is_admin and a.owner_user_id != user.id:
                            continue
                        snapshot_frame = {
                            "seq": baseline_seq,
                            "type": "app.updated",
                            "app": _app_dict(a, issue_counts=counts),
                        }
                        yield _sse_frame(snapshot_frame)
                    high_water = max(high_water, baseline_seq)
                except Exception as e:
                    logger.debug("baseline snapshot failed: %s", e)

            # Live event loop. Drain queue entries as the event bus
            # publishes them; fall through to a heartbeat every 15s.
            while True:
                if await request.is_disconnected():
                    return
                try:
                    event = await asyncio.wait_for(queue.get(), timeout=15.0)
                except asyncio.TimeoutError:
                    yield b": hb\n\n"
                    continue
                seq = event.get("seq")
                # Skip anything the client already has. Happens when a
                # publish races with our replay loop — the fan-out lands
                # in our queue before we've finished yielding from disk.
                if isinstance(seq, int) and seq <= high_water:
                    continue
                if _event_visible(user, event):
                    yield _sse_frame(event)
                if isinstance(seq, int) and seq > high_water:
                    high_water = seq
        finally:
            await event_bus.unsubscribe(queue)

    return StreamingResponse(
        iterator(),
        media_type="text/event-stream",
        headers={
            "Cache-Control": "no-cache, no-transform",
            "X-Accel-Buffering": "no",  # tell nginx/CF not to buffer
            "Connection": "keep-alive",
        },
    )


class _AckBody(BaseModel):
    client_id: str
    last_seq: int
    email: Optional[str] = None


@app.post("/api/events/ack")
def events_ack(body: _AckBody):
    """Client ack: "I have successfully applied everything through seq N."

    The server records this against the client's cursor so the next
    reconnect only replays events after N — and so log rotation can
    safely archive segments every active client has already consumed.
    """
    if not body.client_id:
        raise HTTPException(400, "client_id required")
    client_cursors.update(body.client_id, body.last_seq, email=body.email)
    return {"ok": True}


# ── Pairing code gate ─────────────────────────────────────────
# The server is exposed over `cloudflared tunnel --url http://localhost:8000`,
# so every tunneled request arrives from 127.0.0.1 — a localhost check is no
# gate at all. Instead we mint a short-lived, single-use pairing code that is
# printed to the server console; the pairing client must present it. The code
# never travels over the tunnel unsolicited, so a URL alone can't harvest the
# API key.
_PAIRING_TTL_SECONDS = 600  # 10 minutes
_pairing_lock = threading.Lock()
_pairing_state = {"code": "", "expires": 0.0, "used": False}


def _announce_pairing_code(code: str) -> None:
    line = f"[AutoGameBuilder] Pairing code (valid {_PAIRING_TTL_SECONDS // 60} min): {code}"
    print("=" * len(line))
    print(line)
    print("=" * len(line))
    logger.info("Pairing code generated (valid %ds)", _PAIRING_TTL_SECONDS)


def _current_pairing_code() -> str:
    """Return the active pairing code, regenerating (and re-announcing) it if
    it has expired or was already consumed. Must be called under _pairing_lock."""
    now = time.time()
    st = _pairing_state
    if (not st["code"]) or st["used"] or now >= st["expires"]:
        st["code"] = secrets.token_hex(3).upper()  # 6 hex chars, easy to type
        st["expires"] = now + _PAIRING_TTL_SECONDS
        st["used"] = False
        _announce_pairing_code(st["code"])
    return st["code"]


@app.get("/api/pair")
def pair(request: Request, code: str = Query("")):
    """Return pairing data (API key + worker URL) for QR code display.

    Requires the one-time pairing code shown on the server console. Presenting
    no/invalid code triggers generation of a fresh code (printed to console) so
    the operator can read it and retry — the response never leaks the key."""
    with _pairing_lock:
        expected = _current_pairing_code()
        provided = (code or "").strip().upper()
        if not provided or not secrets.compare_digest(provided, expected):
            raise HTTPException(
                403,
                "Pairing requires the one-time code shown on the server console. "
                "A fresh code has just been printed there — pass it as ?code=XXXXXX.",
            )
        # Valid code — burn it so it can't be replayed.
        _pairing_state["used"] = True

    import base64
    settings = get_settings()
    api_key = settings.get("api_key", "")
    worker_url = settings.get("worker_url", "")
    if not api_key:
        raise HTTPException(500, "API key not generated yet — restart server")
    payload = json.dumps({"api_key": api_key, "worker_url": worker_url})
    return {"pair_data": base64.b64encode(payload.encode()).decode(), "worker_url": worker_url}


# ── Users (multi-user) ────────────────────────────────────────

class UserCreate(BaseModel):
    name: str
    role: str = users_core.ROLE_MEMBER
    projects_root: str = ""


class UserUpdate(BaseModel):
    name: Optional[str] = None
    projects_root: Optional[str] = None
    active: Optional[bool] = None


@app.get("/api/me")
def who_am_i(request: Request):
    """The caller's own user: lets the client hide admin-only screens."""
    u = _current_user(request)
    return {"id": u.id, "name": u.name, "role": u.role, "is_admin": u.is_admin}


@app.get("/api/users")
def list_users(_: "users_core.User" = Depends(admin_required)):
    counts: dict[int, int] = {}
    for a in db().get_all_apps(include_archived=True):
        counts[a.owner_user_id] = counts.get(a.owner_user_id, 0) + 1
    return [{**u.public_dict(), "app_count": counts.get(u.id, 0)} for u in db().list_users()]


@app.post("/api/users")
def create_user(body: UserCreate, _: "users_core.User" = Depends(admin_required)):
    """Create a user. The response carries its API key ONCE; only the hash is kept."""
    try:
        user, key = users_core.create_user(db(), body.name, body.role, body.projects_root)
    except ValueError as e:
        raise HTTPException(400, str(e))
    return {"user": user.public_dict(), "api_key": key}


@app.patch("/api/users/{user_id}")
def update_user(user_id: int, body: UserUpdate, _: "users_core.User" = Depends(admin_required)):
    if db().get_user(user_id) is None:
        raise HTTPException(404, "User not found")
    updates: dict = {}
    if body.name is not None:
        if not body.name.strip():
            raise HTTPException(400, "name is required")
        updates["name"] = body.name.strip()
    if body.projects_root is not None:
        updates["projects_root"] = (users_core.normalize_root(body.projects_root)
                                    if body.projects_root.strip() else "")
    if body.active is not None:
        if user_id == users_core.IMPLICIT_ADMIN_ID and not body.active:
            raise HTTPException(400, "the main admin cannot be deactivated")
        updates["active"] = 1 if body.active else 0
    db().update_user(user_id, **updates)
    return db().get_user(user_id).public_dict()


@app.post("/api/users/{user_id}/deactivate")
def deactivate_user(user_id: int, _: "users_core.User" = Depends(admin_required)):
    try:
        users_core.deactivate(db(), user_id)
    except LookupError:
        raise HTTPException(404, "User not found")
    except ValueError as e:
        raise HTTPException(400, str(e))
    return {"ok": True}


@app.post("/api/users/{user_id}/rotate-key")
def rotate_user_key(user_id: int, _: "users_core.User" = Depends(admin_required)):
    """New key for a user, returned ONCE. The old key stops working at once."""
    try:
        key = users_core.rotate_key(db(), user_id)
    except LookupError:
        raise HTTPException(404, "User not found")
    except ValueError as e:
        raise HTTPException(400, str(e))
    return {"user": db().get_user(user_id).public_dict(), "api_key": key}


@app.get("/api/play-accounts")
def list_play_accounts(_: "users_core.User" = Depends(admin_required)):
    """Names an app's play_account may take (paths are never sent)."""
    return {"accounts": users_core.play_account_names(get_settings())}


# ── Apps ──────────────────────────────────────────────────────

@app.get("/api/apps")
def list_apps(request: Request, include_archived: bool = False):
    apps = db().get_all_apps(include_archived=include_archived)
    owned = _owned_app_ids(request)
    if owned is not None:
        apps = [a for a in apps if a.id in owned]
    counts = db().count_issues_by_app(status="open")
    return [_app_dict(a, issue_counts=counts) for a in apps]

@app.get("/api/apps/{app_id}")
def get_app(app_id: int):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    result = _app_dict(a)
    result["open_issues"] = db().count_issues(app_id, status="open")
    result["total_issues"] = db().count_issues(app_id)
    return result

# Fields only an admin may change on an app: who owns it, which Play account
# uploads it and which ssh key pushes it all reach outside the app itself.
_ADMIN_ONLY_APP_FIELDS = ("owner_user_id", "play_account", "git_ssh_key_path")


@app.patch("/api/apps/{app_id}")
def update_app(app_id: int, body: AppUpdate, request: Request):
    a = _require_own_app(request, app_id)
    user = _current_user(request)
    updates = {k: v for k, v in body.model_dump().items() if v is not None}
    if not user.is_admin:
        blocked = [f for f in _ADMIN_ONLY_APP_FIELDS if f in updates]
        if blocked:
            raise HTTPException(403, f"Admin only: {', '.join(blocked)}")
    if "app_type" in updates and updates["app_type"] not in TECH_STACKS:
        raise HTTPException(
            400, f"Unknown app_type '{updates['app_type']}'. Valid: {sorted(TECH_STACKS)}")
    if "project_path" in updates and not user.is_admin:
        root = users_core.projects_root_for(user, get_settings())
        if not users_core.path_within(root, updates["project_path"]):
            raise HTTPException(400, "project_path must be inside your projects root")
    if "owner_user_id" in updates:
        owner = db().get_user(int(updates["owner_user_id"]))
        if owner is None or not owner.active:
            raise HTTPException(400, "owner_user_id: no such active user")
    if "play_account" in updates:
        # "" clears it back to the default service account.
        name = (updates["play_account"] or "").strip()
        if name and name not in users_core.play_account_names(get_settings()):
            raise HTTPException(400, f"Unknown play_account '{name}'")
        updates["play_account"] = name or None
    if updates:
        db().update_app(app_id, **updates)
    return {"ok": True}


@app.post("/api/apps/{app_id}/detect-engine")
def detect_app_engine(app_id: int):
    """Re-read the engine from disk and persist it if it changed.

    The same sweep runs at server start; this is the on-demand version for when
    a project is ported between engines while the server is up.
    """
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    detected = _detect_engine(a)
    if not detected:
        raise HTTPException(
            400,
            f"Cannot detect an engine at {a.project_path or '(no project_path set)'} — "
            f"no known marker file found.",
        )
    changed = detected != a.app_type
    if changed:
        logger.info("Engine changed for app %s: %s -> %s", a.id, a.app_type, detected)
        db().update_app(app_id, app_type=detected)
    return {"ok": True, "app_type": detected, "previous": a.app_type, "changed": changed}


# ── Per-App MCP Config ──────────────────────────────────────
APP_MCP_FILE = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "config", "app_mcp.json")


def _load_json_store(path: str, for_update: bool = False) -> dict:
    """A small JSON settings file; {} when there is none yet. `for_update`: the
    caller saves it back, so an unreadable file stops the request instead of
    being replaced by a nearly empty one."""
    if not os.path.isfile(path):
        return {}
    try:
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f)
    except (ValueError, OSError) as e:
        logger.error("%s is unreadable: %s", os.path.basename(path), e)
        if for_update:
            raise HTTPException(500, f"{os.path.basename(path)} is unreadable; nothing was changed") from e
        return {}


def _save_json_store(path: str, data: dict) -> None:
    """Atomic: a crash half way keeps the old file."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    _write_instruction_doc(path, json.dumps(data, indent=2))


def _load_app_mcp(for_update: bool = False) -> dict:
    return _load_json_store(APP_MCP_FILE, for_update)


def _save_app_mcp(data: dict):
    _save_json_store(APP_MCP_FILE, data)


def _get_app_mcp_servers(app_id: int) -> list:
    """Get MCP server names configured for an app."""
    return _load_app_mcp().get(str(app_id), [])


@app.get("/api/apps/{app_id}/mcp")
def get_app_mcp(app_id: int):
    """Get MCP servers configured for this app."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    return {"app_id": app_id, "mcp_servers": _get_app_mcp_servers(app_id)}


class AppMcpUpdate(BaseModel):
    mcp_servers: list


@app.put("/api/apps/{app_id}/mcp")
def set_app_mcp(app_id: int, body: AppMcpUpdate):
    """Set MCP servers for this app. All scripts/tasks will use these."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    data = _load_app_mcp(for_update=True)
    data[str(app_id)] = body.mcp_servers
    _save_app_mcp(data)

    # Generate mcp_config.json for this app
    if body.mcp_servers:
        mcp_data = _build_mcp_config_file(body.mcp_servers)
        if mcp_data["mcpServers"]:
            mcp_file = os.path.join(a.project_path, "mcp_config.json")
            os.makedirs(os.path.dirname(mcp_file), exist_ok=True)
            with open(mcp_file, "w", encoding="utf-8") as f:
                json.dump(mcp_data, f, indent=2)
            db().update_app(app_id, mcp_config_path=mcp_file)
    else:
        # Clear mcp_config if no servers selected
        mcp_file = os.path.join(a.project_path, "mcp_config.json")
        if os.path.isfile(mcp_file):
            os.remove(mcp_file)
        db().update_app(app_id, mcp_config_path="")

    # Regenerate automation script if exists
    configs = _load_automation_configs()
    key = str(app_id)
    if key in configs:
        configs[key]["mcp_servers"] = body.mcp_servers
        _save_automation_configs(configs)
        # Refetch app to get updated mcp_config_path
        a = db().get_app(app_id)
        script = _generate_auto_build_script(a, configs[key])
        script_path = os.path.join(AUTOMATIONS_DIR, f"{a.slug}_auto.sh")
        with open(script_path, "w", newline="\n", encoding="utf-8") as f:
            f.write(script)

    return {"ok": True}

@app.post("/api/apps/scan")
def scan_projects():
    """Scan projects_root for existing projects and register them."""
    detector = AppDetector()
    s = get_settings()
    projects_root = s.get("projects_root", os.path.join(str(Path.home()), "Projects"))

    if not os.path.isdir(projects_root):
        return {"ok": False, "error": f"Projects root not found: {projects_root}", "found": 0, "imported": 0}

    found = 0
    imported = 0
    skipped = []
    results = []
    retyped = []

    for entry in sorted(os.listdir(projects_root)):
        project_path = os.path.join(projects_root, entry)
        if not os.path.isdir(project_path):
            continue
        # Skip hidden/system folders
        if entry.startswith(".") or entry.startswith("_"):
            continue

        found += 1
        slug = detector.generate_slug(entry)

        # Already registered — don't re-import, but do refresh the engine so a
        # project ported to another engine stops reporting the old one.
        existing = db().get_app_by_slug(slug)
        if existing:
            detected = _detect_engine(existing)
            if detected and detected != existing.app_type:
                db().update_app(existing.id, app_type=detected)
                retyped.append({"id": existing.id, "name": entry,
                                "from": existing.app_type, "to": detected})
            skipped.append(entry)
            continue

        # Detect project type (also check subfolders for monorepos)
        info = detector.detect(project_path)
        if info["app_type"] == "custom":
            # Check subfolders for known project types
            type_markers = {
                os.path.join("ProjectSettings", "ProjectVersion.txt"): "unity",
                "pubspec.yaml": "flutter",
                "project.godot": "godot",
                "package.json": "react_native",
                "pyproject.toml": "python",
                "requirements.txt": "python",
            }
            extra_markers = ["Cargo.toml", "main.py", "setup_wizard.py"]

            # First check root for python markers
            for marker, mtype in type_markers.items():
                if os.path.isfile(os.path.join(project_path, marker)):
                    if mtype == "python" or info["app_type"] == "custom":
                        info["app_type"] = mtype
                    break

            # If still custom, check one level deep
            if info["app_type"] == "custom":
                for sub in os.listdir(project_path):
                    sub_path = os.path.join(project_path, sub)
                    if not os.path.isdir(sub_path) or sub.startswith("."):
                        continue
                    for marker, mtype in type_markers.items():
                        if os.path.isfile(os.path.join(sub_path, marker)):
                            info["app_type"] = mtype
                            break
                    if info["app_type"] != "custom":
                        break

            # If still custom, check if it has any code at all
            if info["app_type"] == "custom":
                has_code = any(
                    os.path.isfile(os.path.join(project_path, f))
                    for f in extra_markers
                )
                if not has_code:
                    has_code = any(
                        os.path.isfile(os.path.join(project_path, sub, f))
                        for sub in os.listdir(project_path)
                        if os.path.isdir(os.path.join(project_path, sub)) and not sub.startswith(".")
                        for f in extra_markers
                    )
                if not has_code:
                    skipped.append(entry)
                    continue

        # If no package name found, check subfolders
        if not info.get("package_name") and info["app_type"] in ("flutter", "react_native"):
            for sub in os.listdir(project_path):
                sub_path = os.path.join(project_path, sub)
                if os.path.isdir(sub_path) and not sub.startswith("."):
                    sub_info = detector.detect(sub_path)
                    if sub_info.get("package_name"):
                        info["package_name"] = sub_info["package_name"]
                        if not info.get("version") and sub_info.get("version"):
                            info["version"] = sub_info["version"]
                        break

        # Register in DB
        app_id = db().create_app(
            name=entry,
            slug=slug,
            project_path=project_path,
            app_type=info["app_type"],
            current_version=info.get("version", ""),
            package_name=info.get("package_name", ""),
            status="idle",
            publish_status="development",
        )
        imported += 1
        results.append({
            "id": app_id,
            "name": entry,
            "type": info["app_type"],
            "version": info.get("version", ""),
            "package": info.get("package_name", ""),
        })

    return {
        "ok": True,
        "found": found,
        "imported": imported,
        "skipped": len(skipped),
        "retyped": retyped,
        "apps": results,
    }


@app.post("/api/apps")
def create_new_app(body: AppCreate, request: Request):
    """Create a new app: makes folder, tasklist.json, and DB entry.

    The app is owned by its creator and lives under the creator's projects
    root (members: users.projects_root; admin: settings projects_root)."""
    import re
    user = _current_user(request)
    slug = re.sub(r'[^a-z0-9]+', '-', body.name.lower()).strip('-')
    # Project path: {projects_root}\{Name with spaces}
    folder_name = body.name.strip()
    projects_root = users_core.projects_root_for(user, get_settings())
    if not projects_root:
        raise HTTPException(400, "No projects root is set for your user; ask the admin")
    project_path = f"{projects_root}/{folder_name}"
    if not user.is_admin and not users_core.path_within(projects_root, project_path):
        raise HTTPException(400, "App name must make a folder inside your projects root")
    # normpath, not a hard "/"->"\\" swap: on macOS the swap made a folder
    # literally named "\Users\..." in the working directory.
    project_path_win = os.path.normpath(project_path)

    # Check if already exists in DB
    existing = db().get_app_by_slug(slug)
    if existing:
        raise HTTPException(400, f"App '{body.name}' already exists (id={existing.id})")

    # Create project folder
    os.makedirs(project_path_win, exist_ok=True)

    # Create tasklist.json with a welcome task
    tasklist_path = os.path.join(project_path_win, "tasklist.json")
    if not os.path.isfile(tasklist_path):
        with open(tasklist_path, "w", encoding="utf-8") as f:
            json.dump({"tasks": [
                {
                    "id": 1,
                    "title": f"Initialize {body.name} project structure",
                    "description": f"Set up the {body.app_type} project structure. Read gdd.md if it exists for design guidance. Create the core directory structure: screens/scenes, scripts/lib, assets (sprites, audio, data), and a config/ folder for data-driven values. If gdd.md exists, create initial data files (e.g., config.json) for any economy values mentioned in the GDD.",
                    "type": "feature",
                    "priority": "urgent",
                    "status": "pending",
                    "source": "auto",
                    "response": "",
                    "created_at": datetime.now().isoformat(),
                },
                {
                    "id": 2,
                    "title": f"Create GDD for {body.name} if missing",
                    "description": f"If gdd.md does not exist, create one following the 8-section standard: 1. Overview, 2. Player Fantasy/User Value, 3. Core Loop, 4. Detailed Mechanics, 5. Formulas & Data, 6. Edge Cases, 7. Dependencies, 8. Monetization & Retention. Base it on the project name and app type ({body.app_type}). If gdd.md already exists, verify it has all 8 sections and add any missing ones with [SUGGESTED] defaults.",
                    "type": "feature",
                    "priority": "urgent",
                    "status": "pending",
                    "source": "auto",
                    "response": "",
                    "created_at": datetime.now().isoformat(),
                },
            ]}, f, indent=2)

    # Create CLAUDE.md with base conventions
    claude_md_path = os.path.join(project_path_win, "CLAUDE.md")
    if not os.path.isfile(claude_md_path):
        is_godot = body.app_type == "godot"
        is_flutter = body.app_type == "flutter"
        is_phaser = body.app_type == "phaser"
        lines = [f"# {body.name}\n"]
        lines.append("## Conventions\n")
        lines.append("### Global Rules\n")
        lines.append("- Prices must ALWAYS be dynamically loaded. NEVER hardcode prices.\n")
        lines.append("- All apps are for mobile phones. Design, test, and optimize for mobile. Touch-friendly UI, responsive layouts, portrait mode unless specified otherwise.\n")
        lines.append("- Always account for Android system navigation bar. Use SafeArea/padding.bottom to prevent UI from being hidden behind the system nav bar.\n")
        _keys = get_settings().get("keys_dir", "")
        if _keys:
            lines.append(f"- All signing keys are in `{_keys}/` with master reference at `{_keys}/ALL_KEYS_MASTER.txt`.\n")
        lines.append("\n### NEVER Use Placeholders\n")
        lines.append("- NEVER use placeholder art, placeholder images, placeholder icons, colored rectangles, or TODO comments for visual assets\n")
        lines.append("- If a task needs an image, icon, sprite, background, or any visual asset — GENERATE IT:\n")
        lines.append("  - Use PixelLab MCP tools if available (create_character, topdown_tilesets, tiles_pro, create_map_object, etc.)\n")
        _td = get_settings().get("tools_dir", "")
        if _td:
            lines.append(f"  - Use Python scripts in `{_td}/pixellab/`: pixellab_generate_image.py, pixellab_generate_background.py, pixellab_generate_ui.py\n")
            lines.append(f"  - Grok image/video tools live in `{_td}/grok/`; pad_image + video_to_frames in `{_td}/media/`\n")
        lines.append("- If you cannot generate the asset (no credits, rate limited, tool error), mark the task as \"failed\" — do NOT substitute a placeholder\n")
        lines.append("- This rule applies to ALL assets: icons, sprites, backgrounds, UI elements, buttons, textures, tiles\n")
        lines.append("- NEVER use animation fallbacks (static sprites, single-frame \"animations\", or skipping animations). If a task needs an animation, GENERATE IT using PixelLab MCP (animate_character) or SDK tools. If generation fails, mark the task as \"failed\".\n")
        lines.append("\n### Game Studio Design Standards\n")
        lines.append("- **Player Experience First**: Think like a player, not a developer. Every change should make the experience better.\n")
        lines.append("- **Feedback on Every Action**: Buttons need click sounds + scale tweens. Rewards need chimes + particles. Errors need visual indicators.\n")
        lines.append("- **Data-Driven Values**: Economy values (prices, rewards, XP, timers) MUST come from config/JSON files, never hardcoded in scripts.\n")
        lines.append("- **Empty States**: Never show a blank screen. Empty inventories say 'No items yet!', empty lists show helpful guidance.\n")
        lines.append("- **Error Recovery**: User-friendly error messages, automatic retry for network failures, graceful degradation.\n")
        lines.append("- **Single Responsibility**: One script = one system. Scripts over 500 lines should be split.\n")
        lines.append("- **Architecture**: Data flows DOWN (parent to child), events flow UP (signals/callbacks). No circular dependencies.\n")
        lines.append("- **GDD Compliance**: Always check gdd.md before implementing features. Follow the spec. Note assumptions in task response.\n")
        if is_flutter:
            lines.append("\n### Flutter\n")
            lines.append(f"- Flutter path: `{_get_tool_paths()['flutter_path']}`\n")
            lines.append("- Always run `flutter analyze` after changes.\n")
            lines.append("- Use test ads during development, production ads only in release.\n")
            lines.append("\n### Testing\n")
            lines.append("- When a test task is assigned, build debug APK, install on emulator via mobile MCP, and test all screens and core gameplay.\n")
            lines.append("- For each problem found (crash, layout issue, missing element, broken navigation, off-screen content), create a separate new task in tasklist.json with a clear description.\n")
            lines.append("- If everything works fine, report \"All tests passed\" with no new tasks created.\n")
            lines.append("- IGNORE on emulator: dynamic price loading, Google Play Billing, Google sign-in, cloud save, IAP functionality. These only work on real devices.\n")
        if is_godot:
            lines.append("\n### Godot\n")
            lines.append(f"- Godot path: `{_get_tool_paths()['godot_path']}`\n")
            lines.append("- Never use `:=` inferred typing in GDScript lambdas (Godot 4.6.1 parser bug).\n")
            lines.append("- CRITICAL: When using MOUSE_FILTER_STOP on overlay/popup Controls, NEVER rely on _unhandled_input() for tap detection. Instead connect gui_input signal on the Control itself.\n")
            lines.append("- All games must have a bottom navigation bar for screen navigation (e.g., Home, Play, Shop, Settings). Never rely on only back buttons or menu buttons in headers.\n")
            lines.append("- CRITICAL: GDScript JSON.parse() converts all dictionary int keys to strings. When saving/loading dictionaries with int keys, always use str() keys for storage and check both int and str(int) when reading. Example: `dict.get(key, dict.get(str(key), default))`\n")
            lines.append("- **PixelLab MCP available** — use appropriate tools: `topdown_tilesets`, `sidescroller_tilesets`, `isometric_tiles`, `tiles_pro` for terrain; `create_character` for sprites; `animate_character` for animations. Choose based on game perspective.\n")
            lines.append("- **ElevenLabs MCP available** — use for sound effects and music.\n")
            lines.append("- **Meshy AI MCP available** — use for 3D model generation: `create_text_to_3d_task`, `create_image_to_3d_task`, `create_text_to_texture_task`, `create_remesh_task`, `create_rigging_task`, `create_animation_task`. Stream/retrieve results with corresponding stream/retrieve tools.\n")
            _tools_dir = get_settings().get("tools_dir", "")
            if _tools_dir:
                _pl = f"{_tools_dir}/pixellab"
                lines.append("\n### PixelLab Python SDK & Tools\n")
                lines.append(f"- Ready-to-use scripts at `{_pl}/` — use these for direct SDK/API access beyond MCP:\n")
                lines.append(f"  - `pixellab_generate_image.py` — text-to-pixel-art (Pixflux). Usage: `python \"{_pl}/pixellab_generate_image.py\" -d \"description\" -W 64 -H 64 --no-background -o sprite.png`\n")
                lines.append(f"  - `pixellab_generate_ui.py` — generate UI elements (health bars, buttons, menus). Usage: `python \"{_pl}/pixellab_generate_ui.py\" -d \"description\" -W 64 -H 32 -o button.png`\n")
                lines.append(f"  - `pixellab_image_to_pixelart.py` — convert any image to pixel art. Usage: `python \"{_pl}/pixellab_image_to_pixelart.py\" -i photo.png -o pixel.png -W 64 -H 64`\n")
                lines.append(f"  - `pixellab_edit_image.py` — inpaint/edit existing sprites with mask. Usage: `python \"{_pl}/pixellab_edit_image.py\" -i sprite.png -m mask.png -d \"edit description\" -o edited.png`\n")
                lines.append(f"  - `pixellab_generate_background.py` — generate full game backgrounds (up to 400x400). Presets: `topdown`, `sidescroller`, `parallax` (3 layers), `menu`, `battle`, `isometric`. Usage: `python \"{_pl}/pixellab_generate_background.py\" -d \"scene description\" --preset topdown -o bg.png`\n")
            lines.append("  - `pixellab_balance.py` — check PixelLab credit balance\n")
            lines.append("- Shared client: `from pixellab_client import get_client, api_post` (auto-reads API key)\n")
            lines.append("- SDK supports v1 (pixflux, bitforge, rotate, inpaint, animate) and v2 API (UI elements, image-to-pixelart, pro inpainting, map generation)\n")
            lines.append("\n### Testing\n")
            lines.append("- When a test task is assigned, build debug APK, install on emulator via mobile MCP, and test all screens and core gameplay.\n")
            lines.append("- For each problem found (crash, layout issue, missing element, broken navigation, off-screen content), create a separate new task in tasklist.json with a clear description.\n")
            lines.append("- If everything works fine, report \"All tests passed\" with no new tasks created.\n")
            lines.append("- IGNORE on emulator: dynamic price loading, Google Play Billing, Google sign-in, cloud save, IAP functionality. These only work on real devices.\n")
        if is_phaser:
            lines.append("\n### Phaser 3 + TypeScript + Vite + Capacitor\n")
            lines.append("- Engine: **Phaser 3** (2D game framework) with **TypeScript** (strict mode) and **Vite** (build tool).\n")
            lines.append("- Mobile wrapper: **Capacitor** produces a signed Android AAB from the web build. Output path: `android/app/build/outputs/bundle/release/app-release.aab`.\n")
            lines.append("- Signing: keystore + passwords are wired into `capacitor.config.ts` at scaffold time. That file is gitignored — contains secrets.\n")
            lines.append("- **NEVER use setTimeout / setInterval** for game logic. Use `this.time.delayedCall()` and `this.time.addEvent()` — they are scene-scoped and auto-torn-down on scene shutdown.\n")
            lines.append("- **NEVER use raw tweens outside scenes.** Use `this.tweens.add()` — auto-killed on scene shutdown.\n")
            lines.append("- **Object pooling is mandatory** for projectiles, particles, enemies spawned at runtime. Use `Phaser.GameObjects.Group` or a simple typed array pool. Never allocate mid-gameplay.\n")
            lines.append("- **Scene lifecycle:** every Scene MUST register cleanup via `this.events.once('shutdown', cleanup, this)`. Release pools, websockets, custom timers, audio refs. Phaser handles its own display objects.\n")
            lines.append("- **Assets via TextureManager:** `this.load.image(key, path)` in `preload()`, reference by key. Never keep raw Image refs in long-lived state.\n")
            lines.append("- **TypeScript is strict**: no `any`, no unused locals/params (tsconfig enforces this). Fix the warning — don't suppress it.\n")
            lines.append("- **Portrait mobile first**: game width 400, height 700 in `main.ts`. Use `Phaser.Scale.FIT` + `CENTER_BOTH`.\n")
            lines.append("- **Input**: use `pointerdown` / `pointermove` on the scene input — works for both touch and mouse.\n")
            lines.append("\n### Phaser Build Commands\n")
            lines.append("- Dev server: `npm run dev` (opens on http://localhost:5173/)\n")
            lines.append("- Type check + prod build: `npm run build` (outputs to `dist/`)\n")
            lines.append("- First-time Android setup: `npx cap add android` (creates `android/` folder — only needed once)\n")
            lines.append("- Sync web build into Android: `npm run cap:sync`\n")
            lines.append("- Build AAB for Play Store: `npm run android:aab`\n")
            lines.append("- Open Android Studio for debugging: `npm run cap:open`\n")
            lines.append("\n### Testing (Phaser)\n")
            lines.append("- Test in browser first via `npm run dev` — fastest iteration loop.\n")
            lines.append("- For device testing, build debug APK (`npm run android:apk`), install via mobile MCP.\n")
            lines.append("- For each problem found (crash, layout issue, missing element, broken navigation, off-screen content), create a separate new task in tasklist.json.\n")
        with open(claude_md_path, "w", encoding="utf-8") as f:
            f.writelines(lines)

    # Generate package name from developer identity
    s = get_settings()
    import re as _re
    dev_name = _re.sub(r'[^a-z0-9]', '', s.get("developer_name", "").lower())
    clean_slug = _re.sub(r'[^a-z0-9]', '', slug.lower())
    package_name = f"com.{dev_name}.{clean_slug}" if dev_name else ""

    # Auto-generate signing keystore for Android apps
    keystore_path = ""
    key_alias = ""
    key_password = ""
    if body.app_type in ("flutter", "godot", "unity", "phaser") and package_name:
        keys_dir = s.get("keys_dir", "")
        if not keys_dir:
            keys_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "keys")
        os.makedirs(keys_dir, exist_ok=True)

        keystore_name = f"{slug}-upload.jks"
        keystore_path = os.path.join(keys_dir, keystore_name)
        key_alias = clean_slug
        key_password = secrets.token_urlsafe(16)

        if not os.path.isfile(keystore_path):
            try:
                keytool_cmd = [
                    "keytool", "-genkeypair",
                    "-v",
                    "-keystore", keystore_path,
                    "-keyalg", "RSA",
                    "-keysize", "2048",
                    "-validity", "18250",  # 50 years
                    "-alias", key_alias,
                    "-storepass", key_password,
                    "-keypass", key_password,
                    "-dname", f"CN={body.name}, O={dev_name or 'Developer'}, C=US",
                ]
                subprocess.run(
                    keytool_cmd, capture_output=True, text=True, timeout=30,
                    creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
                )

                # Save key.properties in the project (for Flutter)
                if body.app_type == "flutter":
                    key_props_dir = os.path.join(project_path_win, "android")
                    os.makedirs(key_props_dir, exist_ok=True)
                    key_props_path = os.path.join(key_props_dir, "key.properties")
                    with open(key_props_path, "w", encoding="utf-8") as f:
                        f.write(f"storePassword={key_password}\n")
                        f.write(f"keyPassword={key_password}\n")
                        f.write(f"keyAlias={key_alias}\n")
                        f.write(f"storeFile={keystore_path.replace(os.sep, '/')}\n")

                # Save key info to txt for reference
                key_info_path = os.path.join(keys_dir, f"{slug}-keyinfo.txt")
                with open(key_info_path, "w", encoding="utf-8") as f:
                    f.write(f"App: {body.name}\n")
                    f.write(f"Package: {package_name}\n")
                    f.write(f"Keystore: {keystore_path}\n")
                    f.write(f"Alias: {key_alias}\n")
                    f.write(f"Password: {key_password}\n")
                    f.write(f"Validity: 50 years\n")
                    f.write(f"Created: {datetime.now().isoformat()}\n")

                print(f"[AutoGameBuilder] Generated keystore: {keystore_path}")
            except Exception as e:
                print(f"[AutoGameBuilder] Keystore generation failed: {e}")

    # Scaffold Phaser project template files
    if body.app_type == "phaser":
        try:
            from core.phaser_scaffold import scaffold_phaser_project
            keystore_exists = bool(keystore_path) and os.path.isfile(keystore_path)
            scaffold_phaser_project(
                project_path=project_path_win,
                slug=slug,
                app_name=body.name,
                package_name=package_name,
                keystore_path=keystore_path if keystore_exists else None,
                key_alias=key_alias if keystore_exists else None,
                key_password=key_password if keystore_exists else None,
            )
            print(f"[AutoGameBuilder] Scaffolded Phaser project at: {project_path_win}")
        except Exception as e:
            print(f"[AutoGameBuilder] Phaser scaffold failed: {e}")

    # Create DB entry
    app_id = db().create_app(
        name=body.name,
        slug=slug,
        project_path=project_path,
        app_type=body.app_type,
        current_version="0.0.1",
        package_name=package_name,
        status="idle",
        publish_status="development",
        fix_strategy=body.fix_strategy,
        owner_user_id=user.id,
    )

    return {
        "id": app_id,
        "slug": slug,
        "project_path": project_path_win,
        "package_name": package_name,
        "keystore_path": keystore_path,
        "ok": True,
    }


def _resolve_flutter_root(project_path: str) -> str:
    """Find the directory containing pubspec.yaml, checking subdirectories if needed."""
    if os.path.isfile(os.path.join(project_path, "pubspec.yaml")):
        return project_path
    for subdir in ("app", "src", "client", "frontend", "mobile"):
        candidate = os.path.join(project_path, subdir)
        if os.path.isfile(os.path.join(candidate, "pubspec.yaml")):
            return candidate
    return project_path


def _read_project_version(a) -> str:
    """Read the actual version from project files (pubspec.yaml, export_presets.cfg,
    ProjectSettings.asset or package.json, depending on the engine)."""
    import re as _re
    try:
        if a.app_type == "flutter":
            flutter_root = _resolve_flutter_root(a.project_path)
            pubspec = os.path.join(flutter_root, "pubspec.yaml")
            if os.path.isfile(pubspec):
                with open(pubspec, "r", encoding="utf-8") as f:
                    content = f.read()
                match = _re.search(r"version:\s*(\d+\.\d+\.\d+\+\d+)", content)
                if match:
                    return match.group(1)
        elif a.app_type == "godot":
            cfg = os.path.join(a.project_path, "export_presets.cfg")
            if os.path.isfile(cfg):
                with open(cfg, "r", encoding="utf-8") as f:
                    content = f.read()
                name_match = _re.search(r'version/name="([^"]+)"', content)
                code_match = _re.search(r'version/code=(\d+)', content)
                if name_match and code_match:
                    return f"{name_match.group(1)}+{code_match.group(1)}"
                elif name_match:
                    return name_match.group(1)
        elif a.app_type == "unity":
            # Unity splits the display version (bundleVersion) from the integer
            # Play orders uploads by (AndroidBundleVersionCode).
            settings_asset = os.path.join(a.project_path, "ProjectSettings", "ProjectSettings.asset")
            if os.path.isfile(settings_asset):
                with open(settings_asset, "r", encoding="utf-8", errors="replace") as f:
                    content = f.read()
                name_match = _re.search(r"^\s*bundleVersion:\s*(\S+)\s*$", content, _re.MULTILINE)
                code_match = _re.search(r"^\s*AndroidBundleVersionCode:\s*(\d+)\s*$", content, _re.MULTILINE)
                if name_match and code_match:
                    return f"{name_match.group(1)}+{code_match.group(1)}"
                elif name_match:
                    return name_match.group(1)
        elif a.app_type == "phaser":
            pkg_json = os.path.join(a.project_path, "package.json")
            if os.path.isfile(pkg_json):
                with open(pkg_json, "r", encoding="utf-8") as f:
                    content = f.read()
                name_match = _re.search(r'"version":\s*"(\d+\.\d+\.\d+)"', content)
                # Pair with Android versionCode if available, for parity with flutter/godot format
                gradle = os.path.join(a.project_path, "android", "app", "build.gradle")
                code_match = None
                if os.path.isfile(gradle):
                    with open(gradle, "r", encoding="utf-8") as f:
                        gc = f.read()
                    code_match = _re.search(r'versionCode\s+(\d+)', gc)
                if name_match and code_match:
                    return f"{name_match.group(1)}+{code_match.group(1)}"
                elif name_match:
                    return name_match.group(1)
    except Exception as e:
        logger.debug("Failed to read project version: %s", e)
    return ""


def _compute_task_status(a) -> dict:
    """Aggregate tasklist.json counts. Safe to call during _app_dict — returns zeros on any error."""
    try:
        tasks = _load_tasklist(a)
    except Exception as e:
        logger.debug("task status load failed for app %s: %s", a.id, e)
        return {"total": 0, "completed": 0, "built": 0, "divided": 0,
                "pending": 0, "in_progress": 0, "failed": 0,
                "urgent": 0, "blocked": 0}
    tasks = [t for t in tasks if isinstance(t, dict)]
    open_statuses = ("pending", "in_progress", "partial")
    return {
        "total": len(tasks),
        "completed": sum(1 for t in tasks if t.get("status") == "completed"),
        "built": sum(1 for t in tasks if t.get("status") == "built"),
        "divided": sum(1 for t in tasks if t.get("status") == "divided"),
        "pending": sum(1 for t in tasks if t.get("status") == "pending"),
        "in_progress": sum(1 for t in tasks if t.get("status") in ("in_progress", "partial")),
        "failed": sum(1 for t in tasks if t.get("status") == "failed"),
        # Needs-attention signals surfaced on dashboard cards: open urgent
        # tasks and pending tasks waiting on an unfinished dependency.
        "urgent": sum(1 for t in tasks
                      if t.get("status") in open_statuses and t.get("priority") == "urgent"),
        "blocked": sum(1 for t in tasks
                       if t.get("status") == "pending" and _unmet_dependencies(t, tasks)),
    }


def _last_build_status(app_id: int) -> str:
    """Status of the most recent build row for an app ('' when none)."""
    try:
        builds = db().get_builds(app_id=app_id, limit=1)
    except Exception as e:
        logger.debug("last build lookup failed for app %s: %s", app_id, e)
        return ""
    return builds[0].status if builds else ""


def _app_dict(a, issue_counts: dict | None = None, include_task_status: bool = True) -> dict:
    # Prefer the on-disk version (source of truth) but never write it back
    # to the DB here — _app_dict is a read-only serialiser called on every
    # sync / event.  Letting transient disk states (mid-build files, I/O
    # hiccups) update the DB created stale-version ghosts that re-appeared
    # whenever the next disk read failed and fell back to the DB value.
    # DB version is only updated deliberately by the build/deploy engine.
    real_version = _read_project_version(a)
    version = real_version if real_version else a.current_version
    open_issues = issue_counts.get(a.id, 0) if issue_counts is not None else db().count_issues(a.id, status="open")
    icon_path = _icon_path_for_client(a)
    result = {
        "id": a.id, "name": a.name, "slug": a.slug,
        "project_path": a.project_path, "app_type": a.app_type,
        "current_version": version, "package_name": a.package_name,
        "status": a.status, "publish_status": a.publish_status,
        "fix_strategy": a.fix_strategy, "notes": a.notes,
        "group_name": a.group_name, "icon_path": icon_path,
        "last_build_at": a.last_build_at, "last_fix_at": a.last_fix_at,
        "automation_script_path": a.automation_script_path,
        "github_url": a.github_url, "play_store_url": a.play_store_url,
        "website_url": a.website_url, "console_url": a.console_url,
        "last_upload_track": a.last_upload_track,
        "last_upload_at": a.last_upload_at,
        "last_ios_upload_track": a.last_ios_upload_track,
        "last_ios_upload_at": a.last_ios_upload_at,
        "last_ios_build_status": a.last_ios_build_status,
        "apple_app_id": a.apple_app_id,
        "app_store_url": a.app_store_url,
        "owner_user_id": a.owner_user_id,
        "play_account": a.play_account or "",
        "created_at": a.created_at, "updated_at": a.updated_at,
        "open_issues": open_issues,
        "last_build_status": _last_build_status(a.id),
        # Last known Google Play / App Store status (see core/store_status.py).
        "store_status": store_status_core.load(db(), a.id),
    }
    if include_task_status:
        result["task_status"] = _compute_task_status(a)
    return result


# ── App Icon ──────────────────────────────────────────────────

# Common icon file locations per app type, ordered by preference.
# Only raster formats Flutter's Image.network can decode (PNG/JPG) — SVG and
# ICO are skipped because the mobile client can't render them and would just
# show a broken-image fallback. The client falls back to a letter avatar when
# nothing here matches, so this list can afford to be aggressive.
_ICON_CANDIDATES_COMMON: tuple[str, ...] = (
    "icon.png", "icon.jpg", "icon.jpeg",
    "app_icon.png", "app_icon.jpg",
    "assets/icon.png", "assets/icon.jpg", "assets/icon.jpeg",
    "assets/icon_512.png", "assets/icon_1024.png", "assets/icon_256.png", "assets/icon_192.png",
    "assets/app_icon.png", "assets/app_icon.jpg",
    "assets/images/icon.png", "assets/images/icon.jpg",
    "assets/images/app_icon.png", "assets/images/app_icon.jpg",
    "assets/icons/icon.png", "assets/icons/icon.jpg",
    "assets/icons/icon_main_192.png", "assets/icons/icon_foreground_432.png",
    "assets/logo.png", "assets/images/logo.png",
    "icon_256.png", "icon_512.png", "ic_launcher_512.png", "ic_launcher.png",
)
_ICON_CANDIDATES_BY_TYPE: dict[str, tuple[str, ...]] = {
    "flutter": (
        "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png",
        "android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png",
        "android/app/src/main/res/mipmap-xhdpi/ic_launcher.png",
        "android/app/src/main/res/mipmap-hdpi/ic_launcher.png",
        # Monorepo layouts where the Flutter project lives under `app/`.
        "app/android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png",
        "app/android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png",
        "app/android/app/src/main/res/mipmap-xhdpi/ic_launcher.png",
        "app/android/app/src/main/res/mipmap-hdpi/ic_launcher.png",
        "ios/Runner/Assets.xcassets/AppIcon.appiconset/Icon-App-1024x1024@1x.png",
        *_ICON_CANDIDATES_COMMON,
        "web/icons/Icon-512.png", "web/icons/Icon-192.png", "web/favicon.png",
    ),
    "godot": (
        *_ICON_CANDIDATES_COMMON,
        # Non-standard but observed in real projects.
        "assets/images/ui/icon.png", "assets/images/ui/icon.jpg",
    ),
    # Unity references its launcher icon by GUID inside ProjectSettings.asset,
    # so there is no canonical path to read — probe the conventional art dirs.
    "unity": (
        "Assets/icon.png", "Assets/icon.jpg",
        "Assets/app_icon.png", "Assets/app_icon.jpg",
        "Assets/Art/icon.png", "Assets/Art/app_icon.png",
        "Assets/Art/UI/icon.png", "Assets/Art/UI/app_icon.png",
        "Assets/Resources/icon.png", "Assets/Textures/icon.png",
        *_ICON_CANDIDATES_COMMON,
    ),
    "phaser": (
        "public/icon.png", "public/favicon.png", "public/logo.png",
        # Capacitor-wrapped phaser projects ship an Android project with the
        # real launcher icon under android/app/src/main/res/.
        "android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png",
        "android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png",
        "android/app/src/main/res/mipmap-xhdpi/ic_launcher.png",
        "android/app/src/main/res/mipmap-hdpi/ic_launcher.png",
        *_ICON_CANDIDATES_COMMON,
    ),
    "web": (
        "public/icon.png", "public/favicon.png", "public/logo.png",
        *_ICON_CANDIDATES_COMMON,
    ),
    "python": _ICON_CANDIDATES_COMMON,
}
_ICON_CANDIDATES_DEFAULT: tuple[str, ...] = _ICON_CANDIDATES_COMMON
_RENDERABLE_EXTS = (".png", ".jpg", ".jpeg")


def _unity_icon_from_settings(project_path: str) -> str | None:
    """The icon a Unity project actually ships, found through its GUID.

    Unity stores launcher icons as texture GUIDs in ProjectSettings.asset:

        m_BuildTargetPlatformIcons:
        - m_BuildTarget: Android
          m_Icons:
          - m_Textures:
            - {fileID: 2800000, guid: 6f3c1a..., type: 3}

    The GUID maps to a file via the `.meta` beside it, so resolving it means
    scanning Assets/ for the meta that declares that guid. That is the only way
    to know what the app's icon IS - guessing filenames finds an icon only in
    projects that happened to use the name being guessed.

    Returns None when the project genuinely has no icon set, which is worth
    knowing: it means the built app carries Unity's default logo.
    """
    settings = os.path.join(project_path, "ProjectSettings", "ProjectSettings.asset")
    if not os.path.isfile(settings):
        return None

    try:
        with open(settings, "r", encoding="utf-8", errors="replace") as f:
            content = f.read()
    except OSError:
        return None

    # Icons are grouped per slot under `m_Textures:`, biggest slot first, and a
    # slot holds either one texture (legacy/round) or two (adaptive). Unity
    # writes an adaptive pair as [background, foreground] - so within a slot the
    # LAST entry is the artwork and the first is the plain colour behind it.
    # Reading them in file order hands back the gradient.
    single: list[str] = []      # legacy/round slots: one complete icon
    layered: list[str] = []     # adaptive slots: artwork with no background
    for block in re.finditer(r"m_Textures:\s*\n((?:\s*-\s*\{[^}]*\}\s*\n)+)", content):
        layers = re.findall(r"guid:\s*([0-9a-f]{32})", block.group(1))
        target = single if len(layers) == 1 else layered
        for guid in reversed(layers):
            if guid not in target:
                target.append(guid)

    # A complete icon beats an adaptive foreground, which on its own is a
    # cut-out on transparency - fine for a launcher that composites it over the
    # background layer, wrong for a list that simply draws it.
    guids: list[str] = single + [g for g in layered if g not in single]

    # Older projects (and other platforms) list icons outside those blocks.
    for match in re.finditer(r"guid:\s*([0-9a-f]{32})", content):
        if match.group(1) not in guids:
            guids.append(match.group(1))

    if not guids:
        return None

    assets = os.path.join(project_path, "Assets")
    if not os.path.isdir(assets):
        return None

    # One walk, checking every .meta against the whole guid set: a project can
    # hold tens of thousands of files and walking once per guid is what turns a
    # sync into a stall.
    wanted = set(guids)
    found: dict[str, str] = {}
    for root, dirs, files in os.walk(assets):
        # Nothing under these is ever an icon, and they are enormous.
        dirs[:] = [d for d in dirs if d not in ("Library", "Temp", "obj", "Logs")]
        for name in files:
            if not name.endswith(".meta"):
                continue
            asset = os.path.join(root, name[:-5])
            if not asset.lower().endswith(_RENDERABLE_EXTS):
                continue
            try:
                with open(os.path.join(root, name), "r", encoding="utf-8",
                          errors="replace") as f:
                    head = f.read(400)
            except OSError:
                continue
            m = re.search(r"guid:\s*([0-9a-f]{32})", head)
            if m and m.group(1) in wanted and os.path.isfile(asset):
                found[m.group(1)] = asset
        if len(found) == len(wanted):
            break

    # Return them in the order ProjectSettings listed them, so the largest
    # configured icon wins rather than whichever the walk reached first.
    for guid in guids:
        if guid in found:
            return found[guid]
    return None


def _icon_path_for_client(a) -> str:
    """The icon path the mobile client sees. The client caches icon bytes keyed by this string, so it
    carries the file's modification time: a new picture saved over the same file (a repurposed game, a
    redrawn icon) changes the key and the phone downloads it again instead of showing the old one."""
    icon = _resolve_app_icon(a)
    if not icon:
        return ""
    try:
        return f"{icon}?v={int(os.path.getmtime(icon))}"
    except OSError:
        return icon


def _godot_icon_from_presets(project_path: str) -> str | None:
    """The launcher icon a Godot project actually exports (export_presets.cfg), so a stale icon.png
    left at the project root is not shown instead of the real one."""
    cfg = os.path.join(project_path, "export_presets.cfg")
    if not os.path.isfile(cfg):
        return None
    try:
        text = open(cfg, encoding="utf-8", errors="replace").read()
    except OSError:
        return None
    for key in ("launcher_icons/main_192x192", "launcher_icons/adaptive_foreground_432x432"):
        m = re.search(rf'^{re.escape(key)}="res://([^"]+)"', text, re.M)
        if m:
            p = os.path.join(project_path, m.group(1))
            if os.path.isfile(p) and p.lower().endswith(_RENDERABLE_EXTS):
                return p
    return None


def _resolve_app_icon(a) -> str | None:
    """Return absolute path to the app's icon file, or None if none exists.

    Honors an explicitly configured ``icon_path`` first; otherwise probes a
    small list of conventional locations based on app type. Only raster
    formats (PNG/JPG) the mobile client can render are returned.
    """
    if not a.project_path:
        return None
    if a.icon_path:
        p = a.icon_path if os.path.isabs(a.icon_path) else os.path.join(a.project_path, a.icon_path)
        if os.path.isfile(p) and p.lower().endswith(_RENDERABLE_EXTS):
            return p
        return None
    if a.app_type == "godot":
        found = _godot_icon_from_presets(a.project_path)
        if found:
            return found
    # Unity: ask the project what its icon IS, rather than guessing names.
    if a.app_type == "unity":
        found = _unity_icon_from_settings(a.project_path)
        if found:
            return found

    candidates = _ICON_CANDIDATES_BY_TYPE.get(a.app_type, _ICON_CANDIDATES_DEFAULT)
    for rel in candidates:
        p = os.path.join(a.project_path, rel)
        if os.path.isfile(p) and p.lower().endswith(_RENDERABLE_EXTS):
            return p
    return None


@app.get("/api/apps/{app_id}/icon")
def get_app_icon(app_id: int):
    """Serve the app's icon image file."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    icon = _resolve_app_icon(a)
    if not icon:
        raise HTTPException(404, "No icon found for this app")
    return FileResponse(icon)


# ── Issues ────────────────────────────────────────────────────

@app.get("/api/issues")
def list_issues(
    request: Request,
    app_id: Optional[int] = None,
    status: Optional[str] = None,
    category: Optional[str] = None,
    priority: Optional[int] = None,
):
    issues = db().get_issues(app_id=app_id, status=status, category=category, priority=priority)
    owned = _owned_app_ids(request)
    if owned is not None:
        issues = [i for i in issues if i.app_id in owned]
    return [_issue_dict(i) for i in issues]

@app.post("/api/issues")
def create_issue(body: IssueCreate, request: Request):
    a = _require_own_app(request, body.app_id)
    issue_id = db().create_issue(**body.model_dump())

    # Auto-queue for fixing
    engine = autofix()
    engine.enqueue_issue(issue_id)
    if not engine.is_running:
        engine.start_processing()

    # For Deathpin: also write as directive so auto-builder picks it up
    if a.slug and "deathpin" in a.slug.lower():
        directive = {
            "message": f"[ISSUE #{issue_id}] {body.category.upper()}: {body.title}\n{body.description}",
            "priority": "urgent" if body.priority <= 2 else "normal",
            "target_app": "deathpin",
            "created_at": datetime.now().isoformat(),
            "read": False,
        }
        directives = []
        if os.path.isfile(DIRECTIVES_FILE):
            try:
                with open(DIRECTIVES_FILE, "r", encoding="utf-8") as f:
                    directives = json.load(f)
            except Exception as e:
                logger.debug("Failed to load directives: %s", e)
                directives = []
        directives.append(directive)
        with open(DIRECTIVES_FILE, "w", encoding="utf-8") as f:
            json.dump(directives, f, indent=2)

    return {"id": issue_id, "queued": True, "ok": True}

@app.get("/api/issues/{issue_id}")
def get_issue(issue_id: int):
    i = db().get_issue(issue_id)
    if not i:
        raise HTTPException(404, "Issue not found")
    return _issue_dict(i)

@app.patch("/api/issues/{issue_id}")
def update_issue(issue_id: int, body: IssueUpdate):
    i = db().get_issue(issue_id)
    if not i:
        raise HTTPException(404, "Issue not found")
    updates = {k: v for k, v in body.model_dump().items() if v is not None}
    if updates:
        db().update_issue(issue_id, **updates)
    return {"ok": True}

@app.delete("/api/issues/{issue_id}")
def delete_issue(issue_id: int):
    db().delete_issue(issue_id)
    return {"ok": True}

def _issue_dict(i) -> dict:
    return {
        "id": i.id, "app_id": i.app_id,
        "title": _repair_mojibake(i.title or ""),
        "description": _repair_mojibake(i.description or ""),
        "category": i.category,
        "priority": i.priority, "status": i.status,
        "source": i.source, "assigned_ai": i.assigned_ai,
        "fix_prompt": _repair_mojibake(i.fix_prompt or ""),
        "fix_result": _repair_mojibake(i.fix_result or ""),
        "created_at": i.created_at, "updated_at": i.updated_at,
    }


# ── Reports (in-game bug reports / suggestions) ─────────────
#
# Games POST to the shared `game-reports` Cloudflare Worker; this server polls
# it, stores each report + its screenshots locally, then DELETEs it from the
# worker (transient inbox). Reports start "open" and are closed from the app.

def _reports_config() -> Optional[dict]:
    s = get_settings()
    url = (s.get("reports_worker_url") or "").rstrip("/")
    key = s.get("reports_api_key") or ""
    if not url or not key:
        return None
    try:
        interval = int(s.get("reports_poll_seconds", 60) or 60)
    except (TypeError, ValueError):
        interval = 60
    return {"url": url, "key": key, "poll_seconds": max(15, interval)}


def _reports_http(url: str, key: str, method: str = "GET", timeout: int = 30):
    # A real User-Agent is required: Cloudflare's bot protection 403s the default
    # "Python-urllib/x.y" UA before the request ever reaches the worker.
    req = urllib.request.Request(
        url,
        headers={"X-API-Key": key, "User-Agent": "AutoGameBuilder-Reports/1.0"},
        method=method,
    )
    with urllib.request.urlopen(req, timeout=timeout) as resp:
        return resp.status, resp.read(), dict(resp.headers)


def _download_shot(base: str, key: str, report_id: str, idx: int, dest_dir: str) -> bool:
    try:
        status, data, headers = _reports_http(f"{base}/reports/{report_id}/shot/{idx}", key, timeout=30)
    except Exception as e:
        logger.debug("shot download failed %s/%s: %s", report_id, idx, e)
        return False
    if status != 200 or not data:
        return False
    ctype = (headers.get("Content-Type") or headers.get("content-type") or "image/jpeg").lower()
    ext = {"image/png": "png", "image/webp": "webp"}.get(ctype, "jpg")
    os.makedirs(dest_dir, exist_ok=True)
    with open(os.path.join(dest_dir, f"{idx}.{ext}"), "wb") as f:
        f.write(data)
    return True


def _delete_remote_report(base: str, key: str, report_id: str) -> bool:
    try:
        status, _, _ = _reports_http(f"{base}/reports/{report_id}", key, method="DELETE", timeout=20)
        return status == 200
    except Exception as e:
        logger.debug("remote report delete failed %s: %s", report_id, e)
        return False


def _pull_reports_once(db_inst: DBManager):
    cfg = _reports_config()
    if not cfg:
        return
    base, key = cfg["url"], cfg["key"]
    try:
        status, body, _ = _reports_http(f"{base}/reports?limit=50", key, timeout=20)
    except Exception as e:
        logger.debug("reports list failed: %s", e)
        return
    if status != 200:
        return
    try:
        payload = json.loads(body.decode("utf-8"))
    except Exception:
        return
    reports = payload.get("reports") or []
    if not reports:
        return
    # package -> app_id (include archived so a report is never orphaned by it)
    pkg_map = {a.package_name: a.id for a in db_inst.get_all_apps(include_archived=True) if a.package_name}
    for r in reports:
        rid = r.get("id")
        if not rid:
            continue
        if db_inst.report_exists(rid):
            # Stored on a prior run; ensure it's gone from the worker so it
            # stops being re-listed.
            _delete_remote_report(base, key, rid)
            continue
        shot_count = int(r.get("shot_count") or 0)
        saved = 0
        if shot_count:
            dest = os.path.join(REPORTS_DIR, rid)
            for idx in range(shot_count):
                if _download_shot(base, key, rid, idx, dest):
                    saved += 1
            if saved < shot_count:
                # A screenshot didn't come down — leave the report on the worker
                # and retry next cycle rather than storing a partial copy.
                continue
        meta = r.get("meta")
        try:
            meta_json = json.dumps(meta) if isinstance(meta, (dict, list)) else (meta if isinstance(meta, str) and meta else "{}")
        except (TypeError, ValueError):
            meta_json = "{}"
        db_inst.create_report(
            id=rid,
            app_id=pkg_map.get(r.get("package", "")),
            package=r.get("package", "") or "",
            category=r.get("category", "other") or "other",
            message=r.get("message", "") or "",
            app_version=r.get("app_version", "") or "",
            platform=r.get("platform", "") or "",
            install_id=r.get("install_id", "") or "",
            shot_count=saved,
            status="open",
            received_at=str(r.get("received_at", "") or ""),
            meta=meta_json,
        )
        _delete_remote_report(base, key, rid)


def _report_dict(r: dict) -> dict:
    return {
        "id": r.get("id"),
        "app_id": r.get("app_id"),
        "app_name": r.get("app_name") or "",
        "package": r.get("package") or "",
        "category": r.get("category") or "other",
        "message": _repair_mojibake(r.get("message") or ""),
        "app_version": r.get("app_version") or "",
        "platform": r.get("platform") or "",
        "install_id": r.get("install_id") or "",
        "shot_count": r.get("shot_count") or 0,
        "status": r.get("status") or "open",
        "received_at": r.get("received_at") or "",
        "pulled_at": r.get("pulled_at") or "",
        "closed_at": r.get("closed_at") or "",
        "meta": _parse_meta(r.get("meta")),
        # Optional reply address the player typed on the report form (it rides
        # in meta as `contact_email`); empty when they stayed anonymous.
        "contact_email": _report_contact_email(r.get("meta")),
    }


def _report_contact_email(meta) -> str:
    v = _parse_meta(meta).get("contact_email")
    v = v.strip() if isinstance(v, str) else ""
    # Shape check only: this value is shown as a mail link in the clients.
    if not v or len(v) > 254 or any(c.isspace() for c in v) or v.count("@") != 1:
        return ""
    return v


def _parse_meta(v) -> dict:
    if isinstance(v, dict):
        return v
    if isinstance(v, str) and v:
        try:
            parsed = json.loads(v)
            return parsed if isinstance(parsed, dict) else {}
        except (TypeError, ValueError):
            return {}
    return {}


def _member_id_or_none(request: Request) -> Optional[int]:
    """None for admins (see everything), the member's id otherwise."""
    user = _current_user(request)
    return None if user.is_admin else user.id


@app.get("/api/reports")
def list_reports(request: Request, status: Optional[str] = None):
    owner = _member_id_or_none(request)
    return [_report_dict(r) for r in db().get_reports(status=status, owner_user_id=owner)]


@app.get("/api/reports/count")
def reports_count(request: Request):
    owner = _member_id_or_none(request)
    return {"open": db().count_reports("open", owner_user_id=owner),
            "total": db().count_reports(None, owner_user_id=owner)}


@app.post("/api/reports/pull")
def pull_reports_now():
    """Force an immediate pull from the worker (the poll loop also runs on a timer)."""
    if not _reports_config():
        raise HTTPException(400, "Reports worker not configured")
    before = db().count_reports(None)
    _pull_reports_once(db())
    after = db().count_reports(None)
    return {"ok": True, "new": max(0, after - before)}


@app.get("/api/reports/{report_id}/shot/{index}")
def get_report_shot(report_id: str, index: int):
    r = db().get_report(report_id)
    if not r:
        raise HTTPException(404, "Report not found")
    shots_dir = os.path.join(REPORTS_DIR, report_id)
    if not os.path.isdir(shots_dir):
        raise HTTPException(404, "No screenshots")
    match = None
    for name in os.listdir(shots_dir):
        if name.split(".", 1)[0] == str(index):
            match = os.path.join(shots_dir, name)
            break
    if not match or not os.path.isfile(match):
        raise HTTPException(404, "Screenshot not found")
    return FileResponse(match, media_type=_attachment_media_type(match),
                        filename=os.path.basename(match), content_disposition_type="inline")


@app.patch("/api/reports/{report_id}")
def update_report(report_id: str, body: ReportUpdate):
    r = db().get_report(report_id)
    if not r:
        raise HTTPException(404, "Report not found")
    updates = {k: v for k, v in body.model_dump().items() if v is not None}
    if "status" in updates:
        updates["closed_at"] = datetime.now().isoformat() if updates["status"] == "closed" else None
    if updates:
        db().update_report(report_id, **updates)
    return {"ok": True}


@app.delete("/api/reports/{report_id}")
def delete_report(report_id: str):
    shots_dir = os.path.join(REPORTS_DIR, report_id)
    if os.path.isdir(shots_dir):
        shutil.rmtree(shots_dir, ignore_errors=True)
    db().delete_report(report_id)
    return {"ok": True}


# ── Notices (notes for the owner from automations) ───────────
#
# Weekly report, Play review replies and other scheduled jobs leave a note
# here. They are not app work (tasks) and not player reports, so they get
# their own list, shown in the Notes tab next to Reports.

def _notice_dict(n: dict) -> dict:
    key = n.get("note_key") or ""
    if n.get("user_id") is not None:  # a member's key is stored as "u<id>:<key>"
        key = key.removeprefix(f"u{n['user_id']}:")
    return {
        "id": n["id"], "source": n.get("source") or "", "title": n.get("title") or "",
        "body": n.get("body") or "", "key": key,
        "user_id": n.get("user_id"),
        "read": bool(n.get("is_read")), "created_at": n.get("created_at") or "",
        "updated_at": n.get("updated_at") or "",
    }


@app.get("/api/notices")
def list_notices(request: Request, unread: bool = False, limit: int = 200):
    owner = _member_id_or_none(request)
    return [_notice_dict(n) for n in db().get_notices(
        unread_only=unread, limit=max(1, min(limit, 500)), user_id=owner)]


@app.get("/api/notices/count")
def notices_count(request: Request):
    owner = _member_id_or_none(request)
    return {"unread": db().count_notices(unread_only=True, user_id=owner),
            "total": db().count_notices(user_id=owner)}


@app.post("/api/notices")
def create_notice(body: NoticeCreate, request: Request):
    """Admin notices stay server-wide (user_id NULL); a member's are its own."""
    if not body.title.strip():
        raise HTTPException(400, "title is required")
    owner = _member_id_or_none(request)
    nid = db().upsert_notice(body.source.strip(), body.title.strip(), body.body,
                             (body.key or "").strip() or None, user_id=owner)
    return _notice_dict(db().get_notice(nid))


@app.patch("/api/notices/{notice_id}")
def update_notice(notice_id: int, body: NoticeUpdate):
    if not db().get_notice(notice_id):
        raise HTTPException(404, "Notice not found")
    if body.read is not None:
        db().set_notice_read(notice_id, body.read)
    return {"ok": True}


@app.delete("/api/notices/{notice_id}")
def delete_notice(notice_id: int):
    db().delete_notice(notice_id)
    return {"ok": True}


# ── Builds ────────────────────────────────────────────────────

@app.get("/api/builds")
def list_builds(request: Request, app_id: Optional[int] = None, limit: int = 20):
    owned = _owned_app_ids(request)
    if owned is None:
        builds = db().get_builds(app_id=app_id, limit=limit)
    else:
        ids = [app_id] if app_id is not None else sorted(owned)
        builds = [b for i in ids if i in owned for b in db().get_builds(app_id=i, limit=limit)]
        builds.sort(key=lambda b: b.created_at or "", reverse=True)
        builds = builds[:limit]
    names = db().user_names()
    return [_build_dict(b, names) for b in builds]

@app.get("/api/builds/{build_id}")
def get_build(build_id: int):
    b = db().get_build(build_id)
    if not b:
        raise HTTPException(404, "Build not found")
    return _build_dict(b)

def _build_dict(b, user_names: Optional[dict] = None) -> dict:
    started_by = getattr(b, "started_by_user_id", None)
    if started_by is not None and user_names is None:
        try:
            user_names = db().user_names()
        except Exception:  # serialiser must not fail a sync over a label
            user_names = {}
    return {
        "id": b.id, "app_id": b.app_id, "build_type": b.build_type,
        "version": b.version, "status": b.status,
        "output_path": b.output_path, "duration_seconds": b.duration_seconds,
        "started_at": b.started_at, "completed_at": b.completed_at,
        "created_at": b.created_at, "updated_at": b.updated_at,
        "started_by_user_id": started_by,
        "started_by": (user_names or {}).get(started_by, "") if started_by is not None else "",
    }


# ── Deploy ─────────────────────────────────────────────────────

@app.get("/api/apps/{app_id}/build-targets")
def get_build_targets(app_id: int):
    """Return available build targets for an app."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    targets = deploy_engine().get_targets(a.app_type)
    return {"app_type": a.app_type, "targets": {k: v["label"] for k, v in targets.items()}}


def _both_stores_target(a, build_target: str, upload: bool, single_store: bool) -> str:
    """An upload for only Android or only iOS of an app that is on BOTH stores
    becomes a dual build: every build bumps the version, so single-store
    uploads made Play and the App Store drift apart (owner 2026-11-24:
    "each highest always the same version").

    settings.json deploy.sync_both_stores = false turns this off for every
    deploy (owner 2026-12-05, while the Apple account appeal is open: "Android
    only is good. Make it that way for now"). Read live, no restart needed."""
    if single_store or not upload or build_target not in ("aab", "ios"):
        return build_target
    if not get_live_setting("deploy", "sync_both_stores", True):
        return build_target
    if not getattr(a, "apple_app_id", "") or not getattr(a, "package_name", ""):
        return build_target
    if "dual" not in deploy_engine().get_targets(a.app_type):
        return build_target
    return "dual"


class PlatformsRequest(BaseModel):
    android: Optional[bool] = None
    apple: Optional[bool] = None


@app.get("/api/settings/platforms")
def get_platforms():
    """Owner 12-08: which stores AGB may build for and upload to (settings.json platforms)."""
    return _platforms()


@app.put("/api/settings/platforms")
def put_platforms(body: PlatformsRequest, request: Request):
    user = _current_user(request)
    if not user.is_admin:
        raise HTTPException(403, "Only the owner can switch platforms")
    return _set_platforms(android=body.android, apple=body.apple)


@app.post("/api/apps/{app_id}/deploy")
def deploy_app(app_id: int, body: DeployRequest, request: Request):
    a = _require_own_app(request, app_id)
    build_target = _both_stores_target(a, body.build_target, body.upload, body.single_store)
    result = deploy_engine().deploy(
        a, track=body.track, build_target=build_target, upload=body.upload,
        started_by_user_id=_current_user(request).id,
    )
    if "error" in result:
        raise HTTPException(400, result["error"])
    return result

@app.post("/api/apps/{app_id}/deploy/cancel")
def cancel_deploy(app_id: int):
    """Cancel an active build/deploy for the given app."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")

    # Cancel in deploy engine (kills build subprocess tree)
    result = deploy_engine().cancel(app_id)

    # Also stop any automation processes for this app (catches claude/godot children)
    try:
        stop_automation(app_id)
    except Exception:
        pass

    return result

@app.get("/api/apps/{app_id}/deploy/status")
def deploy_status(app_id: int):
    status = deploy_engine().get_status(app_id)
    if not status:
        return {"phase": "none", "message": "No active deploy"}
    return status


@app.post("/api/apps/{app_id}/deploy/retry-upload")
def retry_upload(app_id: int, body: DeployRequest, request: Request):
    """Retry uploading the last built AAB without rebuilding."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    if not _platforms().get("android", True):
        raise HTTPException(409, "Android (Google Play) is switched off in AGB settings (platforms.android = false)")
    result = deploy_engine().retry_upload(a, body.track, started_by_user_id=_current_user(request).id)
    if "error" in result:
        raise HTTPException(404 if result.get("missing") else 409, result["error"])
    return result



# ── Store status + promote without rebuild ──────────────────────

class PromoteRequest(BaseModel):
    model_config = {"populate_by_name": True}
    store: str = "play"  # play | apple
    from_track: str = Field("internal", alias="from")  # Play source track
    to_track: str = Field("production", alias="to")  # Play target track
    rollout: Optional[float] = None  # Play staged rollout fraction (0, 1]; None = completed
    build_id: Optional[str] = None  # Apple: TestFlight build id; None = highest valid build


class SubmitForReviewRequest(BaseModel):
    confirm: bool = False  # must be true: the owner pressed "Submit" himself


def store_status_service() -> "store_status_core.StoreStatusService":
    return app.state.store_status


def _store_error(e: Exception) -> HTTPException:
    """ValueError = the request can't work (400); anything else came back
    from Google / Apple (502) - its own message is kept."""
    if isinstance(e, PlatformDisabled):
        return HTTPException(409, str(e))
    if isinstance(e, ValueError):
        return HTTPException(400, str(e))
    return HTTPException(502, str(e))


@app.get("/api/apps/{app_id}/store-status")
def get_store_status(app_id: int, request: Request):
    a = _require_own_app(request, app_id)
    return {"app_id": a.id, **store_status_core.load(db(), a.id)}


@app.post("/api/apps/{app_id}/store-status/refresh")
def refresh_store_status(app_id: int, request: Request):
    """Refresh this app's store status now (forced, waits for the answer)."""
    a = _require_own_app(request, app_id)
    return {"app_id": a.id, **store_status_service().refresh_app(a, force=True)}


@app.post("/api/store-status/refresh")
def refresh_all_store_status(request: Request):
    """Pull-to-refresh: refresh the caller's apps in the background. Apps
    refreshed in the last few minutes are skipped (Apple rate limits)."""
    owned = _owned_app_ids(request)
    apps = [a for a in db().get_all_apps() if owned is None or a.id in owned]
    threading.Thread(target=store_status_service().refresh_all, args=(apps,),
                     daemon=True, name="store-status-pull").start()
    return {"queued": len(apps)}


@app.post("/api/apps/{app_id}/promote")
def promote_app(app_id: int, body: PromoteRequest, request: Request):
    """Play: copy the live release of one track to another (no rebuild).
    Apple: attach a processed TestFlight build to the App Store version
    (never submits for review)."""
    a = _require_own_app(request, app_id)
    user = _current_user(request)
    svc = store_status_service()
    try:
        if body.store == "play":
            result = svc.promote_play(a, body.from_track, body.to_track, user, rollout=body.rollout)
        elif body.store == "apple":
            result = svc.attach_apple(a, user, build_id=body.build_id)
        else:
            raise ValueError("store must be 'play' or 'apple'")
    except Exception as e:
        raise _store_error(e)
    return {"ok": True, "store": body.store, "result": result,
            "store_status": store_status_core.load(db(), a.id)}


@app.post("/api/apps/{app_id}/submit-for-review")
def submit_for_review(app_id: int, body: SubmitForReviewRequest, request: Request):
    """Apple only. Explicit owner action behind a confirm dialog; nothing
    else in AGB ever submits for review."""
    a = _require_own_app(request, app_id)
    if not body.confirm:
        raise HTTPException(400, "Submitting for review needs confirm: true")
    try:
        result = store_status_service().submit_apple(a, _current_user(request))
    except Exception as e:
        raise _store_error(e)
    return {"ok": True, "result": result, "store_status": store_status_core.load(db(), a.id)}


@app.get("/api/apps/{app_id}/promotions")
def list_promotions(app_id: int, request: Request, limit: int = 50):
    a = _require_own_app(request, app_id)
    return db().get_store_promotions(a.id, limit=max(1, min(limit, 200)))


# ── Autofix Sessions ─────────────────────────────────────────

@app.get("/api/sessions")
def list_sessions(request: Request, app_id: Optional[int] = None, status: Optional[str] = None,
                  limit: int = 50):
    owned = _owned_app_ids(request)
    if owned is None:
        sessions = db().get_sessions(app_id=app_id, status=status, limit=limit)
    else:
        ids = [app_id] if app_id is not None else sorted(owned)
        sessions = [s for i in ids if i in owned
                    for s in db().get_sessions(app_id=i, status=status, limit=limit)]
        sessions.sort(key=lambda s: s.created_at or "", reverse=True)
        sessions = sessions[:limit]
    return [_session_dict(s) for s in sessions]

def _session_dict(s) -> dict:
    return {
        "id": s.id, "app_id": s.app_id, "issue_id": s.issue_id,
        "ai_tool": s.ai_tool, "status": s.status,
        "exit_code": s.exit_code, "duration_seconds": s.duration_seconds,
        "error_message": s.error_message,
        "files_changed": s.files_changed_list(),
        "started_at": s.started_at, "completed_at": s.completed_at,
        "created_at": s.created_at, "updated_at": s.updated_at,
    }


# ── Universal Tasklist (per-app) ──────────────────────────────

def _tasklist_path(a) -> str:
    return os.path.join(a.project_path, "tasklist.json")


# Per-app locks to prevent concurrent read-modify-write on the same tasklist.json
_tasklist_locks: dict[str, threading.Lock] = {}
_tasklist_locks_lock = threading.Lock()


def _get_tasklist_lock(path: str) -> threading.Lock:
    """Get or create a lock for a specific tasklist.json file path."""
    with _tasklist_locks_lock:
        if path not in _tasklist_locks:
            _tasklist_locks[path] = threading.Lock()
        return _tasklist_locks[path]


def _repair_mojibake(text: str) -> str:
    """Fix UTF-8 text that was corrupted by being read as cp1252/latin-1.

    Detects the telltale 'Ã' or 'â€' patterns (multi-byte UTF-8 chars misread
    as single-byte Windows encoding) and reverses the damage by re-encoding
    back to cp1252 bytes and decoding as UTF-8.
    """
    if not isinstance(text, str) or not text:
        return text
    # Common mojibake signatures: â€" (em-dash), â€™ (right quote), Ã© (é), etc.
    # \u00e2\u0080 = Latin-1 decoded; \u00e2\u20ac = CP1252 decoded (0x80 → €)
    if "\u00e2\u0080" in text or "\u00e2\u20ac" in text or "\u00c3" in text:
        try:
            return text.encode("cp1252").decode("utf-8")
        except (UnicodeDecodeError, UnicodeEncodeError):
            pass
    return text


def _repair_task_text(task: dict) -> dict:
    """Repair mojibake in user-visible text fields of a task."""
    for key in ("title", "description", "response", "ai_response"):
        if key in task and isinstance(task[key], str):
            task[key] = _repair_mojibake(task[key])
    return task


class TasklistParseError(Exception):
    """tasklist.json exists on disk but could not be parsed.

    Distinct from an empty/absent file (a genuine "no tasks" state). Callers
    that are about to WRITE the file must not treat this as an empty list —
    doing so would overwrite an intact-but-momentarily-unreadable file with
    just the new task and clobber the .bak too."""


# A session that writes tasklist.json itself truncates it first. A file that is
# unreadable but was touched this recently is being written, not damaged.
TASKLIST_SETTLE_S = 3.0
TASKLIST_READ_TRIES = 4
TASKLIST_READ_PAUSE_S = 0.1


def _parse_tasklist_file(path: str):
    """The parsed file, or None when it is empty or not JSON in any encoding.

    Tolerant to non-UTF encodings written by external agents/tools: UTF-8
    first, then the common Windows fallbacks."""
    for enc in ("utf-8", "utf-8-sig", "cp1252", "latin-1"):
        try:
            with open(path, "r", encoding=enc) as f:
                raw = f.read()
            if not raw.strip():
                return None
            return json.loads(raw)
        except (json.JSONDecodeError, UnicodeDecodeError):
            continue
        except Exception as e:
            logger.debug("Tasklist read with encoding %s failed: %s", enc, e)
    return None


def _load_tasklist(a, strict: bool = False) -> list:
    """Load and normalize tasklist.json.

    Read-only callers use the default (strict=False): a file that can't be
    read yields its backup (or []), so a corrupt file never 500s a GET, and a
    reader never writes. Writers pass strict=True: a file someone is writing
    right now raises TasklistParseError instead of masquerading as "no tasks"
    (saving on top of that would lose every task); a damaged one is restored
    from its backup first."""
    path = _tasklist_path(a)
    if os.path.isfile(path):
        try:
            data = None
            backup_path = path + ".bak"
            if not strict and os.path.getsize(path) == 0 and not os.path.isfile(backup_path):
                return []
            for attempt in range(TASKLIST_READ_TRIES):
                data = _parse_tasklist_file(path)
                if data is not None:
                    break
                if attempt < TASKLIST_READ_TRIES - 1:
                    time.sleep(TASKLIST_READ_PAUSE_S)
            if data is None:
                being_written = time.time() - (_tasklist_mtime(path) or 0) < TASKLIST_SETTLE_S
                if strict and being_written:
                    raise TasklistParseError(f"tasklist.json is being written: {path}")
                if os.path.getsize(path) == 0 and not os.path.isfile(backup_path):
                    return []
                # File is corrupted (or emptied). Try backup.
                if os.path.isfile(backup_path):
                    try:
                        with open(backup_path, "r", encoding="utf-8") as f:
                            data = json.load(f)
                        if strict:  # writers hold the lock; readers must not write
                            shutil.copy2(backup_path, path)
                            logger.warning("Restored tasklist.json from backup: %s", path)
                    except Exception as e:
                        logger.warning("Backup restore also failed for %s: %s", path, e)
                        if strict:
                            raise TasklistParseError(
                                f"tasklist.json unreadable and backup restore failed: {path}")
                        return []
                else:
                    if strict:
                        raise TasklistParseError(
                            f"tasklist.json unreadable and no backup present: {path}")
                    return []
            tasks = data.get("tasks", data) if isinstance(data, dict) else data
            # Normalize "done" → "completed" (some AI agents use "done" instead)
            # Also repair any mojibake from prior encoding bugs (UTF-8 read as cp1252)
            for t in tasks:
                if isinstance(t, dict):
                    if t.get("status", "").lower() == "done":
                        t["status"] = "completed"
                    _repair_task_text(t)
            return tasks
        except TasklistParseError:
            raise
        except Exception as e:
            if strict:
                raise TasklistParseError(f"tasklist.json load failed for {path}: {e}")
            return []
    return []


def _normalize_task(t: dict, agent: str = "") -> dict:
    """Normalize tasklist.json fields to match mobile app expectations."""
    result = dict(t)
    result["task_type"] = t.get("type", t.get("task_type", "issue"))
    result["ai_response"] = t.get("response", t.get("ai_response", ""))
    # Prefer the agent recorded in the task itself
    result["agent"] = t.get("completed_by", t.get("agent", agent))
    return result


def _save_tasklist(a, tasks: list):
    """Atomically save tasklist.json: write to temp file, then rename over original.
    Also keeps a .bak backup of the previous version for recovery."""
    path = _tasklist_path(a)
    dir_path = os.path.dirname(path)

    # Validate tasks data before writing
    payload = json.dumps({"tasks": tasks}, indent=2, ensure_ascii=False)
    # Verify we can parse what we just serialized (catch corruption before write)
    json.loads(payload)

    # Keep backup of current file
    if os.path.isfile(path):
        try:
            shutil.copy2(path, path + ".bak")
        except Exception:
            pass

    # Atomic write: write to temp file in same directory, then rename
    try:
        fd, tmp_path = tempfile.mkstemp(dir=dir_path, suffix=".tmp", prefix=".tasklist_")
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            f.write(payload)
            f.flush()
            os.fsync(f.fileno())
        # On Windows, os.rename fails if target exists; use os.replace instead
        os.replace(tmp_path, path)
    except Exception:
        # Clean up temp file on failure
        try:
            os.unlink(tmp_path)
        except Exception:
            pass
        raise

    # Bump app.updated_at so /api/sync delta picks up the new task_status counts.
    try:
        db().touch_app(a.id)
    except Exception as e:
        logger.debug("touch_app failed for %s: %s", a.id, e)

    # Broadcast to every connected SSE subscriber so dashboards with an open
    # event stream pick up the change in ~100ms instead of waiting for the
    # next 15-second poll.
    try:
        _publish_app_changed(a.id)
    except Exception as e:
        logger.debug("publish app_changed failed for %s: %s", a.id, e)


def _tasklist_mtime(path: str):
    try:
        return os.path.getmtime(path)
    except OSError:
        return None


def _mutate_tasklist(a, mutate):
    """Guarded read-modify-write for tasklist.json.

    The per-path lock serializes server-side writers, but external writers
    (Claude sessions editing the file directly) can slip a write in between
    our read and our os.replace — the last replace wins and their update is
    silently lost. Guard: capture the file mtime before reading; if it moved
    by the time we're ready to write, discard our copy and re-run `mutate`
    on a fresh read (up to 3 attempts, final attempt writes unconditionally).

    `mutate` receives the task list, mutates it in place or returns a
    replacement, and returns (tasks, result). It may run more than once,
    so it must be safe to re-apply.
    """
    path = _tasklist_path(a)
    lock = _get_tasklist_lock(path)
    with lock:
        result = None
        for attempt in range(3):
            before = _tasklist_mtime(path)
            try:
                tasks = _load_tasklist(a, strict=True)
            except TasklistParseError as e:
                # The file exists but is unreadable right now (e.g. an external
                # writer mid-truncate). Refuse to save — writing our copy would
                # replace an intact file with just this mutation and clobber the
                # .bak. Fail loudly so the caller retries.
                logger.error("Refusing to write tasklist — load failed: %s", e)
                raise HTTPException(503, "Tasklist temporarily unreadable — retry shortly")
            tasks, result = mutate(tasks)
            if _tasklist_mtime(path) != before and attempt < 2:
                logger.warning("tasklist.json changed externally mid-write (%s) — re-applying mutation", path)
                continue
            _save_tasklist(a, tasks)
            break
        return result


def _reset_orphaned_in_progress_tasks(db_inst: DBManager):
    """Reset tasks stuck in 'in_progress' from a previous crash back to 'pending'.

    A task run sets its task to 'in_progress' before launch and only resets it
    (to completed/failed) in a python block at the very END of the generated
    bash script. The watchdog SIGKILLs that script when it overruns, so a killed
    or interrupted run leaves the task wedged in_progress forever. Sweep every
    app's tasklist on startup and free those tasks."""
    try:
        for a in db_inst.get_all_apps():
            try:
                if not os.path.isfile(_tasklist_path(a)):
                    continue
                # Cheap read first: _mutate_tasklist always rewrites, so only
                # engage it for apps that actually have an orphaned task —
                # otherwise startup would needlessly rewrite every tasklist.
                current = _load_tasklist(a)
                if not any(isinstance(t, dict) and t.get("status") == "in_progress" for t in current):
                    continue

                def _reset(tasks):
                    changed = False
                    for t in tasks:
                        if isinstance(t, dict) and t.get("status") == "in_progress":
                            t["status"] = "pending"
                            t.pop("started_at", None)
                            t["updated_at"] = datetime.now().isoformat()
                            note = "[reset: server restarted while task was running]"
                            t["response"] = f"{(t.get('response') or '').strip()} {note}".strip()
                            changed = True
                    return tasks, changed

                if _mutate_tasklist(a, _reset):
                    print(f"[Startup] Reset orphaned in_progress task(s) for '{a.name}'")
            except Exception as e:
                logger.debug("orphan reset failed for %s: %s", getattr(a, "name", "?"), e)
    except Exception as e:
        print(f"[Startup] Orphaned task cleanup warning: {e}")


def _reset_task_after_kill(app_id: int, task_id: int,
                           note: str = "[killed: run exceeded its time limit]"):
    """Mark a specific task 'failed' after its run was SIGKILLed by the watchdog.

    The generated script's own in_progress->failed fallback never runs when the
    process tree is killed, so do it here instead of leaving the task wedged."""
    try:
        a = db().get_app(app_id)
        if not a:
            return

        def _mark(tasks):
            changed = False
            for t in tasks:
                if isinstance(t, dict) and t.get("id") == task_id and t.get("status") == "in_progress":
                    t["status"] = "failed"
                    _stamp_task_status_change(t, "in_progress")
                    t["response"] = f"{(t.get('response') or '').strip()} {note}".strip()
                    changed = True
            return tasks, changed

        _mutate_tasklist(a, _mark)
    except Exception as e:
        logger.debug("reset task after kill failed (app=%s task=%s): %s", app_id, task_id, e)


DONE_TASK_STATUSES = ("completed", "built", "divided", "archived")
FINISHED_TASK_STATUSES = DONE_TASK_STATUSES + ("failed",)


def _stamp_task_status_change(task: dict, previous_status: str) -> None:
    """Record server-side timestamps for a task whose status may have changed.

    Always bumps `updated_at`. Sets `started_at` when the task enters
    in_progress (the mobile app derives its elapsed timer and stuck detection
    from this, not from a phone-local clock) and `completed_at` when it reaches
    a finished status. Safe to re-apply: `_mutate_tasklist` may call its
    mutator more than once.
    """
    now = datetime.now().isoformat()
    new_status = task.get("status", "")
    task["updated_at"] = now
    if new_status == "in_progress" and previous_status != "in_progress":
        task["started_at"] = now
    elif new_status != "in_progress" and new_status not in FINISHED_TASK_STATUSES:
        # Back to pending (manual reset): drop the old run's clock so the next
        # in_progress — even one set directly by an agent — gets a fresh stamp.
        task.pop("started_at", None)
    if new_status in FINISHED_TASK_STATUSES and previous_status not in FINISHED_TASK_STATUSES:
        task["completed_at"] = now


def _heal_missing_started_at(a, tasks: list) -> list:
    """Stamp `started_at` on in_progress tasks that lack one.

    AI agents flip status to in_progress by editing tasklist.json directly and
    never write timestamps. The first time the server sees such a task it
    persists `started_at = now`, so every client (and a client that restarts)
    computes elapsed time from one shared clock instead of from its own first
    poll. Returns the (possibly refreshed) task list.
    """
    needs_heal = {
        t.get("id") for t in tasks
        if isinstance(t, dict) and t.get("status") == "in_progress"
        and not t.get("started_at") and t.get("id") is not None
    }
    if not needs_heal:
        return tasks

    def _heal(current):
        now = datetime.now().isoformat()
        for t in current:
            if isinstance(t, dict) and t.get("id") in needs_heal                     and t.get("status") == "in_progress" and not t.get("started_at"):
                t["started_at"] = now
                t.setdefault("updated_at", now)
        return current, current

    try:
        return _mutate_tasklist(a, _heal)
    except HTTPException as e:
        logger.warning("Could not stamp started_at for app %s tasks %s: %s", a.id, sorted(needs_heal), e.detail)
        return tasks


def _close_linked_issues(app_id: int, tasks: list):
    """Close mirrored DB issues whose task has finished.

    add_app_task mirrors every mobile task as an `issues` row; tasks created
    before the issue_id link existed fall back to a title match. Without this
    sweep the open-issue badge only ever grows."""
    try:
        open_issues = db().get_issues(app_id=app_id, status="open")
        if not open_issues:
            return
        by_id = {i.id: i for i in open_issues}
        by_title = {}
        for i in open_issues:
            by_title.setdefault((i.title or "").strip().lower(), []).append(i)
        for t in tasks:
            if not isinstance(t, dict) or t.get("status") not in DONE_TASK_STATUSES:
                continue
            result = f"Task #{t.get('id')} {t.get('status')}"
            iid = t.get("issue_id")
            if iid in by_id:
                db().update_issue(iid, status="closed", fix_result=result)
                del by_id[iid]
                continue
            key = (t.get("title") or "").strip().lower()
            for i in by_title.get(key, []):
                if i.id in by_id:
                    db().update_issue(i.id, status="closed", fix_result=result)
                    del by_id[i.id]
    except Exception as e:
        logger.debug("close linked issues failed for app %s: %s", app_id, e)


def _unmet_dependencies(task: dict, tasks: list) -> list:
    """Return depends_on ids that are still unfinished. A dependency that no
    longer exists in the active list (archived or deleted) counts as met."""
    deps = task.get("depends_on") or []
    if not isinstance(deps, list):
        return []
    status_by_id = {t.get("id"): t.get("status") for t in tasks if isinstance(t, dict)}
    return [d for d in deps
            if d in status_by_id and status_by_id[d] not in DONE_TASK_STATUSES]


# ── Task attachments ────────────────────────────────────────
# Attachments arrive base64-encoded from mobile. The payload carries no MIME
# type, so the content type is decided by magic bytes — never by guessing.
ATTACHMENT_SIGNATURES = (
    (b"%PDF-", ".pdf", "application/pdf"),
    (b"\x89PNG\r\n\x1a\n", ".png", "image/png"),
    (b"\xff\xd8\xff", ".jpg", "image/jpeg"),
    (b"GIF87a", ".gif", "image/gif"),
    (b"GIF89a", ".gif", "image/gif"),
)
ATTACHMENT_MEDIA_TYPES = {
    ".pdf": "application/pdf",
    ".png": "image/png",
    ".jpg": "image/jpeg",
    ".jpeg": "image/jpeg",
    ".gif": "image/gif",
    ".webp": "image/webp",
}
MAX_ATTACHMENTS = 10
MAX_IMAGE_ATTACHMENT_BYTES = 10 * 1024 * 1024   # 10 MB
MAX_PDF_ATTACHMENT_BYTES = 25 * 1024 * 1024     # 25 MB — documents run larger


def _detect_attachment_type(data: bytes) -> tuple:
    """Return (extension, media_type) for a supported attachment payload.

    Raises ValueError for anything we cannot identify — an attachment stored
    under the wrong type is worse than a rejected upload."""
    # WEBP is RIFF-framed: "RIFF" <4-byte size> "WEBP"
    if data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        return ".webp", "image/webp"
    for magic, ext, media_type in ATTACHMENT_SIGNATURES:
        if data.startswith(magic):
            return ext, media_type
    raise ValueError("unsupported attachment format (allowed: PDF, PNG, JPEG, GIF, WEBP)")


def _attachment_media_type(path: str) -> str:
    """Media type for a stored attachment, keyed off its extension."""
    ext = os.path.splitext(path)[1].lower()
    media_type = ATTACHMENT_MEDIA_TYPES.get(ext)
    if not media_type:
        raise HTTPException(415, f"Unsupported attachment type '{ext or path}'")
    return media_type


def _add_attachment_urls(app_id: int, task: dict):
    """Attach fetchable URLs + media types to a normalized task. On-disk paths
    are useless to the mobile app, and it needs the type to know whether an
    attachment renders as an image or opens as a document."""
    paths = task.get("attachments")
    if not isinstance(paths, list) or not paths:
        return
    task["attachment_urls"] = [
        f"/api/apps/{app_id}/tasks/{task.get('id')}/attachments/{i}"
        for i in range(len(paths))
    ]
    task["attachment_types"] = [
        ATTACHMENT_MEDIA_TYPES.get(os.path.splitext(str(p))[1].lower(), "application/octet-stream")
        for p in paths
    ]


def _save_task_attachments(project_path: str, task_id: int, attachments: list) -> list:
    """Decode and store base64 attachments (images or PDFs) for a task.
    Returns the saved absolute paths. Rejects oversized or unknown payloads
    loudly instead of dropping them silently."""
    import base64

    if len(attachments) > MAX_ATTACHMENTS:
        raise HTTPException(400, f"Too many attachments (max {MAX_ATTACHMENTS})")
    attach_dir = os.path.join(project_path, "task_attachments", str(task_id))
    os.makedirs(attach_dir, exist_ok=True)
    saved_paths = []
    for idx, b64 in enumerate(attachments):
        try:
            data = base64.b64decode(b64)
        except Exception as e:
            raise HTTPException(400, f"Attachment {idx + 1} is not valid base64") from e
        try:
            ext, _ = _detect_attachment_type(data)
        except ValueError as e:
            raise HTTPException(400, f"Attachment {idx + 1}: {e}") from e
        limit = MAX_PDF_ATTACHMENT_BYTES if ext == ".pdf" else MAX_IMAGE_ATTACHMENT_BYTES
        if len(data) > limit:
            raise HTTPException(
                400,
                f"Attachment {idx + 1} is {len(data) // (1024 * 1024)} MB, "
                f"over the {limit // (1024 * 1024)} MB limit",
            )
        path = os.path.join(attach_dir, f"attachment_{idx}{ext}")
        with open(path, "wb") as f:
            f.write(data)
        saved_paths.append(path)
    return saved_paths


def _annotate_task_extras(app_id: int, tasks: list, normalized: list):
    """Add blocked/blocked_by dependency info and fetchable attachment URLs
    to normalized tasks (paths on disk are useless to the mobile app)."""
    for n in normalized:
        unmet = _unmet_dependencies(n, tasks)
        n["blocked_by"] = unmet
        n["blocked"] = bool(unmet)
        _add_attachment_urls(app_id, n)


def _load_archived_tasks(a) -> list:
    """Load every archived task from task_archives/*.json, newest file first."""
    archive_dir = os.path.join(a.project_path, "task_archives")
    if not os.path.isdir(archive_dir):
        return []
    try:
        files = sorted((f for f in os.listdir(archive_dir) if f.endswith(".json")), reverse=True)
    except OSError:
        return []
    archived = []
    for name in files:
        try:
            with open(os.path.join(archive_dir, name), "r", encoding="utf-8") as f:
                data = json.load(f)
            for t in data.get("archived_tasks", []):
                if isinstance(t, dict):
                    archived.append(_repair_task_text(t))
        except Exception as e:
            logger.debug("Failed to read task archive %s: %s", name, e)
    return archived


@app.get("/api/apps/{app_id}/tasks")
def get_app_tasks(app_id: int, request: Request, status: Optional[str] = None):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")

    # Conditional GET: if the file's mtime hasn't moved past the client's
    # If-Modified-Since, return 304 with no body. The 5s poll on the issues
    # screen used to redownload 100-500 KB every tick; with this it becomes
    # a header-only round trip.
    path = _tasklist_path(a)
    file_mtime = os.path.getmtime(path) if os.path.isfile(path) else 0
    last_modified_hdr = formatdate(file_mtime, usegmt=True) if file_mtime else None

    ims_header = request.headers.get("if-modified-since")
    if ims_header and file_mtime:
        try:
            ims_dt = parsedate_to_datetime(ims_header)
            file_dt = datetime.fromtimestamp(int(file_mtime), tz=timezone.utc)
            if file_dt <= ims_dt:
                resp_headers = {"Last-Modified": last_modified_hdr} if last_modified_hdr else {}
                return Response(status_code=304, headers=resp_headers)
        except (TypeError, ValueError):
            pass

    all_tasks = _heal_missing_started_at(a, _load_tasklist(a))
    tasks = all_tasks
    if status:
        tasks = [t for t in tasks if t.get("status") == status]
    # Get agent from automation config
    configs = _load_automation_configs()
    agent = configs.get(str(app_id), {}).get("ai_agent", "")
    normalized = [_normalize_task(t, agent) for t in tasks]
    # Dependency state must be computed against the FULL list, not the
    # status-filtered slice, or blockers outside the filter look "met".
    _annotate_task_extras(app_id, all_tasks, normalized)
    # Sort by created_at descending (newest first) for consistent ordering
    normalized.sort(key=lambda x: x.get("created_at", ""), reverse=True)

    # HTTP dates count whole seconds: a second write inside the same second
    # would look unchanged to this client for good. Leave the stamp out until
    # the file has been still for a moment; the next poll gets it.
    settled = file_mtime and time.time() - file_mtime >= 2
    headers = {"Last-Modified": last_modified_hdr} if last_modified_hdr and settled else {}
    return JSONResponse(content=normalized, headers=headers)


@app.post("/api/apps/{app_id}/tasks")
def add_app_task(app_id: int, body: TaskCreate):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    # Mirror as DB issue first so the task can carry the link; the linked
    # issue is closed by _close_linked_issues when the task finishes.
    issue_id = db().create_issue(
        app_id=app_id, title=body.title, description=body.description,
        category="idea" if body.task_type == "idea" else "bug",
        priority=2 if body.priority == "urgent" else 3,
        source="mobile",
    )

    def _add(tasks):
        new_id = max((t.get("id", 0) for t in tasks), default=0) + 1
        task = {
            "id": new_id,
            "title": body.title,
            "description": body.description,
            "type": body.task_type,
            "priority": body.priority,
            "status": "pending",
            "source": "mobile",
            "response": "",
            "issue_id": issue_id,
            "created_at": datetime.now().isoformat(),
        }
        if body.depends_on:
            task["depends_on"] = [int(d) for d in body.depends_on if isinstance(d, (int, str)) and str(d).isdigit()]

        # Save attachments (images or PDFs) to disk
        if body.attachments:
            saved_paths = _save_task_attachments(a.project_path, new_id, body.attachments)
            if saved_paths:
                task["attachments"] = saved_paths

        tasks.append(task)

        # Auto-archive: keep active tasks + last 100 done tasks, archive the rest
        active = [t for t in tasks if t.get("status") not in DONE_TASK_STATUSES]
        done = [t for t in tasks if t.get("status") in DONE_TASK_STATUSES]
        if len(done) > 100:
            overflow = done[:-100]
            keep_done = done[-100:]
            archive_dir = os.path.join(a.project_path, "task_archives")
            os.makedirs(archive_dir, exist_ok=True)
            archive_file = os.path.join(archive_dir, f"archived_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json")
            with open(archive_file, "w", encoding="utf-8") as af:
                json.dump({"archived_tasks": overflow, "archived_at": datetime.now().isoformat()}, af, indent=2, ensure_ascii=False)
            tasks = active + keep_done
            tasks.sort(key=lambda t: t.get("id", 0))

        return tasks, new_id

    try:
        new_id = _mutate_tasklist(a, _add)
    except Exception:
        db().delete_issue(issue_id)
        raise
    db().update_issue(issue_id, raw_data=json.dumps({"task_id": new_id}))

    return {"id": new_id, "ok": True}


@app.patch("/api/apps/{app_id}/tasks/{task_id}")
def update_app_task(app_id: int, task_id: int, updates: dict):
    """Update a task's fields (status, response, completed_by, etc.)."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    def _update(tasks):
        task = next((t for t in tasks if t.get("id") == task_id), None)
        if not task:
            raise HTTPException(404, f"Task {task_id} not found")
        allowed = {"status", "response", "completed_by", "priority", "title", "description", "depends_on"}
        previous_status = task.get("status", "")
        for key, val in updates.items():
            if key in allowed:
                task[key] = val
        _stamp_task_status_change(task, previous_status)
        return tasks, True

    _mutate_tasklist(a, _update)
    if updates.get("status") in DONE_TASK_STATUSES:
        _close_linked_issues(app_id, _load_tasklist(a))
    return {"ok": True}


@app.delete("/api/apps/{app_id}/tasks/{task_id}")
def delete_app_task(app_id: int, task_id: int):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    def _delete(tasks):
        task_to_delete = next((t for t in tasks if t.get("id") == task_id), None)
        if not task_to_delete:
            raise HTTPException(404, "Task not found")
        return [t for t in tasks if t.get("id") != task_id], task_to_delete

    _delete_mirrored_issue(app_id, _mutate_tasklist(a, _delete))
    return {"ok": True}


def _delete_mirrored_issue(app_id: int, task: dict) -> None:
    """Delete the DB issue mirrored from a deleted task: the linked one, or for
    old tasks without a link the first with the same title."""
    issues = db().get_issues(app_id=app_id)
    linked = task.get("issue_id")
    match = next((i for i in issues if i.id == linked), None) if linked else \
        next((i for i in issues if i.title == task.get("title")), None)
    if match:
        db().delete_issue(match.id)


@app.get("/api/apps/{app_id}/tasks/status")
def app_tasks_status(app_id: int):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    tasks = _load_tasklist(a)
    return {
        "total": len(tasks),
        "completed": sum(1 for t in tasks if t.get("status") == "completed"),
        "built": sum(1 for t in tasks if t.get("status") == "built"),
        "divided": sum(1 for t in tasks if t.get("status") == "divided"),
        "pending": sum(1 for t in tasks if t.get("status") == "pending"),
        "in_progress": sum(1 for t in tasks if t.get("status") in ("in_progress", "partial")),
        "failed": sum(1 for t in tasks if t.get("status") == "failed"),
    }


ARCHIVE_KEEP_DONE = 100          # finished tasks kept in tasklist.json
ARCHIVE_SWEEP_INTERVAL_S = 6 * 3600  # periodic sweep across every app


def _archive_done_tasks(a) -> dict:
    """Move finished tasks beyond the newest ARCHIVE_KEEP_DONE into
    task_archives/ so tasklist.json stays bounded. Returns the result dict
    (never raises for a missing/empty tasklist — _mutate_tasklist handles it)."""

    def _archive(tasks):
        active = [t for t in tasks if t.get("status") not in DONE_TASK_STATUSES]
        done = [t for t in tasks if t.get("status") in DONE_TASK_STATUSES]
        if len(done) <= ARCHIVE_KEEP_DONE:
            return tasks, {"ok": True, "archived": 0, "remaining": len(tasks)}
        overflow = done[:-ARCHIVE_KEEP_DONE]
        keep_done = done[-ARCHIVE_KEEP_DONE:]
        archive_dir = os.path.join(a.project_path, "task_archives")
        os.makedirs(archive_dir, exist_ok=True)
        archive_file = os.path.join(archive_dir, f"archived_{datetime.now().strftime('%Y%m%d_%H%M%S')}.json")
        with open(archive_file, "w", encoding="utf-8") as af:
            json.dump({"archived_tasks": overflow, "archived_at": datetime.now().isoformat()}, af, indent=2, ensure_ascii=False)
        tasks = active + keep_done
        tasks.sort(key=lambda t: t.get("id", 0))
        return tasks, {"ok": True, "archived": len(overflow), "remaining": len(tasks)}

    return _mutate_tasklist(a, _archive)


def _archive_sweep_all_apps():
    """Periodic trigger for _archive_done_tasks: apps that never deploy would
    otherwise grow tasklist.json without bound."""
    for a in db().get_all_apps():
        if not a.project_path or not os.path.isfile(os.path.join(a.project_path, "tasklist.json")):
            continue
        try:
            # Cheap read first: _mutate_tasklist always rewrites the file, so
            # only take the write path when there is actually overflow.
            done_count = sum(1 for t in _load_tasklist(a) if t.get("status") in DONE_TASK_STATUSES)
            if done_count <= ARCHIVE_KEEP_DONE:
                continue
            result = _archive_done_tasks(a) or {}
            if result.get("archived"):
                logger.info("app_id=%s: archived %d finished task(s), %d remain",
                            a.id, result["archived"], result.get("remaining", 0))
        except Exception as e:
            logger.warning("app_id=%s: periodic task archive failed: %s", a.id, e)


@app.post("/api/apps/{app_id}/tasks/archive")
def archive_app_tasks(app_id: int):
    """Force-archive completed/built tasks, keeping only active + last 100 done."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    return _archive_done_tasks(a)


@app.get("/api/apps/{app_id}/tasks/search")
def search_app_tasks(app_id: int, q: str, limit: int = 100):
    """Keyword search over title, description AND response of active plus
    archived tasks — responses double as the project changelog, so a single
    search must cover both corpora. All space-separated terms must match
    (case-insensitive substring AND)."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    terms = [t for t in q.strip().lower().split() if t]
    if not terms:
        return []
    configs = _load_automation_configs()
    agent = configs.get(str(app_id), {}).get("ai_agent", "")

    def matches(t: dict) -> bool:
        hay = " ".join(str(t.get(k, "")) for k in ("title", "description", "response", "ai_response")).lower()
        return all(term in hay for term in terms)

    active_tasks = _load_tasklist(a)
    results = []
    for t in active_tasks:
        if isinstance(t, dict) and matches(t):
            n = _normalize_task(t, agent)
            n["archived"] = False
            results.append(n)
    _annotate_task_extras(app_id, active_tasks, results)
    for t in _load_archived_tasks(a):
        if matches(t):
            n = _normalize_task(t, agent)
            n["archived"] = True
            _add_attachment_urls(app_id, n)
            results.append(n)
    # Active matches first (newest first), then archived (newest first)
    results.sort(key=lambda x: (x.get("archived", False), -(x.get("id") or 0)))
    return results[:max(1, min(limit, 500))]


@app.get("/api/apps/{app_id}/tasks/{task_id}/attachments/{index}")
def get_task_attachment(app_id: int, task_id: int, index: int):
    """Serve a file attached to a task (image or PDF). Attachments are stored
    as absolute paths under the project's task_attachments dir; the mobile app
    can only reach them through this endpoint."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    task = next((t for t in _load_tasklist(a) if t.get("id") == task_id), None)
    if not task:
        task = next((t for t in _load_archived_tasks(a) if t.get("id") == task_id), None)
    if not task:
        raise HTTPException(404, f"Task {task_id} not found")
    attachments = task.get("attachments") or []
    if not isinstance(attachments, list) or not (0 <= index < len(attachments)):
        raise HTTPException(404, "Attachment not found")
    path = os.path.normpath(str(attachments[index]))
    project_root = os.path.normpath(a.project_path)
    if os.path.normcase(path) != os.path.normcase(project_root) and \
            not os.path.normcase(path).startswith(os.path.normcase(project_root) + os.sep):
        raise HTTPException(403, "Attachment path outside project")
    if not os.path.isfile(path):
        raise HTTPException(404, "Attachment file missing")
    media_type = _attachment_media_type(path)
    return FileResponse(
        path,
        media_type=media_type,
        filename=os.path.basename(path),
        content_disposition_type="inline",
    )


# ── Logs (unified across all apps) ──────────────────────────

@app.get("/api/logs")
def get_all_logs(request: Request, app_id: Optional[int] = None, limit: int = 50):
    """Get structured logs from auto_build_logs/completions.log for any app."""
    logs = []
    if app_id:
        apps = [db().get_app(app_id)]
    else:
        apps = db().get_all_apps()
    owned = _owned_app_ids(request)
    if owned is not None:
        apps = [a for a in apps if a and a.id in owned]

    # Get automation configs for agent info
    configs = _load_automation_configs()

    for a in apps:
        if not a:
            continue
        agent = configs.get(str(a.id), {}).get("ai_agent", "")
        # Check auto_build_logs
        log_file = os.path.join(a.project_path, "auto_build_logs", "completions.log")
        if not os.path.isfile(log_file):
            log_file = os.path.join(a.project_path, "build_logs", "task_completions.log")
        if os.path.isfile(log_file):
            try:
                with open(log_file, "r", encoding="utf-8") as f:
                    lines = f.readlines()[-limit:]
                for line in lines:
                    parsed = _parse_log_line(line.strip(), a.name, a.id, agent)
                    if parsed:
                        logs.append(parsed)
            except Exception:
                pass

    logs.sort(key=lambda x: x.get("timestamp", ""), reverse=True)
    return logs[:limit]


def _parse_log_line(line: str, app_name: str, app_id: int, agent: str) -> dict:
    """Parse a log line like '[2026-03-05 22:24:29] Session 1 completed (exit: 0)' into structured data."""
    if not line:
        return None
    import re
    timestamp = ""
    message = line
    # Extract timestamp from [YYYY-MM-DD HH:MM:SS] prefix
    ts_match = re.match(r'\[(\d{4}-\d{2}-\d{2}[T ]\d{2}:\d{2}:\d{2})\]\s*(.*)', line)
    if ts_match:
        timestamp = ts_match.group(1).replace(' ', 'T')
        message = ts_match.group(2)
    
    # Try to extract agent from line if it's there like "(claude)"
    line_agent = agent
    agent_match = re.search(r'\((\w+)\)', message)
    if agent_match:
        line_agent = agent_match.group(1)

    # Determine log level from content
    level = "info"
    lower = message.lower()
    
    # Exit code check
    exit_match = re.search(r'exit: (\d+)', lower)
    exit_code = int(exit_match.group(1)) if exit_match else None

    if any(w in lower for w in ("error", "failed", "fail", "exception", "crash")):
        level = "error"
    elif any(w in lower for w in ("warning", "warn", "rate limit", "retry")):
        level = "warning"
    elif exit_code is not None:
        level = "success" if exit_code == 0 else "error"
    elif any(w in lower for w in ("completed", "success", "done", "finished")):
        level = "success"

    return {
        "app_name": app_name,
        "app_id": app_id,
        "message": message,
        "level": level,
        "timestamp": timestamp,
        "source": line_agent,
        "exit_code": exit_code,
        "status": "completed" if exit_code is not None else None,
    }


# ── Ideas (tasks with type=idea that have AI responses) ──────

@app.get("/api/ideas")
def get_all_ideas(request: Request, app_id: Optional[int] = None):
    if app_id:
        apps = [db().get_app(app_id)]
    else:
        apps = db().get_all_apps()
    owned = _owned_app_ids(request)
    if owned is not None:
        apps = [a for a in apps if a and a.id in owned]

    ideas = []
    configs = _load_automation_configs()
    for a in apps:
        if not a:
            continue
        agent = configs.get(str(a.id), {}).get("ai_agent", "")
        tasks = _load_tasklist(a)
        for t in tasks:
            if t.get("type") == "idea":
                normalized = _normalize_task(t, agent)
                normalized["app_name"] = a.name
                normalized["app_id"] = a.id
                ideas.append(normalized)
    ideas.sort(key=lambda x: x.get("created_at", ""), reverse=True)
    return ideas


@app.delete("/api/ideas/{idea_id}")
def delete_idea(idea_id: int, app_id: Optional[int] = None):
    """Delete an idea. Task ids count per app, so the same id exists in many
    apps: without `app_id` it is deleted only when one app has it."""
    if app_id is not None:
        a = db().get_app(app_id)
        if not a:
            raise HTTPException(404, "App not found")
        apps = [a]
    else:
        apps = db().get_all_apps()

    def _is_it(t):
        return isinstance(t, dict) and t.get("id") == idea_id and t.get("type") == "idea"

    owners = [a for a in apps if any(_is_it(t) for t in _load_tasklist(a))]
    if not owners:
        raise HTTPException(404, "Idea not found")
    if len(owners) > 1:
        raise HTTPException(409, "More than one app has an idea with this number: pass app_id")
    a = owners[0]

    def _delete(tasks):
        idea = next((t for t in tasks if _is_it(t)), None)
        if idea is None:
            raise HTTPException(404, "Idea not found")
        return [t for t in tasks if not _is_it(t)], idea

    _delete_mirrored_issue(a.id, _mutate_tasklist(a, _delete))
    return {"ok": True}


# ── GDD (Game/App Design Document) ────────────────────────────

@app.get("/api/apps/{app_id}/gdd")
def get_gdd(app_id: int):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    gdd_path = os.path.join(a.project_path, "gdd.md")
    if os.path.isfile(gdd_path):
        with open(gdd_path, "r", encoding="utf-8") as f:
            return {"content": f.read(), "exists": True}
    return {"content": "", "exists": False}

@app.put("/api/apps/{app_id}/gdd")
def update_gdd(app_id: int, body: GddUpdate):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    gdd_path = os.path.join(a.project_path, "gdd.md")
    _write_instruction_doc(gdd_path, body.content)
    return {"ok": True}


# ── CLAUDE.md (Project Instructions) ─────────────────────────

@app.get("/api/apps/{app_id}/claude-md")
def get_claude_md(app_id: int):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    claude_path = os.path.join(a.project_path, "CLAUDE.md")
    if os.path.isfile(claude_path):
        with open(claude_path, "r", encoding="utf-8") as f:
            return {"content": f.read()}
    return {"content": ""}

@app.put("/api/apps/{app_id}/claude-md")
def update_claude_md(app_id: int, body: GddUpdate):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    claude_path = os.path.join(a.project_path, "CLAUDE.md")
    _write_instruction_doc(claude_path, body.content)
    return {"status": "ok"}


# ── AGENTS.md (Project Instructions) ────────────────────────

@app.get("/api/apps/{app_id}/agents-md")
def get_agents_md(app_id: int):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    agents_path = os.path.join(a.project_path, "AGENTS.md")
    if os.path.isfile(agents_path):
        with open(agents_path, "r", encoding="utf-8") as f:
            return {"content": f.read(), "exists": True}
    return {"content": "", "exists": False}


@app.put("/api/apps/{app_id}/agents-md")
def update_agents_md(app_id: int, body: GddUpdate):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    if not os.path.isdir(a.project_path):
        raise HTTPException(404, "Project directory not found")
    _write_instruction_doc(os.path.join(a.project_path, "AGENTS.md"), body.content)
    return {"status": "ok"}


def _write_instruction_doc(path: str, content: str):
    """Replace a document atomically, preserving the previous file on failure."""
    import tempfile

    fd, temp_path = tempfile.mkstemp(prefix=".instructions-", suffix=".tmp", dir=os.path.dirname(path))
    try:
        with os.fdopen(fd, "w", encoding="utf-8", newline="") as f:
            f.write(content)
        os.replace(temp_path, path)
    finally:
        if os.path.exists(temp_path):
            os.unlink(temp_path)


# ── Art Bible (Visual Identity Anchor) ───────────────────────

@app.get("/api/apps/{app_id}/art-bible")
def get_art_bible(app_id: int):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    art_path = os.path.join(a.project_path, "design", "art-bible.md")
    if os.path.isfile(art_path):
        with open(art_path, "r", encoding="utf-8") as f:
            return {"content": f.read(), "exists": True}
    return {"content": "", "exists": False}

@app.put("/api/apps/{app_id}/art-bible")
def update_art_bible(app_id: int, body: GddUpdate):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")
    design_dir = os.path.join(a.project_path, "design")
    os.makedirs(design_dir, exist_ok=True)
    art_path = os.path.join(design_dir, "art-bible.md")
    _write_instruction_doc(art_path, body.content)
    return {"ok": True}


# ── Async Enhance (background thread, no timeout issues) ─────

_enhance_status: dict[int, dict] = {}  # app_id -> {type, status, error}
_enhance_lock = threading.Lock()


class EnhanceRequest(BaseModel):
    type: str = "gdd"  # "gdd", "claude-md", "agents-md", or "art-bible"


def _enhanced_text(returncode: int, output: str) -> tuple:
    """(new document, None), or (None, why not). Only a clean answer may replace
    a project document: an agent that hit its usage limit or failed also prints
    a long text, and that must never be saved over the original."""
    data = None
    for line in reversed((output or "").strip().splitlines()):
        try:
            data = json.loads(line)  # a login shell may print lines before it
            break
        except ValueError:
            continue
    if data is None:
        try:
            data = json.loads(output or "")
        except ValueError:
            data = None
    if not isinstance(data, dict):
        return None, f"AI gave no usable answer (exit {returncode})"
    text = str(data.get("result") or "").strip()
    if returncode != 0 or data.get("is_error"):
        return None, text[:300] or f"AI failed (exit {returncode})"
    if len(text) <= 50:
        return None, "AI returned empty or too short response"
    return text, None


@app.post("/api/apps/{app_id}/enhance")
def enhance_doc(app_id: int, body: EnhanceRequest):
    """Fire-and-forget enhance: runs AI in background, saves result directly."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")

    doc_type = body.type
    if doc_type == "gdd":
        doc_path = os.path.join(a.project_path, "gdd.md")
    elif doc_type == "claude-md":
        doc_path = os.path.join(a.project_path, "CLAUDE.md")
    elif doc_type == "agents-md":
        doc_path = os.path.join(a.project_path, "AGENTS.md")
    elif doc_type == "art-bible":
        doc_path = os.path.join(a.project_path, "design", "art-bible.md")
    else:
        raise HTTPException(400, "type must be 'gdd', 'claude-md', 'agents-md', or 'art-bible'")

    if not os.path.isfile(doc_path):
        raise HTTPException(404, f"{doc_type} file not found")

    with open(doc_path, "r", encoding="utf-8") as f:
        content = f.read().strip()
    if not content:
        raise HTTPException(400, "Document is empty — nothing to enhance")

    # One status slot and one client poller per project.
    with _enhance_lock:
        existing = _enhance_status.get(app_id)
        if existing and existing.get("status") == "running":
            if existing.get("type") == doc_type:
                return {"ok": True, "status": "already_running"}
            raise HTTPException(409, "Another document is being enhanced for this project")
        _enhance_status[app_id] = {"type": doc_type, "status": "running", "error": None}

    def _enhance_worker():
        try:
            if doc_type == "gdd":
                gdd_template = _load_studio_knowledge("gdd_template")
                prompt = f"""Enhance and restructure the following design document into a professional Game/App Design Document.

The document MUST contain these 8 required sections (add any that are missing with reasonable defaults based on context):
{gdd_template}

Rules:
- Preserve all existing design intent and specifics from the original
- Fill in gaps with reasonable suggestions clearly marked as [SUGGESTED]
- All economy values (prices, rewards, timers) must reference data files, never hardcoded
- Include a Q&A section at the end for any ambiguities you identified

Current design document:
{content}

Return ONLY the enhanced document text. No extra commentary."""
            elif doc_type == "art-bible":
                art_knowledge = _load_studio_knowledge("art_bible")
                prompt = f"""Enhance and restructure the following Art Bible — the visual identity anchor every future asset-generation task references.

Reference spec for a complete art bible:
{art_knowledge}

Rules:
- Preserve all existing visual direction and specifics from the original
- Fill in gaps with reasonable suggestions clearly marked as [SUGGESTED]
- Palette entries MUST use hex codes
- Include: identity statement, palette, typography, style prohibitions, and technical constraints (resolution, format, transparency)
- Keep it tight and actionable — this is a reference doc, not marketing copy

Current art bible:
{content}

Return ONLY the enhanced art bible content. No extra commentary."""
            else:
                doc_name = os.path.basename(doc_path)
                prompt = f"""Enhance and restructure the following {doc_name} project instructions file. Make it well-organized with clear sections, better structure, and more detail. Preserve all existing rules and conventions.

Apply these Game Studio standards if not already present:
- Player Experience First: think like a player, not a developer
- Feedback on Every Action: visual + audio + state change
- Data-Driven Values: economy values from config files, never hardcoded
- Single Responsibility: one script = one system
- Architecture: data flows down, events flow up, no circular dependencies
- Asset Quality: no placeholders, generate real assets or fail the task

Also, identify any gaps or missing areas that would help an AI assistant work more effectively on this project. For each gap, write a relevant suggestion and provide recommended content.

Current {doc_name}:
{content}

Return ONLY the enhanced {doc_name} content. No extra commentary."""

            claude_bin = _get_tool_paths()["claude_bin"]
            bash_exe = _get_tool_paths()["bash_exe"]
            clean_env = {k: v for k, v in os.environ.items() if k != "CLAUDECODE"}

            cmd = f'"{claude_bin}" -p --model sonnet --output-format json'
            proc = subprocess.Popen(
                [bash_exe, "-l", "-c", cmd],
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.DEVNULL,
                env=clean_env,
                creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
            )
            stdout, _ = proc.communicate(input=prompt.encode("utf-8"), timeout=600)
            output = stdout.decode("utf-8", errors="replace").strip() if stdout else ""

            text, problem = _enhanced_text(proc.returncode, output)
            if problem:
                _enhance_status[app_id] = {"type": doc_type, "status": "failed", "error": problem}
            else:
                _write_instruction_doc(doc_path, text)
                _enhance_status[app_id] = {"type": doc_type, "status": "done", "error": None}

        except subprocess.TimeoutExpired:
            _enhance_status[app_id] = {"type": doc_type, "status": "failed", "error": "Timed out after 10 minutes"}
            try:
                proc.kill()
                proc.wait(timeout=5)
            except Exception:
                pass
        except Exception as e:
            _enhance_status[app_id] = {"type": doc_type, "status": "failed", "error": str(e)}

    thread = threading.Thread(target=_enhance_worker, daemon=True)
    thread.start()
    return {"ok": True, "status": "started"}


@app.get("/api/apps/{app_id}/enhance/status")
def enhance_status(app_id: int):
    """Check enhance status for an app."""
    status = _enhance_status.get(app_id)
    if not status:
        return {"status": "idle"}
    # Evict terminal statuses after they've been read once
    if status.get("status") in ("done", "failed"):
        _enhance_status.pop(app_id, None)
    return status


# ── Deathpin Auto-Builder (legacy compat) ─────────────────────

@app.get("/api/deathpin/status")
def deathpin_status():
    tasks_file = os.path.join(DEATHPIN_DIR, "tasks.json")
    result = {"running": False, "total": 0, "completed": 0, "pending": 0, "in_progress": 0}
    try:
        with open(tasks_file, "r", encoding="utf-8") as f:
            data = json.load(f)
        tasks = data.get("tasks", [])
        result["total"] = len(tasks)
        result["completed"] = sum(1 for t in tasks if t["status"] == "completed")
        result["pending"] = sum(1 for t in tasks if t["status"] == "pending")
        result["in_progress"] = sum(1 for t in tasks if t["status"] in ("in_progress", "partial"))
        # Check if auto-builder is running (recent log file modified in last 15 min)
        log_dir = os.path.join(DEATHPIN_DIR, "build_logs")
        if os.path.isdir(log_dir):
            logs = sorted(
                [f for f in os.listdir(log_dir) if f.startswith("session_") and f.endswith(".log")],
                reverse=True,
            )
            if logs:
                latest = os.path.join(log_dir, logs[0])
                mtime = os.path.getmtime(latest)
                if (datetime.now().timestamp() - mtime) < 900:
                    result["running"] = True
                result["latest_session"] = logs[0]
    except Exception as e:
        result["error"] = str(e)
    return result

@app.get("/api/deathpin/tasks")
def deathpin_tasks(status: Optional[str] = None, limit: int = 50):
    tasks_file = os.path.join(DEATHPIN_DIR, "tasks.json")
    try:
        with open(tasks_file, "r", encoding="utf-8") as f:
            data = json.load(f)
        tasks = data.get("tasks", [])
        if status:
            tasks = [t for t in tasks if t["status"] == status]
        return tasks[-limit:]
    except Exception as e:
        raise HTTPException(500, str(e))

@app.get("/api/deathpin/log")
def deathpin_log(lines: int = 50):
    log_file = os.path.join(DEATHPIN_DIR, "build_logs", "task_completions.log")
    try:
        with open(log_file, "r", encoding="utf-8") as f:
            all_lines = f.readlines()
        return {"lines": [l.strip() for l in all_lines[-lines:]]}
    except FileNotFoundError:
        return {"lines": []}

@app.post("/api/deathpin/directive")
def send_directive(body: DirectiveCreate):
    directives = []
    if os.path.isfile(DIRECTIVES_FILE):
        try:
            with open(DIRECTIVES_FILE, "r", encoding="utf-8") as f:
                loaded = json.load(f)
            if isinstance(loaded, list):
                directives = loaded
            else:
                logger.warning("directives file is not a list — appending to a fresh list")
        except Exception as e:
            # Parse failure must NOT silently wipe the whole history. Preserve
            # the unreadable file as a .bak so nothing is lost, then append to a
            # fresh list rather than overwriting existing entries blindly.
            logger.warning("directives read failed (%s) — backing up before append", e)
            try:
                shutil.copy2(DIRECTIVES_FILE, DIRECTIVES_FILE + ".bak")
            except Exception:
                pass
    directives.append({
        "message": body.message,
        "priority": body.priority,
        "target_app": body.target_app,
        "created_at": datetime.now().isoformat(),
        "read": False,
    })
    # Atomic write: temp file in the same dir, then os.replace, so a crash
    # mid-write can never leave a truncated (and thus unparseable) file.
    dir_path = os.path.dirname(DIRECTIVES_FILE) or "."
    os.makedirs(dir_path, exist_ok=True)
    tmp_path = None
    try:
        fd, tmp_path = tempfile.mkstemp(dir=dir_path, suffix=".tmp", prefix=".directives_")
        with os.fdopen(fd, "w", encoding="utf-8") as f:
            json.dump(directives, f, indent=2)
        os.replace(tmp_path, DIRECTIVES_FILE)
    except Exception:
        if tmp_path:
            try:
                os.unlink(tmp_path)
            except Exception:
                pass
        raise
    return {"ok": True, "total_directives": len(directives)}

@app.get("/api/deathpin/directives")
def get_directives():
    if not os.path.isfile(DIRECTIVES_FILE):
        return []
    try:
        with open(DIRECTIVES_FILE, "r", encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return []


# ── Dashboard Summary ─────────────────────────────────────────

@app.get("/api/dashboard")
def dashboard(request: Request):
    apps = db().get_all_apps()
    owned = _owned_app_ids(request)
    if owned is not None:
        apps = [a for a in apps if a.id in owned]
    total_open = 0
    app_summaries = []
    for a in apps:
        open_count = db().count_issues(a.id, status="open")
        total_open += open_count
        version = _read_project_version(a) or a.current_version
        app_summaries.append({
            "id": a.id, "name": a.name, "slug": a.slug,
            "app_type": a.app_type, "status": a.status,
            "publish_status": a.publish_status, "current_version": version,
            "open_issues": open_count, "fix_strategy": a.fix_strategy,
            "icon_path": _icon_path_for_client(a),
        })
    return {
        "total_apps": len(apps),
        "total_open_issues": total_open,
        "apps": app_summaries,
    }


# ── Automations ───────────────────────────────────────────────

AUTOMATIONS_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "automations")
AUTOMATIONS_FILE = os.path.join(AUTOMATIONS_DIR, "configs.json")
os.makedirs(AUTOMATIONS_DIR, exist_ok=True)

# ── Process tracking with thread safety ──────────────────────
_proc_lock = threading.Lock()

# Track running automation processes: {app_id: subprocess.Popen}
_running_automations: dict[int, subprocess.Popen] = {}

# Track running task processes: {(app_id, task_id): (subprocess.Popen, deadline_time)}
_running_task_processes: dict[tuple, tuple] = {}

# Track run-once processes: {app_id: subprocess.Popen}
_running_oneshots: dict[int, subprocess.Popen] = {}

# Track chat processes: {thread_id: subprocess.Popen}
_running_chat_procs: dict[int, subprocess.Popen] = {}


def _kill_process_tree(proc: subprocess.Popen, timeout: int = 5):
    """Kill a process and ALL its children (entire tree) using psutil."""
    pid = proc.pid
    try:
        parent = psutil.Process(pid)
        children = parent.children(recursive=True)
        # Kill children first (bottom-up)
        for child in reversed(children):
            try:
                child.kill()
            except (psutil.NoSuchProcess, psutil.AccessDenied):
                pass
        # Then kill parent
        try:
            parent.kill()
        except (psutil.NoSuchProcess, psutil.AccessDenied):
            pass
        # Wait for all to die
        gone, alive = psutil.wait_procs(children + [parent], timeout=timeout)
        # Force kill any survivors
        for p in alive:
            try:
                p.kill()
            except (psutil.NoSuchProcess, psutil.AccessDenied):
                pass
    except psutil.NoSuchProcess:
        pass  # Already dead
    except Exception:
        # Fallback: try basic kill
        try:
            proc.kill()
            proc.wait(timeout=5)
        except Exception:
            pass


def _stop_tracked_proc(proc: subprocess.Popen):
    """Terminate a tracked process and its entire tree."""
    if proc and proc.poll() is None:
        _kill_process_tree(proc)


def _automation_subprocess_env() -> dict:
    """Clean environment for automation subprocesses."""
    env = dict(os.environ)
    for key in list(env.keys()):
        if key.startswith("CODEX_"):
            env.pop(key, None)
    return env


def _load_automation_configs(for_update: bool = False) -> dict:
    return _load_json_store(AUTOMATIONS_FILE, for_update)


def _save_automation_configs(configs: dict):
    _save_json_store(AUTOMATIONS_FILE, configs)


def _load_automation_instructions() -> str:
    """Load general automation instructions from config/automation_claude.md."""
    instructions_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), "config", "automation_claude.md")
    if os.path.isfile(instructions_path):
        try:
            with open(instructions_path, "r", encoding="utf-8") as f:
                return f"\n{f.read().strip()}\n"
        except Exception:
            pass
    return ""


_STUDIO_KEY_RE = re.compile(r"^[a-zA-Z0-9_-]+$")


def _load_studio_knowledge(focus_key: str) -> str:
    """Load Game Studios specialist knowledge for a given focus area.
    focus_key examples: 'visual_audit', 'gameplay_ux', 'code_quality', 'polish_ideas',
    'brainstorm', 'gdd_template', 'specialist_routing', 'consistency_check',
    'tech_debt', 'asset_audit', 'content_audit', 'scope_check', 'perf_profile',
    'art_bible', 'asset_spec'.
    """
    if not _STUDIO_KEY_RE.match(focus_key):
        return ""
    studio_dir = os.path.join(os.path.dirname(os.path.dirname(__file__)), "config", "studio")
    filepath = os.path.join(studio_dir, f"{focus_key}.md")
    if os.path.isfile(filepath):
        try:
            with open(filepath, "r", encoding="utf-8") as f:
                return f"\n{f.read().strip()}\n"
        except Exception:
            pass
    return ""


def _resolve_mcp_config(a, config: dict, project_path_unix: str) -> str:
    """Resolve MCP config path: use per-app MCP servers, fall back to automation config, then app's existing one."""
    # Priority: per-app MCP setting > automation config > app's mcp_config_path
    mcp_servers_list = _get_app_mcp_servers(a.id)
    if not mcp_servers_list:
        mcp_servers_list = config.get("mcp_servers", [])
    if mcp_servers_list:
        mcp_data = _build_mcp_config_file(mcp_servers_list)
        if mcp_data["mcpServers"]:
            mcp_file = os.path.join(a.project_path, "mcp_config.json")
            os.makedirs(os.path.dirname(mcp_file), exist_ok=True)
            with open(mcp_file, "w", encoding="utf-8") as f:
                json.dump(mcp_data, f, indent=2)
            return f"{project_path_unix}/mcp_config.json"
    elif a.mcp_config_path:
        return f"{project_path_unix}/mcp_config.json"
    return ""


def _generate_auto_build_script(a, config: dict) -> str:
    """Generate an auto_build.sh for any app."""
    app_id = str(config["app_id"])
    ai_agent = config.get("ai_agent", "claude")
    interval = config.get("interval_minutes", 10) * 60
    timeout = config.get("max_session_minutes", 18) * 60
    prompt = config.get("prompt", "")
    project_path_unix = to_unix_path(a.project_path)
    project_path_win = a.project_path.replace("/", "\\")
    log_dir = f"{project_path_unix}/auto_build_logs"
    claude_bin = _get_tool_paths()["claude_bin"]
    gemini_bin = _get_tool_paths()["gemini_bin"]
    codex_bin = _get_tool_paths()["codex_bin"]

    # Check if GDD exists
    gdd_path = os.path.join(a.project_path, "gdd.md")
    gdd_section = ""
    if os.path.isfile(gdd_path):
        gdd_section = f"""
IMPORTANT: Read gdd.md in the project root. This is the Game Design Document / App Design Document.
Follow its vision, goals, and specifications when working on tasks or generating ideas.
"""

    art_bible_path = os.path.join(a.project_path, "design", "art-bible.md")
    art_bible_section = ""
    if os.path.isfile(art_bible_path):
        art_bible_section = """
IMPORTANT: Also read design/art-bible.md — the visual identity anchor. Every asset you generate (sprites, UI, backgrounds) MUST match its palette, style, and prohibitions.
"""

    status_contract = f"""
CRITICAL — MANDATORY TASK STATUS CONTRACT (APPLIES TO EVERY TASK YOU PICK):
You MUST follow these steps IN ORDER for EVERY task. Skipping any step is a failure.
1. FIRST ACTION for each task: Open tasklist.json, find the task, set "status" to "in_progress", SAVE THE FILE. Do this BEFORE reading any source code or making any changes.
2. Work on exactly ONE task at a time. Do not start another task until the current one is marked completed or failed.
3. When task is DONE: set "status" to "completed", set "completed_by" to "{ai_agent}", write a concrete summary in "response". SAVE immediately.
4. When task CANNOT be finished: set "status" to "failed", set "completed_by" to "{ai_agent}", explain the blocker in "response". SAVE immediately.
5. NEVER leave a task as "pending" or "in_progress" when moving to another task or ending the run.
6. The tasklist.json file write is MORE IMPORTANT than the code change. If you must choose, update the task status first.
7. CRITICAL — JSON CORRUPTION PREVENTION: When writing tasklist.json:
   - Always read the ENTIRE file first, parse it, modify in memory, then write back
   - After writing, re-read the file and verify it parses as valid JSON
   - If the file is corrupted when you read it (parse error), check for tasklist.json.bak and restore from it
   - NEVER write partial JSON. NEVER use string replacement on JSON — always parse, modify, serialize
   - Ensure no trailing commas in arrays or objects
8. FORBIDDEN ACTIONS — NEVER do any of these:
   - NEVER create backup/restore scripts or hooks for tasklist.json (the system already handles this)
   - NEVER modify .claude/settings.json or install hooks
   - NEVER create shell scripts (.sh, .bat, .py) that modify tasklist.json outside of your direct edits
   - NEVER create cron jobs, scheduled tasks, or file watchers
   - NEVER generate tasks about backing up or restoring tasklist.json
"""

    # --- Weighted random session focus (roll 1-100) ---
    # Load specialist knowledge from Game Studios config/studio/ files
    focus_roll = random.randint(1, 100)
    if focus_roll <= 35:
        session_focus = "VISUAL / ASSET AUDIT"
        studio_knowledge = _load_studio_knowledge("visual_audit")
        session_focus_details = f"""Generate tasks about VISUAL and ASSET issues:
- Cross-reference all files in assets/ directory vs code references. Are all sprites actually loaded?
- Are animations wired up and playing? Or are static fallback sprites shown instead?
- Does the UI fit the target viewport (check project resolution)? Any text overflow or clipping?
- Are there generated assets sitting in assets/ that no code references?
- Do buttons, panels, labels render correctly without overlapping?
- Think like a PLAYER looking at the screen, not a developer reading code.
{studio_knowledge}"""
    elif focus_roll <= 65:
        session_focus = "GAMEPLAY / UX"
        studio_knowledge = _load_studio_knowledge("gameplay_ux")
        session_focus_details = f"""Generate tasks about GAMEPLAY and UX issues:
- Do game mechanics work correctly? State machines in sync?
- Are touch targets at least 48px for mobile?
- Do buttons give visual/audio feedback when pressed?
- Is the game flow logical? Can the player get stuck anywhere?
- Are error messages user-friendly? Are loading states shown?
- Test edge cases: what happens with 0 resources, max level, empty states?
{studio_knowledge}"""
    elif focus_roll <= 85:
        session_focus = "CODE QUALITY"
        studio_knowledge = _load_studio_knowledge("code_quality")
        session_focus_details = f"""Generate tasks about CODE QUALITY:
- Null checks after await, is_instance_valid guards
- Signal cleanup in _exit_tree
- Memory leaks, resource cleanup
- Error handling at system boundaries
{studio_knowledge}"""
    else:
        session_focus = "POLISH / NEW IDEAS"
        studio_knowledge = _load_studio_knowledge("polish_ideas")
        session_focus_details = f"""Generate tasks about POLISH and NEW IDEAS:
- Small quality-of-life improvements
- Performance optimizations (only if measurable)
- Missing juice/feedback (particles, tweens, sound effects)
- Features that would make the game more fun or the app more useful
{studio_knowledge}"""

    if not prompt:
        prompt = f"""You are autonomously working on {a.name} ({a.app_type} project).
Project path: {a.project_path}
{gdd_section}{art_bible_section}
STEP 1 - READ TASKS:
Read tasklist.json in the project root. It has a "tasks" array. Each task has: id, title, description, type, priority, status, response.
Focus on tasks with status "pending". Work on them in this order:
1. Priority "urgent" first
2. Then OLDEST tasks first (lowest ID = oldest = highest priority)
3. Do NOT skip old tasks to work on newer ones
4. DEPENDENCIES: a task may have a "depends_on" list of task ids. SKIP any task whose depends_on contains a task that is not yet "completed" or "built" — work on the blocker first if it is pending, otherwise leave the dependent task alone.

STEP 2 - MARK IN PROGRESS:
Before starting work on a task, update tasklist.json immediately:
- Set "status" to "in_progress" for that task
This lets the mobile app show real-time progress.

STEP 3 - WORK:
For each task, fix the issue / implement the feature / explore the idea.
Write clean, working code. Test and verify your changes.

STEP 4 - UPDATE TASKS:
After completing each task, update tasklist.json:
- Set "status" to "completed"
- Write what you did in the "response" field
- Set "completed_by" to "{ai_agent}"
Do this IMMEDIATELY after each task, not at the end.

STEP 4B - FAILURE HANDLING:
If you start a task but cannot complete it in this run, update tasklist.json immediately:
- Set "status" to "failed"
- Set "completed_by" to "{ai_agent}"
- Write the blocker/error clearly in "response"

STEP 5 - GENERATE NEW TASKS:
After completing existing tasks, generate new tasks based on this session's focus area.
Add them to tasklist.json with status "pending" and a clear title + description.
Generate as many tasks as you see fit — there is no limit. Create every useful task you can identify.

IMPORTANT — TASK PRIORITY RULES (always apply):
- Crashes and build failures are ALWAYS top priority regardless of focus area.
- ALWAYS work on existing pending tasks before generating new ones.
- Work on oldest tasks first (lowest ID).

THIS SESSION'S FOCUS AREA: {session_focus}
{session_focus_details}

STEP 6 - BUILD (if applicable):
If this is a buildable project, attempt a build to verify nothing is broken. Do NOT bump the app version — the deploy pipeline handles version bumping.

REPEAT: The system will call you again after a break. Leave the project in a good state.
"""
    automation_instructions = _load_automation_instructions()
    prompt = f"""{prompt}

{status_contract}
{automation_instructions}
"""

    mcp_config_path = _resolve_mcp_config(a, config, project_path_unix)
    ai_cmd = _build_ai_command(ai_agent, timeout, claude_bin, gemini_bin, codex_bin, project_path_unix, a, mcp_config_path)

    script = f'''#!/bin/bash
# Auto-generated automation for {a.name}
# AI Agent: {ai_agent} | Interval: {config.get("interval_minutes", 10)}min

set +e
trap '' HUP
trap 'echo "STOPPED"; exit 0' INT TERM

PROJECT_DIR="{project_path_unix}"
LOG_DIR="{log_dir}"
CLAUDE_BIN="{claude_bin}"
INTERVAL={interval}

mkdir -p "$LOG_DIR"

SESSION=0
echo "=== AUTOMATION STARTED: {a.name} ({ai_agent}) ==="
echo "=== Interval: {config.get("interval_minutes", 10)}min | Timeout: {config.get("max_session_minutes", 18)}min ==="

while true; do
    SESSION=$((SESSION + 1))
    TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
    LOG_FILE="$LOG_DIR/session_${{SESSION}}_${{TIMESTAMP}}.log"

    echo ""
    echo ">>> SESSION $SESSION started at $(date) <<<"

    # Wait for internet
    while ! curl -s --connect-timeout 5 {get_settings().get("internet_check_url", "https://api.anthropic.com")} > /dev/null 2>&1; do
        echo ">>> No internet. Retrying in 30s... <<<"
        sleep 30
    done

    cd "$PROJECT_DIR"
    PROMPT_FILE=$(mktemp /tmp/{a.slug}_prompt_XXXXXX.txt 2>/dev/null) || PROMPT_FILE="$LOG_DIR/.prompt_tmp.txt"
    cat > "$PROMPT_FILE" << 'ENDPROMPT'
{prompt}
ENDPROMPT

    {ai_cmd}
    EXIT_CODE=${{PIPESTATUS[0]}}
    # Kill orphaned MCP stdio servers (e.g. elevenlabs-mcp) left by claude
    pkill -f "elevenlabs-mcp" 2>/dev/null || true
    rm -f "$PROMPT_FILE"

    echo ">>> SESSION $SESSION finished (exit: $EXIT_CODE) at $(date) <<<"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] Session $SESSION completed (exit: $EXIT_CODE)" >> "$LOG_DIR/completions.log"

    # Fallback: reset any tasks stuck in "in_progress" after AI exit (atomic write)
    python3 -c "
import json, os, sys, tempfile, shutil
from datetime import datetime
tl = os.path.join('$PROJECT_DIR', 'tasklist.json')
if not os.path.isfile(tl) and tl[:1] == '/' and tl[2:3] == '/':
    tl = tl[1] + ':' + tl[2:]  # MSYS /c/... -> c:/... for native Windows python3
if not os.path.isfile(tl):
    sys.exit(0)
try:
    with open(tl, encoding='utf-8') as f:
        data = json.load(f)
except Exception:
    sys.exit(0)
tasks = data.get('tasks', data) if isinstance(data, dict) else data
changed = False
for t in (tasks if isinstance(tasks, list) else tasks.values()):
    if t.get('status') == 'in_progress':
        if $EXIT_CODE != 0:
            t['status'] = 'failed'
            t['response'] = t.get('response', '') or 'AI agent crashed or exited with error (exit code $EXIT_CODE). Check logs.'
        else:
            t['status'] = 'completed'
            if not t.get('response'):
                t['response'] = 'Completed by {ai_agent} (no details provided).'
        t['completed_by'] = '{ai_agent}'
        t['updated_at'] = t['completed_at'] = datetime.now().isoformat()
        changed = True
if changed:
    shutil.copy2(tl, tl + '.bak')
    payload = json.dumps(data, indent=2, ensure_ascii=False)
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(tl), suffix='.tmp')
    with os.fdopen(fd, 'w', encoding='utf-8') as f:
        f.write(payload)
    os.replace(tmp, tl)
" 2>/dev/null || true

    # Handle errors
    if [ "$EXIT_CODE" -ne 0 ]; then
        if grep -qi "rate.limit\\|429\\|overloaded\\|usage.limit" "$LOG_FILE" 2>/dev/null; then
            echo ">>> RATE LIMITED. Waiting 30 min... <<<"
            sleep 1800
            continue
        fi
        echo ">>> FAILED. Retrying in 60s... <<<"
        sleep 60
        continue
    fi

    # Cleanup old logs (keep last 30)
    ls -t "$LOG_DIR"/session_*.log 2>/dev/null | awk 'NR>30' | xargs rm -f 2>/dev/null

    echo ">>> Sleeping ${{INTERVAL}}s until next session... <<<"
    sleep $INTERVAL
done
'''
    return script


def _generate_one_shot_script(a, config: dict) -> str:
    """Generate a single-run script (no loop)."""
    ai_agent = config.get("ai_agent", "claude")
    timeout = config.get("max_session_minutes", 18) * 60
    prompt = config.get("prompt", "")
    project_path_unix = to_unix_path(a.project_path)
    log_dir = f"{project_path_unix}/auto_build_logs"
    claude_bin = _get_tool_paths()["claude_bin"]
    gemini_bin = _get_tool_paths()["gemini_bin"]
    codex_bin = _get_tool_paths()["codex_bin"]

    gdd_path = os.path.join(a.project_path, "gdd.md")
    gdd_section = ""
    if os.path.isfile(gdd_path):
        gdd_section = "\nIMPORTANT: Read gdd.md in the project root for design guidance.\n"

    status_contract = f"""
CRITICAL — MANDATORY TASK STATUS CONTRACT (APPLIES TO EVERY TASK YOU PICK):
You MUST follow these steps IN ORDER for EVERY task. Skipping any step is a failure.
1. FIRST ACTION for each task: Open tasklist.json, find the task, set "status" to "in_progress", SAVE THE FILE. Do this BEFORE reading any source code or making any changes.
2. Work on exactly ONE task at a time. Do not start another task until the current one is marked completed or failed.
3. When task is DONE: set "status" to "completed", set "completed_by" to "{ai_agent}", write a concrete summary in "response". SAVE immediately.
4. When task CANNOT be finished: set "status" to "failed", set "completed_by" to "{ai_agent}", explain the blocker in "response". SAVE immediately.
5. NEVER leave a task as "pending" or "in_progress" when moving to another task or ending the run.
6. The tasklist.json file write is MORE IMPORTANT than the code change. If you must choose, update the task status first.
7. CRITICAL — JSON CORRUPTION PREVENTION: When writing tasklist.json:
   - Always read the ENTIRE file first, parse it, modify in memory, then write back
   - After writing, re-read the file and verify it parses as valid JSON
   - If the file is corrupted when you read it (parse error), check for tasklist.json.bak and restore from it
   - NEVER write partial JSON. NEVER use string replacement on JSON — always parse, modify, serialize
   - Ensure no trailing commas in arrays or objects
8. FORBIDDEN ACTIONS — NEVER do any of these:
   - NEVER create backup/restore scripts or hooks for tasklist.json (the system already handles this)
   - NEVER modify .claude/settings.json or install hooks
   - NEVER create shell scripts (.sh, .bat, .py) that modify tasklist.json outside of your direct edits
   - NEVER create cron jobs, scheduled tasks, or file watchers
   - NEVER generate tasks about backing up or restoring tasklist.json
"""

    # --- Weighted random session focus (roll 1-100) ---
    focus_roll_b = random.randint(1, 100)
    if focus_roll_b <= 35:
        session_focus_b = "VISUAL / ASSET AUDIT"
        _sk = _load_studio_knowledge("visual_audit")
        session_focus_details_b = f"Focus new tasks on: asset-vs-code cross-reference, are all sprites loaded and displaying? UI viewport fit? Text overflow? Think like a player, not a code reviewer.\n{_sk}"
    elif focus_roll_b <= 65:
        session_focus_b = "GAMEPLAY / UX"
        _sk = _load_studio_knowledge("gameplay_ux")
        session_focus_details_b = f"Focus new tasks on: do mechanics work? Touch targets >= 48px? Button feedback? Game flow? Edge cases (0 resources, max level, empty states)?\n{_sk}"
    elif focus_roll_b <= 85:
        session_focus_b = "CODE QUALITY"
        _sk = _load_studio_knowledge("code_quality")
        session_focus_details_b = f"Focus new tasks on: null guards, signal cleanup, memory leaks, error handling. Max 3 code quality tasks.\n{_sk}"
    else:
        session_focus_b = "POLISH / NEW IDEAS"
        _sk = _load_studio_knowledge("polish_ideas")
        session_focus_details_b = f"Focus new tasks on: QoL improvements, missing juice/feedback, performance, fun features.\n{_sk}"

    if not prompt:
        prompt = f"""You are autonomously working on {a.name} ({a.app_type} project).
Project path: {a.project_path}
{gdd_section}
Read tasklist.json, fix pending tasks. Work in this order: urgent first, then oldest (lowest ID) first. Crashes and build failures ALWAYS come first. SKIP any task whose "depends_on" list contains a task id that is not yet "completed" or "built" — work on the blocker first if it is pending.
Before starting each task, set its "status" to "in_progress" in tasklist.json immediately.
After completing each task, set "status" to "completed", write what you did in "response", and set "completed_by" to "{ai_agent}".
If you cannot complete a task you started, set "status" to "failed", set "completed_by" to "{ai_agent}", and explain why in "response".
ONLY generate new tasks if fewer than 5 pending tasks remain. If generating: 3-5 new tasks. SESSION FOCUS: {session_focus_b}. {session_focus_details_b}
Never generate more than 1 code-quality task (null checks, signal cleanup) per session. ALWAYS prioritize existing tasks over creating new ones."""
    automation_instructions = _load_automation_instructions()
    prompt = f"""{prompt}

{status_contract}
{automation_instructions}
"""

    mcp_config_path = _resolve_mcp_config(a, config, project_path_unix)
    ai_cmd = _build_ai_command(ai_agent, timeout, claude_bin, gemini_bin, codex_bin, project_path_unix, a, mcp_config_path)

    return f'''#!/bin/bash
# One-shot run for {a.name} ({ai_agent})
set +e
PROJECT_DIR="{project_path_unix}"
LOG_DIR="{log_dir}"
mkdir -p "$LOG_DIR"
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
LOG_FILE="$LOG_DIR/oneshot_${{TIMESTAMP}}.log"
PROMPT_FILE=$(mktemp /tmp/{a.slug}_prompt_XXXXXX.txt 2>/dev/null) || PROMPT_FILE="$LOG_DIR/.prompt_tmp.txt"
cd "$PROJECT_DIR"
cat > "$PROMPT_FILE" << 'ENDPROMPT'
{prompt}
ENDPROMPT
echo "[$(date '+%Y-%m-%d %H:%M:%S')] One-shot run started ({ai_agent})" >> "$LOG_DIR/completions.log"
{ai_cmd}
EXIT_CODE=${{PIPESTATUS[0]}}
# Kill orphaned MCP stdio servers (e.g. elevenlabs-mcp) left by claude
pkill -f "elevenlabs-mcp" 2>/dev/null || true
rm -f "$PROMPT_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] One-shot run completed (exit: $EXIT_CODE)" >> "$LOG_DIR/completions.log"

# Fallback: reset any tasks stuck in "in_progress" after AI exit (atomic write)
python3 -c "
import json, os, sys, tempfile, shutil
from datetime import datetime
tl = os.path.join('$PROJECT_DIR', 'tasklist.json')
if not os.path.isfile(tl) and tl[:1] == '/' and tl[2:3] == '/':
    tl = tl[1] + ':' + tl[2:]  # MSYS /c/... -> c:/... for native Windows python3
if not os.path.isfile(tl):
    sys.exit(0)
try:
    with open(tl, encoding='utf-8') as f:
        data = json.load(f)
except Exception:
    sys.exit(0)
tasks = data.get('tasks', data) if isinstance(data, dict) else data
changed = False
for t in (tasks if isinstance(tasks, list) else tasks.values()):
    if t.get('status') == 'in_progress':
        if $EXIT_CODE != 0:
            t['status'] = 'failed'
            t['response'] = t.get('response', '') or 'AI agent crashed or exited with error (exit code $EXIT_CODE). Check logs.'
        else:
            t['status'] = 'completed'
            if not t.get('response'):
                t['response'] = 'Completed by {ai_agent} (no details provided).'
        t['completed_by'] = '{ai_agent}'
        t['updated_at'] = t['completed_at'] = datetime.now().isoformat()
        changed = True
if changed:
    shutil.copy2(tl, tl + '.bak')
    payload = json.dumps(data, indent=2, ensure_ascii=False)
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(tl), suffix='.tmp')
    with os.fdopen(fd, 'w', encoding='utf-8') as f:
        f.write(payload)
    os.replace(tmp, tl)
" 2>/dev/null || true
'''


def _generate_task_script(a, config: dict, task: dict) -> str:
    """Generate a script to work on a specific task."""
    ai_agent = config.get("ai_agent", "claude")
    timeout = config.get("max_session_minutes", 18) * 60
    project_path_unix = to_unix_path(a.project_path)
    log_dir = f"{project_path_unix}/auto_build_logs"
    claude_bin = _get_tool_paths()["claude_bin"]
    gemini_bin = _get_tool_paths()["gemini_bin"]
    codex_bin = _get_tool_paths()["codex_bin"]
    task_id = task.get("id", 0)
    # NOTE: task_title/task_desc are attacker-influenced (mobile POST). They are
    # NEVER interpolated into shell command positions. task_title is passed to
    # the script via the TASK_TITLE env var (bash does not re-parse variable
    # VALUES for command substitution). task_desc rides inside the prompt, which
    # is written to a server-controlled file below and read by the script — so
    # no shell metacharacter in either can ever execute.
    task_title = task.get("title", "")
    task_desc = task.get("description", "")
    task_type = task.get("type", "issue")
    is_idea_generation_task = (
        "idea" in f"{task.get('title', '')} {task.get('description', '')}".lower()
        and "generate" in f"{task.get('title', '')} {task.get('description', '')}".lower()
    )

    gdd_path = os.path.join(a.project_path, "gdd.md")
    gdd_section = ""
    if os.path.isfile(gdd_path):
        gdd_section = "\nIMPORTANT: Read gdd.md in the project root for design guidance.\n"

    art_bible_path = os.path.join(a.project_path, "design", "art-bible.md")
    art_bible_section = ""
    if os.path.isfile(art_bible_path):
        art_bible_section = "\nIMPORTANT: Also read design/art-bible.md for visual direction before generating any asset.\n"

    idea_generation_rules = ""
    if is_idea_generation_task:
        brainstorm_knowledge = _load_studio_knowledge("brainstorm")
        idea_generation_rules = f"""
5. This task explicitly asks to generate ideas. You MUST append each generated idea as a NEW task entry in tasklist.json:
   - "type": "idea"
   - "status": "pending"
   - Include clear "title" and "description"
   - Assign incremental unique "id" values
   - Do not only write a summary in response; the ideas must exist as separate task objects.
6. Use this Game Studio brainstorming framework for higher quality ideas:
{brainstorm_knowledge}
7. Every idea must connect to the core loop or directly improve retention/engagement. No feature creep."""

    coding_rules_section = ""
    if not is_idea_generation_task:
        code_quality_knowledge = _load_studio_knowledge("code_quality")
        if code_quality_knowledge.strip():
            coding_rules_section = f"""

CODING RULES — APPLY WHILE WRITING, NOT AFTER:
Follow these standards as you write code. Do NOT write code and plan to fix it in a later review — write it correctly the first time.
{code_quality_knowledge}"""

    prompt = f"""You are working on {a.name} ({a.app_type} project).
Project path: {a.project_path}
{gdd_section}{art_bible_section}
YOU HAVE ONE SPECIFIC TASK TO DO:

Task #{task_id}: {task_title}
Type: {task_type}
Description: {task_desc}

INSTRUCTIONS:
1. Focus ONLY on this specific task. Do not work on other tasks.
2. Fix/implement what is described above.
3. If completed, update tasklist.json:
   - Find the task with id={task_id}
   - Set "status" to "completed"
   - Write what you did in the "response" field
   - Set "completed_by" to "{ai_agent}"
4. If you cannot complete this task, update tasklist.json:
   - Find the task with id={task_id}
   - Set "status" to "failed"
   - Write blocker/error details in the "response" field
   - Set "completed_by" to "{ai_agent}"
5. Do not leave this task in "in_progress" at the end of the run.
6. Run appropriate lightweight checks for the change. If a build is needed, request it through the AGB build pipeline, which owns gpu_lane scheduling and version changes. Never start Flutter, Godot, Unity or Gradle builds directly. Report the pipeline's actual result; a timeout or a recent artifact alone is not proof of success. Do not wait synchronously for another pipeline build when this agent is already running inside a build's repair step.
7. If this task is too large to finish in one session: FIRST create the sub-tasks as new entries in tasklist.json with status "pending" and SAVE. THEN mark this task "divided" with response listing the sub-task IDs. Sub-tasks MUST exist before marking divided.{idea_generation_rules}{coding_rules_section}"""
    automation_instructions = _load_automation_instructions()
    prompt = f"""{prompt}

{automation_instructions}
"""

    mcp_config_path = _resolve_mcp_config(a, config, project_path_unix)
    ai_cmd = _build_ai_command(ai_agent, timeout, claude_bin, gemini_bin, codex_bin, project_path_unix, a, mcp_config_path)

    # Write the prompt to a server-controlled file rather than embedding it in a
    # heredoc. A task description containing a line equal to the heredoc
    # delimiter (or shell metacharacters) can never break out of a file we wrote
    # ourselves. The path contains only the slug + task id — no user data.
    prompt_file_path = os.path.join(AUTOMATIONS_DIR, f"{a.slug}_task_{task_id}.prompt.txt")
    os.makedirs(AUTOMATIONS_DIR, exist_ok=True)
    with open(prompt_file_path, "w", newline="\n", encoding="utf-8") as pf:
        pf.write(prompt)
    prompt_file_unix = to_unix_path(prompt_file_path)

    return f'''#!/bin/bash
# Task-specific run for {a.name}: Task #{task_id} ({ai_agent})
set +e
PROJECT_DIR="{project_path_unix}"
LOG_DIR="{log_dir}"
mkdir -p "$LOG_DIR"
TIMESTAMP=$(date '+%Y%m%d_%H%M%S')
LOG_FILE="$LOG_DIR/task_{task_id}_${{TIMESTAMP}}.log"
# Prompt is pre-written server-side (no heredoc) so task text can't inject shell.
PROMPT_FILE="{prompt_file_unix}"
cd "$PROJECT_DIR"
# Task title comes from the TASK_TITLE env var set by the launcher; expanding a
# variable value never triggers command substitution, so this is injection-safe.
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Task #{task_id} run started ({ai_agent}): $TASK_TITLE" >> "$LOG_DIR/completions.log"
{ai_cmd}
EXIT_CODE=${{PIPESTATUS[0]}}
# Kill orphaned MCP stdio servers (e.g. elevenlabs-mcp) left by claude
pkill -f "elevenlabs-mcp" 2>/dev/null || true
rm -f "$PROMPT_FILE"
echo "[$(date '+%Y-%m-%d %H:%M:%S')] Task #{task_id} run completed (exit: $EXIT_CODE)" >> "$LOG_DIR/completions.log"

# Fallback: if AI failed to update tasklist.json, mark task as failed (atomic write)
python3 -c "
import json, os, sys, tempfile, shutil
from datetime import datetime
tl = os.path.join('$PROJECT_DIR', 'tasklist.json')
if not os.path.isfile(tl) and tl[:1] == '/' and tl[2:3] == '/':
    tl = tl[1] + ':' + tl[2:]  # MSYS /c/... -> c:/... for native Windows python3
if not os.path.isfile(tl):
    sys.exit(0)
try:
    with open(tl, encoding='utf-8') as f:
        data = json.load(f)
except Exception:
    sys.exit(0)
tasks = data.get('tasks', data) if isinstance(data, dict) else data
changed = False
for t in (tasks if isinstance(tasks, list) else tasks.values()):
    if t.get('id') == {task_id} and t.get('status') == 'in_progress':
        if $EXIT_CODE != 0:
            t['status'] = 'failed'
            t['response'] = 'AI agent exited with error (exit code $EXIT_CODE). Check logs.'
        else:
            t['status'] = 'completed'
            if not t.get('response'):
                t['response'] = 'Completed by {ai_agent} (no details provided).'
        t['completed_by'] = '{ai_agent}'
        t['updated_at'] = t['completed_at'] = datetime.now().isoformat()
        changed = True
        break
if changed:
    shutil.copy2(tl, tl + '.bak')
    payload = json.dumps(data, indent=2, ensure_ascii=False)
    fd, tmp = tempfile.mkstemp(dir=os.path.dirname(tl), suffix='.tmp')
    with os.fdopen(fd, 'w', encoding='utf-8') as f:
        f.write(payload)
    os.replace(tmp, tl)
" 2>/dev/null || true
'''


def _build_ai_command(ai_agent: str, timeout: int, claude_bin: str, gemini_bin: str, codex_bin: str, project_path_unix: str, a, mcp_config_path: str = "") -> str:
    """Build the AI command string for any agent."""
    mcp_flag = f'--mcp-config "{mcp_config_path}"' if mcp_config_path else ""
    aider_bin = _get_tool_paths()["aider_bin"]
    local_model = "ollama/qwen2.5-coder:7b"

    if ai_agent == "claude":
        return f'''timeout --kill-after=30 {timeout} "{claude_bin}" \\
        -p \\
        --dangerously-skip-permissions \\
        --verbose \\
        {mcp_flag} \\
        < "$PROMPT_FILE" \\
        2>&1 | tee "$LOG_FILE"'''
    elif ai_agent == "gemini":
        return f'''GEMINI_NO_EXTENSIONS=1 timeout {timeout} "{gemini_bin}" \\
        -p "$(cat "$PROMPT_FILE")" \\
        --sandbox=off \\
        --yolo \\
        2>&1 | tee "$LOG_FILE"'''
    elif ai_agent == "codex":
        return f'''timeout {timeout} "{codex_bin}" \\
        exec \\
        -s danger-full-access \\
        -c approval_policy="never" \\
        --skip-git-repo-check \\
        -C "{project_path_unix}" \\
        "$(cat "$PROMPT_FILE")" \\
        2>&1 | tee "$LOG_FILE"'''
    elif ai_agent == "local":
        ollama_url = get_settings().get("ollama_url", "http://localhost:11434")
        return f'''export OLLAMA_API_BASE="{ollama_url}" && \\
        timeout {timeout} "{aider_bin}" \\
        --model {local_model} \\
        --message "$(cat "$PROMPT_FILE")" \\
        --yes-always \\
        --no-git \\
        --no-show-release-notes \\
        --no-show-model-warnings \\
        --no-pretty \\
        --no-fancy-input \\
        2>&1 | tee "$LOG_FILE"'''
    else:
        return f'echo "Unknown AI agent: {ai_agent}" | tee "$LOG_FILE"'


@app.get("/api/automations")
def list_automations(request: Request):
    configs = _load_automation_configs()
    owned = _owned_app_ids(request)
    result = []
    for app_id_str, config in configs.items():
        app_id = int(app_id_str)
        if owned is not None and app_id not in owned:
            continue
        a = db().get_app(app_id)
        running = app_id in _running_automations and _running_automations[app_id].poll() is None
        result.append({
            "app_id": app_id,
            "app_name": a.name if a else "Unknown",
            "app_type": a.app_type if a else "",
            "ai_agent": config.get("ai_agent", "claude"),
            "interval_minutes": config.get("interval_minutes", 10),
            "max_session_minutes": config.get("max_session_minutes", 18),
            "prompt_preview": config.get("prompt", "")[:100],
            "mcp_servers": config.get("mcp_servers", []),
            "running": running,
        })
    return result


def _refuse_member_mcp(request: Request, mcp_servers) -> None:
    """MCP servers carry the admin's paid API keys; only an admin attaches them."""
    if mcp_servers and not _current_user(request).is_admin:
        raise HTTPException(403, "Admin only: mcp_servers")


@app.post("/api/automations")
def create_automation(body: AutomationCreate, request: Request):
    a = _require_own_app(request, body.app_id)
    _refuse_member_mcp(request, body.mcp_servers)

    configs = _load_automation_configs(for_update=True)
    config = {
        "app_id": body.app_id,
        "ai_agent": body.ai_agent,
        "interval_minutes": body.interval_minutes,
        "prompt": body.prompt,
        "max_session_minutes": body.max_session_minutes,
        "mcp_servers": body.mcp_servers or [],
        "created_at": datetime.now().isoformat(),
    }
    configs[str(body.app_id)] = config
    _save_automation_configs(configs)

    # Generate the script
    script = _generate_auto_build_script(a, config)
    script_path = os.path.join(AUTOMATIONS_DIR, f"{a.slug}_auto.sh")
    with open(script_path, "w", newline="\n", encoding="utf-8") as f:
        f.write(script)

    # Save script path to app
    db().update_app(body.app_id, automation_script_path=script_path)

    return {"ok": True, "script_path": script_path}


@app.patch("/api/automations/{app_id}")
def update_automation(app_id: int, body: AutomationUpdate, request: Request):
    _refuse_member_mcp(request, body.mcp_servers)
    configs = _load_automation_configs(for_update=True)
    key = str(app_id)
    if key not in configs:
        raise HTTPException(404, "Automation not found")

    updates = {k: v for k, v in body.model_dump().items() if v is not None}
    configs[key].update(updates)
    _save_automation_configs(configs)

    # Regenerate script
    a = db().get_app(app_id)
    if a:
        script = _generate_auto_build_script(a, configs[key])
        script_path = os.path.join(AUTOMATIONS_DIR, f"{a.slug}_auto.sh")
        with open(script_path, "w", newline="\n", encoding="utf-8") as f:
            f.write(script)

    return {"ok": True}


def _cmdline_names(cmdline: str, name: str, whole: bool = True) -> bool:
    """True when `cmdline` names exactly this script or folder.

    A plain substring test stopped the wrong work: "idle_auto.sh" is inside
    "hot_idle_auto.sh", and the folder "Snake" is the start of "Snake Arcade".
    `whole=False`: `name` is a prefix ("snake_task_"), anything may follow."""
    if not name:
        return False
    start = "" if name[0] in "/\\" else r"(?<![\w-])"
    end = r"(?=$|[/\\'\"]|\s*(?:&&|;|\|)|\s+-)" if whole else ""
    return re.search(start + re.escape(name) + end, cmdline) is not None


def _kill_script_processes(script_name: str, whole: bool = True):
    """Kill all processes whose command line names this script (or folder).

    Never this server, nor what started it: AGB's own project folder is in the
    server's command line, so cancelling a build of AGB itself used to take the
    server down together with every other game's build."""
    if not script_name:
        return
    try:
        protected = {os.getpid()} | {p.pid for p in psutil.Process().parents()}
        for proc in psutil.process_iter(["pid", "cmdline"]):
            try:
                if proc.pid in protected:
                    continue
                cmdline = " ".join(proc.info.get("cmdline") or [])
                if _cmdline_names(cmdline, script_name, whole):
                    children = proc.children(recursive=True)
                    for child in reversed(children):
                        if child.pid in protected:
                            continue
                        try:
                            child.kill()
                        except (psutil.NoSuchProcess, psutil.AccessDenied):
                            pass
                    proc.kill()
            except (psutil.NoSuchProcess, psutil.AccessDenied):
                pass
    except Exception:
        pass


@app.post("/api/automations/{app_id}/start")
def start_automation(app_id: int):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")

    configs = _load_automation_configs()
    key = str(app_id)
    if key not in configs:
        raise HTTPException(404, "No automation configured. Create one first.")

    script_name = f"{a.slug}_auto.sh"
    script_path = os.path.join(AUTOMATIONS_DIR, script_name)
    if not os.path.isfile(script_path):
        raise HTTPException(404, "Script not found. Recreate automation.")

    with _proc_lock:
        # Kill any existing instances of this script first (prevents duplication)
        _kill_script_processes(script_name)

        # Also kill tracked process if it exists
        if app_id in _running_automations:
            _stop_tracked_proc(_running_automations[app_id])
            del _running_automations[app_id]

        # Kill any tracked one-shot for this app too
        if app_id in _running_oneshots:
            _stop_tracked_proc(_running_oneshots[app_id])
            del _running_oneshots[app_id]

        # Launch via Git Bash
        bash_exe = _get_tool_paths()["bash_exe"]
        script_unix = to_unix_path(script_path)
        proc = subprocess.Popen(
            [bash_exe, "-l", "-c", f"cd {shlex.quote(to_unix_path(a.project_path))} && {shlex.quote(script_unix)}"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            env=_automation_subprocess_env(),
            creationflags=subprocess.CREATE_NEW_PROCESS_GROUP if os.name == "nt" else 0,
        )
        _running_automations[app_id] = proc  # Track immediately under lock

    return {"ok": True, "pid": proc.pid}


@app.post("/api/automations/{app_id}/stop")
def stop_automation(app_id: int):
    a = db().get_app(app_id)
    script_name = f"{a.slug}_auto.sh" if a else None

    with _proc_lock:
        # Kill tracked automation process (entire tree)
        if app_id in _running_automations:
            _stop_tracked_proc(_running_automations.pop(app_id))

        # Kill tracked one-shot process
        if app_id in _running_oneshots:
            _stop_tracked_proc(_running_oneshots.pop(app_id))

        # Kill any running task processes for this app (entire tree)
        for key in [k for k in _running_task_processes if k[0] == app_id]:
            proc, _ = _running_task_processes.pop(key, (None, None))
            _stop_tracked_proc(proc)

    # Also kill any orphaned instances by script name (outside lock - may be slow)
    if script_name:
        _kill_script_processes(script_name)
        # Also kill one-shot script orphans
        _kill_script_processes(script_name.replace("_auto.sh", "_oneshot.sh"))
        # Kill task script orphans
        _kill_script_processes(f"{a.slug}_task_" if a else "", whole=False)

    # Kill any processes referencing this app's project path (catches claude, godot, timeout children)
    if a and a.project_path:
        _kill_script_processes(a.project_path.replace("\\", "/"))
        _kill_script_processes(a.project_path.replace("/", "\\"))

    return {"ok": True}


@app.delete("/api/automations/{app_id}")
def delete_automation(app_id: int):
    # Stop if running
    stop_automation(app_id)

    configs = _load_automation_configs(for_update=True)
    key = str(app_id)
    if key in configs:
        del configs[key]
        _save_automation_configs(configs)

    # Remove script
    a = db().get_app(app_id)
    if a:
        script_path = os.path.join(AUTOMATIONS_DIR, f"{a.slug}_auto.sh")
        if os.path.isfile(script_path):
            os.remove(script_path)

    return {"ok": True}


@app.post("/api/automations/{app_id}/run-once")
def run_once_automation(app_id: int):
    """Run a single automation session (non-recurring)."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")

    configs = _load_automation_configs()
    key = str(app_id)
    if key not in configs:
        raise HTTPException(404, "No automation configured. Create one first.")

    script_path = os.path.join(AUTOMATIONS_DIR, f"{a.slug}_auto.sh")
    if not os.path.isfile(script_path):
        raise HTTPException(404, "Script not found. Recreate automation.")

    # Generate a one-shot script (same prompt but no loop)
    config = configs[key]
    one_shot = _generate_one_shot_script(a, config)
    one_shot_path = os.path.join(AUTOMATIONS_DIR, f"{a.slug}_oneshot.sh")
    with open(one_shot_path, "w", newline="\n", encoding="utf-8") as f:
        f.write(one_shot)

    bash_exe = _get_tool_paths()["bash_exe"]
    script_unix = to_unix_path(one_shot_path)

    with _proc_lock:
        # Kill existing one-shot if still running
        if app_id in _running_oneshots:
            _stop_tracked_proc(_running_oneshots.pop(app_id))

        proc = subprocess.Popen(
            [bash_exe, "-l", "-c", f"cd {shlex.quote(to_unix_path(a.project_path))} && {shlex.quote(script_unix)}"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            env=_automation_subprocess_env(),
            creationflags=subprocess.CREATE_NEW_PROCESS_GROUP if os.name == "nt" else 0,
        )
        _running_oneshots[app_id] = proc  # Track immediately

    # Cleanup thread: remove from tracking when process finishes naturally
    def _oneshot_cleanup(aid, p):
        try:
            p.wait()
        except Exception:
            pass
        with _proc_lock:
            if _running_oneshots.get(aid) is p:
                del _running_oneshots[aid]
    threading.Thread(target=_oneshot_cleanup, args=(app_id, proc), daemon=True).start()

    return {"ok": True, "pid": proc.pid, "message": f"One-time run started for {a.name}"}


@app.post("/api/apps/{app_id}/tasks/{task_id}/run")
def run_specific_task(app_id: int, task_id: int):
    """Run AI on a specific task from tasklist.json."""
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")

    # Get automation config or use defaults
    configs = _load_automation_configs()
    key = str(app_id)
    config = dict(configs.get(key, {
        "app_id": app_id,
        "ai_agent": a.fix_strategy or "claude",
        "interval_minutes": 10,
        "max_session_minutes": 60,
        "prompt": "",
        "mcp_servers": [],
    }))
    # Use per-app MCP servers
    app_mcp = _get_app_mcp_servers(app_id)
    if app_mcp:
        config["mcp_servers"] = app_mcp

    def _start(tasks):
        task = next((t for t in tasks if t.get("id") == task_id), None)
        if not task:
            raise HTTPException(404, f"Task {task_id} not found")
        unmet = _unmet_dependencies(task, tasks)
        if unmet:
            raise HTTPException(409, "Task {} is blocked by unfinished task(s): {}".format(
                task_id, ", ".join(f"#{d}" for d in unmet)))
        # Set task status to in_progress immediately so mobile UI reflects it
        previous_status = task.get("status", "")
        task["status"] = "in_progress"
        _stamp_task_status_change(task, previous_status)
        return tasks, task

    task = _mutate_tasklist(a, _start)

    one_shot = _generate_task_script(a, config, task)
    script_name = f"{a.slug}_task_{task_id}.sh"
    one_shot_path = os.path.join(AUTOMATIONS_DIR, script_name)
    with open(one_shot_path, "w", newline="\n", encoding="utf-8") as f:
        f.write(one_shot)

    bash_exe = _get_tool_paths()["bash_exe"]
    script_unix = to_unix_path(one_shot_path)

    with _proc_lock:
        # Kill existing task process for this task if still running
        task_key = (app_id, task_id)
        if task_key in _running_task_processes:
            old_proc, _ = _running_task_processes.pop(task_key)
            _stop_tracked_proc(old_proc)

        # Pass the (attacker-influenced) task title through the environment, not
        # the script body — variable values are never re-parsed for command
        # substitution, so no shell metacharacter in the title can execute.
        task_env = _automation_subprocess_env()
        task_env["TASK_TITLE"] = task.get("title", "")
        proc = subprocess.Popen(
            [bash_exe, "-l", "-c", f"cd {shlex.quote(to_unix_path(a.project_path))} && {shlex.quote(script_unix)}"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            env=task_env,
            creationflags=subprocess.CREATE_NEW_PROCESS_GROUP if os.name == "nt" else 0,
        )

        # Track immediately under lock
        timeout_secs = config.get("max_session_minutes", 18) * 60
        deadline = time.time() + timeout_secs + 120  # 2 min grace beyond timeout
        _running_task_processes[task_key] = (proc, deadline)

    # Spawn watchdog thread to kill if it exceeds deadline
    # Capture script_name by value to avoid closure bug
    def _watchdog(key, p, dl, sname):
        try:
            remaining = dl - time.time()
            if remaining > 0:
                p.wait(timeout=remaining)
        except subprocess.TimeoutExpired:
            logger.warning("task run %s went over its time limit: killing", key)
        except Exception as e:
            logger.warning("task run %s: watchdog error: %s", key, e)
        try:
            overran = p.poll() is None
            if overran:
                _kill_process_tree(p)
                _kill_script_processes(sname)
            with _proc_lock:
                replaced = _running_task_processes.get(key, (p,))[0] is not p
            # A run that was killed (time limit, or "Stop" on the phone) never
            # reached its own in_progress->failed step, so free the task here.
            if not replaced:
                _reset_task_after_kill(key[0], key[1],
                                       "[killed: run exceeded its time limit]" if overran
                                       else "[stopped: the run ended before the task was finished]")
        except Exception as e:
            logger.warning("task run %s: cleanup failed: %s", key, e)
        finally:
            with _proc_lock:
                if _running_task_processes.get(key, (None,))[0] is p:
                    _running_task_processes.pop(key, None)
    threading.Thread(target=_watchdog, args=(task_key, proc, deadline, script_name), daemon=True).start()

    return {"ok": True, "pid": proc.pid, "task_id": task_id, "message": f"Running task: {task.get('title', '')}"}


@app.get("/api/automations/{app_id}/status")
def automation_status(app_id: int):
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")

    with _proc_lock:
        running = app_id in _running_automations and _running_automations[app_id].poll() is None
        pid = _running_automations[app_id].pid if running else None

        # Check for running task processes
        running_tasks = []
        for key, (proc, deadline) in list(_running_task_processes.items()):
            if key[0] == app_id and proc.poll() is None:
                running_tasks.append({"task_id": key[1], "pid": proc.pid})

        # Check for running one-shot
        oneshot_running = app_id in _running_oneshots and _running_oneshots[app_id].poll() is None

    # Read completion log (outside lock - file I/O)
    log_dir = os.path.join(a.project_path, "auto_build_logs")
    log_lines = []
    comp_log = os.path.join(log_dir, "completions.log")
    if os.path.isfile(comp_log):
        try:
            with open(comp_log, "r", encoding="utf-8") as f:
                log_lines = [l.strip() for l in f.readlines()[-20:]]
        except Exception:
            pass

    return {
        "app_id": app_id,
        "running": running or oneshot_running,
        "pid": pid,
        "running_tasks": running_tasks,
        "log": log_lines,
    }


# ── Server Reset ──────────────────────────────────────────────

@app.post("/api/reset")
def reset_server():
    """Stop all automations and restart the server process."""
    stopped = []
    for app_id in list(_running_automations.keys()):
        try:
            stop_automation(app_id)
            stopped.append(app_id)
        except Exception:
            pass

    with _proc_lock:
        # Kill all running task processes (tree kill)
        for key in list(_running_task_processes.keys()):
            proc, _ = _running_task_processes.pop(key, (None, None))
            _stop_tracked_proc(proc)

        # Kill all running one-shot processes (tree kill)
        for app_id in list(_running_oneshots.keys()):
            _stop_tracked_proc(_running_oneshots.pop(app_id))

        # Kill all running chat processes (tree kill)
        for tid in list(_running_chat_procs.keys()):
            _stop_tracked_proc(_running_chat_procs.pop(tid))

    # Schedule server exit after response is sent (bat loop will restart it)
    def _shutdown():
        time.sleep(1)
        os.kill(os.getpid(), signal.SIGTERM)
    threading.Thread(target=_shutdown, daemon=True).start()

    return {
        "ok": True,
        "message": f"Server restarting. Stopped {len(stopped)} automation(s).",
        "stopped_automations": stopped,
    }


# ── Agent Chat ────────────────────────────────────────────────

class ChatRequest(BaseModel):
    question: str
    agent: str = "claude"  # claude|gemini|codex|local
    app_id: Optional[int] = None
    context: Optional[str] = None  # app context from mobile client
    session_id: Optional[str] = None  # CLI session ID for --resume
    history: Optional[list] = None  # Compacted conversation context on session reset
    model: Optional[str] = None  # model override (e.g. "sonnet", "opus")
    timeout: Optional[int] = None  # timeout in seconds (default 120)


@app.post("/api/chat")
def agent_chat(body: ChatRequest):
    """Ask an AI agent a question, optionally scoped to an app."""
    context = ""
    project_path = None

    if body.app_id:
        a = db().get_app(body.app_id)
        if a:
            project_path = a.project_path
            context = f"You are answering questions about {a.name} ({a.app_type} project at {a.project_path}).\n"
            gdd_path = os.path.join(a.project_path, "gdd.md")
            if os.path.isfile(gdd_path):
                try:
                    with open(gdd_path, "r", encoding="utf-8") as f:
                        gdd = f.read().strip()
                    if gdd:
                        context += f"\nProject design document:\n{gdd}\n"
                except Exception:
                    pass

            # Auto-route specialist knowledge based on question keywords
            question_lower = body.question.lower()
            specialist_keys = []
            if any(w in question_lower for w in ["visual", "art", "sprite", "ui", "layout", "asset", "icon", "animation"]):
                specialist_keys.append("visual_audit")
            if any(w in question_lower for w in ["gameplay", "mechanic", "ux", "flow", "player", "loop", "design", "feature"]):
                specialist_keys.append("gameplay_ux")
            if any(w in question_lower for w in ["code", "bug", "crash", "performance", "refactor", "architecture", "memory"]):
                specialist_keys.append("code_quality")
            if any(w in question_lower for w in ["polish", "juice", "sound", "audio", "economy", "balance", "reward", "monetiz"]):
                specialist_keys.append("polish_ideas")
            if any(w in question_lower for w in ["idea", "brainstorm", "concept", "new game", "new app"]):
                specialist_keys.append("brainstorm")
            if any(w in question_lower for w in ["gdd", "design doc", "document"]):
                specialist_keys.append("gdd_template")

            if specialist_keys:
                specialist_ctx = "\n".join(_load_studio_knowledge(k) for k in specialist_keys[:2])  # max 2 to save context
                context += f"\n## Specialist Knowledge (Game Studio):\n{specialist_ctx}\n"

    # Append client-provided context if available
    if body.context:
        context += f"\n{body.context}\n"

    agent = body.agent.lower()
    claude_bin = _get_tool_paths()["claude_bin"]
    gemini_bin = _get_tool_paths()["gemini_bin"]
    codex_bin = _get_tool_paths()["codex_bin"]
    bash_exe = _get_tool_paths()["bash_exe"]
    timeout = body.timeout if hasattr(body, 'timeout') and body.timeout else 120

    clean_env = {
        k: v
        for k, v in os.environ.items()
        if k != "CLAUDECODE" and not k.startswith("CODEX_")
    }

    if body.session_id:
        # Resuming existing session — just send the question
        prompt_text = body.question
    else:
        # New session — include context and compacted history if available
        history_block = ""
        if body.history:
            lines = [f"{'User' if m.get('role')=='user' else 'Assistant'}: {m.get('content','')}"
                     for m in body.history]
            history_block = f"\nRecent conversation context:\n" + "\n".join(lines) + "\n"
        prompt_text = f"{context}{history_block}\nUser question: {body.question}\n\nAnswer concisely and helpfully. Do NOT make code changes unless explicitly asked."

    proc = None
    track_id = threading.current_thread().ident  # unique per request thread

    try:
        if agent == "claude":
            cmd_parts = [f'"{claude_bin}" -p --output-format json']
            if body.model:
                cmd_parts.append(f'--model {shlex.quote(body.model)}')
            if body.session_id:
                cmd_parts.append(f'--resume {shlex.quote(body.session_id)}')
            if project_path:
                pp_unix = to_unix_path(project_path)
                cmd_parts.append(f'--add-dir {shlex.quote(pp_unix)}')
            full_cmd = " ".join(cmd_parts)
            proc = subprocess.Popen(
                [bash_exe, "-l", "-c", full_cmd],
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                env=clean_env,
                creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
            )
            with _proc_lock:
                _running_chat_procs[track_id] = proc
            stdout, _ = proc.communicate(input=prompt_text.encode("utf-8"), timeout=timeout)

        elif agent == "gemini":
            cmd_parts = [f'"{gemini_bin}" -p --output-format json']
            if body.session_id:
                cmd_parts.append(f'--resume {shlex.quote(body.session_id)}')
            if project_path:
                pp_unix = to_unix_path(project_path)
                cmd_parts.append(f'--include-directories {shlex.quote(pp_unix)}')
            full_cmd = " ".join(cmd_parts)
            proc = subprocess.Popen(
                [bash_exe, "-l", "-c", full_cmd],
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                env=clean_env,
                creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
            )
            with _proc_lock:
                _running_chat_procs[track_id] = proc
            stdout, _ = proc.communicate(input=prompt_text.encode("utf-8"), timeout=timeout)

        elif agent == "codex":
            cmd_parts = [f'"{codex_bin}" exec -s danger-full-access -c approval_policy="never" --skip-git-repo-check']
            if project_path:
                pp_unix = to_unix_path(project_path)
                cmd_parts.append(f'-C {shlex.quote(pp_unix)}')
            cmd_parts.append(shlex.quote(prompt_text))
            full_cmd = " ".join(cmd_parts)
            proc = subprocess.Popen(
                [bash_exe, "-l", "-c", full_cmd],
                stdin=subprocess.PIPE,
                stdout=subprocess.PIPE,
                stderr=subprocess.STDOUT,
                env=clean_env,
                creationflags=subprocess.CREATE_NO_WINDOW if os.name == "nt" else 0,
            )
            with _proc_lock:
                _running_chat_procs[track_id] = proc
            stdout, _ = proc.communicate(timeout=timeout)

        elif agent == "local":
            # Use Ollama HTTP API directly — no terminal escape codes
            import urllib.request
            local_model = "qwen2.5-coder:7b"
            payload = json.dumps({
                "model": local_model,
                "prompt": prompt_text,
                "stream": False,
            }).encode("utf-8")
            req = urllib.request.Request(
                get_settings().get("ollama_url", "http://localhost:11434") + "/api/generate",
                data=payload,
                headers={"Content-Type": "application/json"},
            )
            resp = urllib.request.urlopen(req, timeout=timeout)
            data = json.loads(resp.read().decode("utf-8"))
            response_text = data.get("response", "")
            return {"ok": True, "response": response_text, "agent": "local", "session_id": None}

        else:
            raise HTTPException(400, f"Unknown agent: {body.agent}")

        output = stdout.decode("utf-8", errors="replace").strip() if stdout else ""

        # Parse JSON output (Claude and Gemini with --output-format json)
        session_id = None
        response_text = output
        if agent in ("claude", "gemini"):
            try:
                data = json.loads(output)
                response_text = data.get("result", output)
                session_id = data.get("session_id")
            except (json.JSONDecodeError, ValueError):
                pass

        if not response_text:
            response_text = "(No response from agent)"

        return {"ok": True, "response": response_text, "agent": agent, "session_id": session_id}

    except subprocess.TimeoutExpired:
        if proc:
            _kill_process_tree(proc)
        raise HTTPException(504, f"Agent {agent} timed out after {timeout}s")
    except FileNotFoundError:
        raise HTTPException(500, f"Agent CLI not found for '{agent}'")
    except Exception as e:
        if proc and proc.poll() is None:
            _kill_process_tree(proc)
        raise HTTPException(500, f"Chat error: {str(e)}")
    finally:
        # Always remove from tracking
        with _proc_lock:
            _running_chat_procs.pop(track_id, None)


# ── MCP Server Config ────────────────────────────────────────

MCP_CONFIG_DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "config")
MCP_SERVERS_FILE = os.path.join(MCP_CONFIG_DIR, "mcp_servers.json")

# Pre-defined MCP server presets — users just toggle + add API key
# "cloud": True means available via Claude Max subscription without local config
MCP_PRESETS = {
    "pixellab": {
        "label": "PixelLab",
        "description": "AI pixel art generation (characters, animations, tilesets)",
        "config": {
            "type": "http",
            "url": "https://api.pixellab.ai/mcp",
        },
        "auth_type": "bearer",
        "key_hint": "API key from pixellab.ai dashboard",
        "cloud": False,
    },
    "elevenlabs": {
        "label": "ElevenLabs",
        "description": "AI voice, TTS, sound effects, music",
        "config": {
            "command": "uvx",
            "args": ["elevenlabs-mcp"],
        },
        "auth_type": "env",
        "key_env": "ELEVENLABS_API_KEY",
        "key_hint": "API key from elevenlabs.io",
        "cloud": False,
    },
    "godot": {
        "label": "Godot",
        "description": "Godot engine editor & project tools (cloud via Claude Max)",
        "config": {},
        "auth_type": "none",
        "cloud": True,
    },
    "unity": {
        "label": "Unity",
        "description": "Unity editor control: scenes, GameObjects, components, scripts, builds, tests",
        "config": {
            "command": "uvx",
            "args": ["--from", "mcpforunityserver", "mcp-for-unity", "--transport", "stdio"],
        },
        "auth_type": "none",
        "cloud": False,
    },
    "cloudflare": {
        "label": "Cloudflare",
        "description": "Workers, KV, R2, D1 database (cloud via Claude Max)",
        "config": {},
        "auth_type": "none",
        "cloud": True,
    },
    "mobile": {
        "label": "Mobile Testing",
        "description": "Android emulator/device control (tap, swipe, screenshot, install APK)",
        "config": {
            "command": "npx",
            "args": ["-y", "@mobilenext/mobile-mcp"],
        },
        "auth_type": "none",
        "cloud": False,
    },
    "meshy": {
        "label": "Meshy AI",
        "description": "3D model generation (text-to-3D, image-to-3D, texturing, remeshing, rigging, animation)",
        "config": {
            "command": "npx",
            "args": ["-y", "meshy-ai-mcp-server"],
        },
        "auth_type": "env",
        "key_env": "MESHY_API_KEY",
        "key_hint": "API key from meshy.ai dashboard",
        "cloud": False,
    },
}


def _load_mcp_servers() -> dict:
    if os.path.isfile(MCP_SERVERS_FILE):
        with open(MCP_SERVERS_FILE, "r", encoding="utf-8") as f:
            return json.load(f)
    return {}


def _save_mcp_servers(servers: dict):
    _save_json_store(MCP_SERVERS_FILE, servers)


def _build_mcp_config_file(server_names: list) -> dict:
    """Build Claude CLI mcp_config.json content from selected server names."""
    servers = _load_mcp_servers()
    mcp_servers = {}
    for name in server_names:
        # Skip cloud-hosted servers — they work via Claude Max without local config
        preset = MCP_PRESETS.get(name, {})
        if preset.get("cloud", False):
            continue

        if name not in servers:
            continue
        cfg = dict(servers[name])
        api_key = cfg.pop("_api_key", "")
        cfg.pop("preset", None)

        # Skip servers with empty config (no command/url)
        if not cfg.get("command") and not cfg.get("url") and not cfg.get("type"):
            continue

        auth_type = preset.get("auth_type", "none")
        if api_key:
            if auth_type == "bearer":
                cfg["headers"] = {"Authorization": f"Bearer {api_key}"}
            elif auth_type == "env":
                key_env = preset.get("key_env", "API_KEY")
                cfg.setdefault("env", {})[key_env] = api_key

        mcp_servers[name] = cfg
    return {"mcpServers": mcp_servers}


@app.get("/api/mcp/presets")
def list_mcp_presets():
    """Return all MCP presets with configured status."""
    servers = _load_mcp_servers()
    result = []
    for name, preset in MCP_PRESETS.items():
        configured = name in servers
        has_key = bool(servers.get(name, {}).get("_api_key"))
        result.append({
            "name": name,
            "label": preset["label"],
            "description": preset["description"],
            "auth_type": preset.get("auth_type", "none"),
            "key_hint": preset.get("key_hint", ""),
            "configured": configured,
            "has_key": has_key,
        })
    return result


@app.post("/api/mcp/presets/auto-setup")
def auto_setup_mcp_presets():
    """Auto-enable all presets, scanning existing configs for API keys."""
    servers = _load_mcp_servers()
    found_keys = {}

    # Scan existing mcp_config.json files for keys
    for a in db().get_all_apps():
        mcp_file = os.path.join(a.project_path, "mcp_config.json")
        if os.path.isfile(mcp_file):
            try:
                with open(mcp_file, "r", encoding="utf-8") as f:
                    data = json.load(f)
                for name, cfg in data.get("mcpServers", {}).items():
                    auth_header = cfg.get("headers", {}).get("Authorization", "")
                    if auth_header.startswith("Bearer "):
                        found_keys[name] = auth_header.replace("Bearer ", "")
                    for env_key, env_val in cfg.get("env", {}).items():
                        preset_match = next((n for n, p in MCP_PRESETS.items() if p.get("key_env") == env_key), None)
                        if preset_match:
                            found_keys[preset_match] = env_val
            except (json.JSONDecodeError, IOError):
                pass

    # Enable all presets, applying found keys
    for name, preset in MCP_PRESETS.items():
        config = dict(preset["config"])
        config["preset"] = True
        if name in found_keys:
            config["_api_key"] = found_keys[name]
        elif name in servers and servers[name].get("_api_key"):
            config["_api_key"] = servers[name]["_api_key"]
        servers[name] = config

    _save_mcp_servers(servers)
    return {"ok": True, "found_keys": list(found_keys.keys())}


class McpPresetEnable(BaseModel):
    api_key: Optional[str] = None


@app.post("/api/mcp/presets/{name}/enable")
def enable_mcp_preset(name: str, body: McpPresetEnable = None):
    """Enable a preset MCP server, optionally saving its API key."""
    if name not in MCP_PRESETS:
        raise HTTPException(404, f"Unknown preset: {name}")
    preset = MCP_PRESETS[name]
    servers = _load_mcp_servers()
    config = dict(preset["config"])
    config["preset"] = True
    api_key = (body.api_key if body else None) or ""
    if api_key:
        config["_api_key"] = api_key
    elif name in servers and servers[name].get("_api_key"):
        config["_api_key"] = servers[name]["_api_key"]
    servers[name] = config
    _save_mcp_servers(servers)
    return {"ok": True}


@app.delete("/api/mcp/presets/{name}")
def disable_mcp_preset(name: str):
    """Disable/remove a preset MCP server."""
    servers = _load_mcp_servers()
    if name in servers:
        del servers[name]
        _save_mcp_servers(servers)
    return {"ok": True}


class McpServerCreate(BaseModel):
    name: str
    command: Optional[str] = None
    args: Optional[list] = None
    env: Optional[dict] = None
    url: Optional[str] = None


@app.post("/api/mcp/servers")
def configure_mcp_server(body: McpServerCreate):
    servers = _load_mcp_servers()
    config = {}
    if body.command:
        config["command"] = body.command
    if body.args:
        config["args"] = body.args
    if body.env:
        config["env"] = body.env
    if body.url:
        config["url"] = body.url
    servers[body.name] = config
    _save_mcp_servers(servers)
    return {"ok": True}


@app.delete("/api/mcp/servers/{name}")
def delete_mcp_server(name: str):
    servers = _load_mcp_servers()
    if name not in servers:
        raise HTTPException(404, f"MCP server '{name}' not found")
    del servers[name]
    _save_mcp_servers(servers)
    return {"ok": True}


# ── Game Studio Endpoints ────────────────────────────────────
# All studio actions work through tasklist.json — they create enriched tasks
# that get executed by the automation loop or manual task runs.


def _studio_task_description(action: str, app_name: str, app_type: str) -> tuple[str, str]:
    """Build enriched task title + description with Game Studio specialist knowledge."""

    if action == "design-review":
        studio_knowledge = _load_studio_knowledge("gdd_template") + _load_studio_knowledge("gameplay_ux")
        title = f"Design Review: {app_name}"
        desc = f"""Perform a Game Studio design review of {app_name} ({app_type}).

ROLE: You are a Game Designer and Systems Designer.

INSTRUCTIONS:
1. Read gdd.md and evaluate it against the 8-section standard (Overview, Player Fantasy, Core Loop, Detailed Mechanics, Formulas & Data, Edge Cases, Dependencies, Monetization & Retention)
2. Check for: missing sections, vague mechanics, undefined formulas, unhandled edge cases
3. Verify economy values are data-driven (not hardcoded in scripts)
4. Check progression curve issues (too fast? too slow? dead zones?)
5. Evaluate core loop clarity — is the 30-second loop satisfying?
6. Check monetization design for ethics (no predatory patterns)

For EACH issue found, create a separate NEW task in tasklist.json with:
- type: "issue"
- Clear title starting with a verb (Fix, Add, Update, Remove)
- Specific description referencing files/sections to change

Write your overall review summary in this task's response field.
{studio_knowledge}"""
        return title, desc

    elif action == "code-review":
        studio_knowledge = _load_studio_knowledge("code_quality")
        title = f"Code Review: {app_name}"
        desc = f"""Perform a Game Studio code review of {app_name} ({app_type}).

ROLE: You are a Lead Programmer and QA Lead.

INSTRUCTIONS:
1. Read the main source files in the project
2. Check for: crash risks (null access, missing guards), memory leaks, circular dependencies
3. Verify architecture: single responsibility, proper data flow, no god scripts (>500 lines)
4. Check typing: are variables, arrays, and returns properly typed?
5. Check signal/event cleanup in destructors
6. Verify economy values come from data files, not hardcoded
7. Look for common anti-patterns: magic numbers, string-typing, copy-paste code

For EACH issue found, create a separate NEW task in tasklist.json with:
- type: "bug" for crash risks, "fix" for code quality issues
- Clear title starting with a verb (Fix, Add, Refactor, Extract)
- Specific description with file path and line number when possible

Write your overall review summary (Health Score X/10) in this task's response field.
{studio_knowledge}"""
        return title, desc

    elif action == "balance-check":
        studio_knowledge = _load_studio_knowledge("gameplay_ux") + _load_studio_knowledge("polish_ideas")
        title = f"Balance Check: {app_name}"
        desc = f"""Perform a Game Studio balance analysis of {app_name} ({app_type}).

ROLE: You are a Systems Designer and Economy Designer.

INSTRUCTIONS:
1. Find ALL data/config files with economy values (prices, rewards, XP curves, timers)
2. Check progression curves: is XP scaling reasonable? Are there dead zones?
3. Analyze resource sinks vs faucets: is currency inflating or deflating?
4. Check reward pacing: are rewards frequent enough for engagement?
5. Verify difficulty ramp: is it gradual or are there sudden spikes?
6. Check monetization balance: can free players progress reasonably?

For EACH balance issue found, create a separate NEW task in tasklist.json with:
- type: "fix"
- Clear title starting with a verb (Update, Rebalance, Add, Adjust)
- Specific description with the config file, current value, and recommended new value

Write your overall analysis (Economy Health X/10) in this task's response field.
{studio_knowledge}"""
        return title, desc

    elif action == "consistency-check":
        studio_knowledge = _load_studio_knowledge("consistency_check")
        title = f"Consistency Check: {app_name}"
        desc = f"""Scan {app_name} ({app_type}) for cross-document drift between the GDD, data files, and code.

ROLE: You are a Technical Writer and QA Lead hunting entities (items, characters, enemies, formulas) that appear with conflicting values in different places.

INSTRUCTIONS:
1. Grep gdd.md and any design/**/*.md for named entities (items, characters, enemies, weapons, levels, systems, formulas)
2. Grep data/*, scripts/**, lib/** for the same names as string constants, enum values, JSON keys, or exported fields
3. Compare numeric values (HP, damage, price, XP curves, timers), formula variables, and unit annotations (px/s vs m/s)
4. Build a conflict report grouped by entity name

For EACH conflict found, create a separate NEW task in tasklist.json with:
- type: "fix"
- Clear title starting with a verb (Fix, Align, Remove, Update)
- Specific description citing BOTH locations (file paths + sections/lines) and declaring which is the source of truth

Write overall "Consistency Score X/10" in this task's response field along with a conflict count summary.
{studio_knowledge}"""
        return title, desc

    elif action == "tech-debt":
        studio_knowledge = _load_studio_knowledge("tech_debt")
        title = f"Tech Debt Scan: {app_name}"
        desc = f"""Triage accumulated technical debt in {app_name} ({app_type}).

ROLE: You are a Lead Programmer doing a debt-triage pass, focused only on debt that's actively slowing future work.

INSTRUCTIONS:
1. Scan source tree for: files > 800 lines, functions > 100 lines, duplicated code blocks (3+ copies), commented-out code blocks > 10 lines, TODO/FIXME/HACK comments older than 30 days
2. Skip vendor, node_modules, build, generated directories
3. Tier findings: Tier 1 Bleeding (must fix), Tier 2 Dragging (plan to fix), Tier 3 Annoyance (nice to have)

For Tier 1 items ONLY (max 5 per run), create SEPARATE fix tasks in tasklist.json with:
- type: "fix" or "refactor"
- Clear title (Split X, Extract Y, Remove dead code in Z)
- File path + line range + specific extraction/split target

Write overall "Tech Debt Score X/10" plus Tier 2/3 counts in this task's response field. Do NOT refactor in this session.
{studio_knowledge}"""
        return title, desc

    elif action == "asset-audit":
        studio_knowledge = _load_studio_knowledge("asset_audit") + _load_studio_knowledge("visual_audit")
        title = f"Asset Audit: {app_name}"
        desc = f"""Cross-reference every asset file in {app_name} ({app_type}) against code references and design docs.

ROLE: You are an Art Director and Technical Artist running a full asset sweep.

INSTRUCTIONS:
1. Grep all source files for asset path references (load, preload, Image.asset, AudioCache, etc.)
2. Glob assets/**/*.{{png,jpg,webp,svg,wav,ogg,mp3,mp4,ttf,otf,fbx,glb,gltf,tres,tscn}}
3. Read gdd.md and any design/assets/**/*.md for planned-asset lists
4. Compute 4 sets: code-referenced, on-disk, planned, placeholder/dummy

Report:
- Broken references (code → missing file) → CRITICAL crash risks
- Orphan assets (on disk, no reference, not planned) → deletion candidates
- Missing planned assets (GDD says exists, not on disk) → generation needed
- Placeholder content (temp_, test_, placeholder_, colored rectangles, default Godot icons)

For each concrete problem, create a SEPARATE task:
- type: "issue" for broken references, "fix" for placeholders, "feature" for missing-planned
- Title: verb-first (Fix broken reference to X, Generate missing asset Y, Replace placeholder Z)
- Reference the PixelLab/Grok/Meshy tool to use for generation tasks

Write "Asset Health X/10" with counts in this task's response field.
{studio_knowledge}"""
        return title, desc

    elif action == "content-audit":
        studio_knowledge = _load_studio_knowledge("content_audit") + _load_studio_knowledge("gameplay_ux")
        title = f"Content Audit: {app_name}"
        desc = f"""Walk every piece of player-facing content in {app_name} ({app_type}).

ROLE: You are a Content Designer and Producer auditing the shippable surface.

INSTRUCTIONS:
Audit these surfaces:
1. Levels/Scenes — reachable from main menu? orphan scenes? entry + success/fail wired?
2. Characters/Enemies/NPCs — every GDD roster entry has sprite + script + AI + dialogue?
3. Items/Economy — every data/items.* entry has icon + name + description + price + effect?
4. Dialogue/Text — spelling, placeholder text (TODO, lorem, asdf), format string breaks, voice consistency
5. UI/Menus — every button has handler, every form has validation, every empty state is filled

For EACH gap or break found, create SEPARATE tasks (MAX 12 per run):
- type: "feature" for missing content, "fix" for broken/placeholder, "issue" for unreachable/dead-end
- Title: verb-first (Add icon for Y, Wire dead button Z, Fill empty state in A)
- Cite specific file + control name + what's wrong

Prioritize player-visible issues. Write "Content Completeness X/10" with category counts in this task's response field.
{studio_knowledge}"""
        return title, desc

    elif action == "scope-check":
        studio_knowledge = _load_studio_knowledge("scope_check")
        title = f"Scope Check: {app_name}"
        desc = f"""Reality-check the scope of {app_name} ({app_type}) against a solo-dev timeline.

ROLE: You are a Producer running a cut-list pass. Be direct — diplomatic hedging wastes time.

INSTRUCTIONS:
1. Count pending tasks by type in tasklist.json
2. Read gdd.md; count feature entries
3. Flag risks: vague features, "stretch goals" older than core features, cross-engine complexity, external dependencies (ads/IAP/cloud/leaderboards), asset production load, platform matrix size
4. Estimate weeks-to-clear at 2-3 tasks/day × 5 days/week for a solo dev with AI automation

Produce in this task's response:
- Current pending task count + breakdown
- Estimated weeks to clear
- Top 3 risks
- RECOMMENDED CUT LIST: specific task IDs to defer, archive, or delete (with one-line justification each)
- "Scope Health X/10"

For each structural issue found, create SEPARATE tasks:
- type: "issue" for impossible-scope features, "fix" for priority/ordering issues
- Title: verb-first (Defer X to post-launch, Split Y into 4 smaller tasks, Remove stretch goal Z)

If fewer than 15 pending tasks exist, write "Scope Health 9/10 — manageable" and exit without creating cut tasks.
{studio_knowledge}"""
        return title, desc

    elif action == "perf-profile":
        studio_knowledge = _load_studio_knowledge("perf_profile") + _load_studio_knowledge("code_quality")
        title = f"Performance Profile: {app_name}"
        desc = f"""Identify real player-felt performance problems in {app_name} ({app_type}).

ROLE: You are a Performance Analyst. Only flag bottlenecks a player can actually feel — frame drops, stutter, long loads, sluggish input, memory spikes. Skip micro-optimizations.

INSTRUCTIONS:
1. Scan hot loops: _process, update, tick, _physics_process — look for allocations, string concat, find_node/get_node/query_selector, array/dict literal creation per frame
2. Render: check draw-call count (sprites without atlases), full-screen shaders, overdraw, per-frame dynamic font rendering
3. Physics: count active bodies, raycast spam, collision-layer mismatches
4. Memory: uncaptured signal listeners, cached references to freed nodes, full-res textures for small sprites, scene instances not freed on transition
5. Load time: sync asset loading on startup, full GDD/JSON parse per scene load, missing texture streaming/LOD, uncompressed audio

Target: 60 FPS on mobile (16.6 ms/frame).

For each concrete bottleneck found (max 5 per run), create SEPARATE fix tasks:
- type: "fix"
- Title: verb-first (Pool projectiles in X, Cache Y lookup in Z.gd, Reduce draw calls in A scene)
- File + line + specific fix (not "optimize this")

Write "Performance Score X/10" with identified bottleneck list in this task's response field.
{studio_knowledge}"""
        return title, desc

    elif action == "art-bible":
        studio_knowledge = _load_studio_knowledge("art_bible")
        title = f"Generate Art Bible: {app_name}"
        desc = f"""Create or complete design/art-bible.md for {app_name} ({app_type}) — the visual identity anchor that every future asset-generation task will reference.

ROLE: You are an Art Director authoring the project's single source of visual truth.

INSTRUCTIONS:
1. Read gdd.md (pillars, elevator pitch, target platform). If missing, FAIL this task and create a follow-up "Generate gdd.md first, then rerun art-bible".
2. If design/art-bible.md already exists, identify empty/placeholder sections and fill ONLY those. Do not touch committed sections.
3. Write all 9 sections using CONCRETE values (real hex colors, real resolutions, real rejected styles — never "TBD" or "warm colors"):
   1. Visual Identity Statement (one-sentence rule + 2-3 supporting principles)
   2. Mood & Atmosphere by Game State
   3. Color Palette (hex values + role labels)
   4. Character Art Direction (silhouette, proportion, shading, rejected styles)
   5. Environment & Level Art (perspective, tile style, texel density)
   6. UI Visual Language (button shape, font, icons, color-role mapping)
   7. VFX & Particle Style
   8. Asset Standards (resolutions per class, formats, atlas rules)
   9. Style Prohibitions ("never use" list)

Write the file to design/art-bible.md. In this task's response field, write a 3-line summary: identity statement + palette + prohibitions.

Do NOT generate assets in this task. This task ONLY produces the bible.
{studio_knowledge}"""
        return title, desc

    elif action == "asset-spec":
        studio_knowledge = _load_studio_knowledge("asset_spec") + _load_studio_knowledge("art_bible")
        title = f"Generate Asset Specs: {app_name}"
        desc = f"""Turn {app_name}'s gdd.md + art-bible.md into per-asset spec files at design/assets/specs/.

ROLE: You are a Technical Artist bundling art-bible visual direction with AI generator prompts.

PREREQUISITES: design/art-bible.md AND gdd.md must exist. If either is missing, FAIL this task and create a follow-up to generate the missing file first.

INSTRUCTIONS:
1. Scan gdd.md for named assets: characters, items, environments, UI, VFX
2. For each asset, check design/assets/specs/{{category}}/{{asset_name}}.md — SKIP if it already exists (idempotent)
3. For new specs, write the spec file with: Visual Brief, Technical Spec (resolution + format + transparency + reference hex from art-bible), Generator choice, Prompt (tuned to the chosen generator), Output Destination, Status checklist
4. Generator matrix:
   - pixellab_generate_image.py (tools/pixellab/) for pixel art sprites, icons, UI
   - grok_generate_image.py (tools/grok/) for photorealistic or painterly characters/backgrounds
   - meshy_text_to_3d.py or tripo_studio_api.py (tools/meshy/ or tools/tripo/) for 3D models
5. Write design/assets/asset-manifest.md — a sorted table of every spec with status grouped by priority (P0/P1/P2)

Max 20 specs per run. Prioritize P0 (blocks gameplay) and P1 (needed for MVP).

Rules:
- Prompts MUST include the art-bible visual identity statement, at least one style prohibition, and the technical constraints from art-bible section 8
- Asset names are lowercase kebab-case
- Do NOT generate the actual images/models in this task — only the specs

In this task's response field: new specs count, skipped count, top P0 missing.
{studio_knowledge}"""
        return title, desc

    else:
        return f"Studio: {action}", f"Run Game Studio {action} on {app_name}"


@app.post("/api/apps/{app_id}/studio/{action}")
def run_studio_action(app_id: int, action: str):
    """Create a Game Studio specialist task in the app's tasklist.json.
    Actions: design-review, code-review, balance-check
    The task gets executed when the automation runs or when manually triggered.
    """
    a = db().get_app(app_id)
    if not a:
        raise HTTPException(404, "App not found")

    valid_actions = [
        "design-review",
        "code-review",
        "balance-check",
        "consistency-check",
        "tech-debt",
        "asset-audit",
        "content-audit",
        "scope-check",
        "perf-profile",
        "art-bible",
        "asset-spec",
    ]
    if action not in valid_actions:
        raise HTTPException(400, f"Invalid action. Must be one of: {valid_actions}")

    title, description = _studio_task_description(action, a.name, a.app_type)

    # Create task via existing tasklist.json mechanism
    lock = _get_tasklist_lock(_tasklist_path(a))
    with lock:
        tasks = _load_tasklist(a)
        max_id = max((t.get("id", 0) for t in tasks), default=0)
        new_task = {
            "id": max_id + 1,
            "title": title,
            "description": description,
            "type": "issue",
            "priority": "high",
            "status": "pending",
            "source": "studio",
            "response": "",
            "created_at": datetime.now().isoformat(),
        }
        tasks.append(new_task)
        _save_tasklist(a, tasks)

    return {"ok": True, "task_id": new_task["id"], "action": action}


class BrainstormRequest(BaseModel):
    concept: str = ""  # optional seed concept
    genre: str = ""  # optional genre hint
    platform: str = "mobile"
    app_type: str = "godot"  # godot or flutter
    name: str = ""  # optional project name


@app.post("/api/studio/brainstorm")
def studio_brainstorm(body: BrainstormRequest):
    """Create a new app project with a brainstorm task that generates a full GDD.
    Creates the project folder, tasklist.json, CLAUDE.md, and DB entry, then adds
    a brainstorm task that the AI will execute to generate the complete GDD.
    """
    brainstorm_knowledge = _load_studio_knowledge("brainstorm")
    gdd_template = _load_studio_knowledge("gdd_template")

    concept_hint = ""
    if body.concept:
        concept_hint = f"Seed concept: {body.concept}\n"
    if body.genre:
        concept_hint += f"Target genre: {body.genre}\n"

    # If no name given, use concept or generate a placeholder
    project_name = body.name.strip() if body.name.strip() else (
        body.concept.strip().title()[:30] if body.concept.strip() else "New Game Concept"
    )

    # Create the project via existing create_new_app flow
    import re
    slug = re.sub(r'[^a-z0-9]+', '-', project_name.lower()).strip('-')
    existing = db().get_app_by_slug(slug)
    if existing:
        raise HTTPException(400, f"App '{project_name}' already exists (id={existing.id})")

    projects_root = get_settings().get("projects_root", os.path.join(str(Path.home()), "Projects"))
    project_path = f"{projects_root}/{project_name}"
    # normpath, not a hard "/"->"\\" swap: on macOS the swap made a folder
    # literally named "\Users\..." in the working directory.
    project_path_win = os.path.normpath(project_path)
    os.makedirs(project_path_win, exist_ok=True)

    # Create tasklist.json with brainstorm task
    tasklist_path = os.path.join(project_path_win, "tasklist.json")
    brainstorm_desc = f"""Generate a complete Game Design Document (gdd.md) for {project_name}.

ROLE: You are a Creative Director and Game Designer at a game studio.

{concept_hint}Platform: {body.platform}
Engine: {body.app_type}

{brainstorm_knowledge}

STEP 1 — Generate GDD:
Write a complete gdd.md following this template:
{gdd_template}

STEP 2 — Generate Initial Tasks:
After saving gdd.md, create 8-10 micro-tasks in tasklist.json to scaffold the project:
- Task for project structure setup
- Task for main scene/screen creation
- Task for core mechanic implementation
- Task for UI layout
- Task for data config files (economy values)
- Task for basic audio (generate with ElevenLabs if available)
- Task for basic art assets (generate with PixelLab if available)
- Additional tasks based on the specific game concept

Each task must be micro-sized (completable in 30 min), with specific file paths.

Be creative but PRACTICAL. Everything must be buildable by AI automation.
Every asset must be AI-generated (PixelLab, ElevenLabs, Grok tools)."""

    with open(tasklist_path, "w", encoding="utf-8") as f:
        json.dump({"tasks": [{
            "id": 1,
            "title": f"Brainstorm and create GDD for {project_name}",
            "description": brainstorm_desc,
            "type": "feature",
            "priority": "urgent",
            "status": "pending",
            "source": "studio",
            "response": "",
            "created_at": datetime.now().isoformat(),
        }]}, f, indent=2)

    # Create CLAUDE.md (reuse the create_new_app template logic)
    claude_md_path = os.path.join(project_path_win, "CLAUDE.md")
    is_godot = body.app_type == "godot"
    is_flutter = body.app_type == "flutter"
    lines = [f"# {project_name}\n"]
    lines.append("## Conventions\n")
    lines.append("### Global Rules\n")
    lines.append("- Prices must ALWAYS be dynamically loaded. NEVER hardcode prices.\n")
    lines.append("- All apps are for mobile phones. Design, test, and optimize for mobile. Touch-friendly UI, responsive layouts, portrait mode unless specified otherwise.\n")
    lines.append("- Always account for Android system navigation bar. Use SafeArea/padding.bottom to prevent UI from being hidden behind the system nav bar.\n")
    _kd = get_settings().get("keys_dir", "")
    if _kd:
        lines.append(f"- All signing keys are in `{_kd}/` with master reference at `{_kd}/ALL_KEYS_MASTER.txt`.\n")
    lines.append("\n### NEVER Use Placeholders\n")
    lines.append("- NEVER use placeholder art, placeholder images, placeholder icons, colored rectangles, or TODO comments for visual assets\n")
    _td2 = get_settings().get("tools_dir", "")
    _tools_hint = f" or Python scripts in `{_td2}/pixellab/` (pixel art), `{_td2}/grok/` (Grok image/video), `{_td2}/meshy/` (3D), `{_td2}/tripo/` (3D)" if _td2 else ""
    lines.append(f"- If a task needs an image, icon, sprite, background, or any visual asset — GENERATE IT using PixelLab MCP{_tools_hint}\n")
    lines.append("- If you cannot generate the asset, mark the task as \"failed\" — do NOT substitute a placeholder\n")
    lines.append("\n### Game Studio Design Standards\n")
    lines.append("- **Player Experience First**: Think like a player, not a developer. Every change should make the experience better.\n")
    lines.append("- **Feedback on Every Action**: Buttons need click sounds + scale tweens. Rewards need chimes + particles. Errors need visual indicators.\n")
    lines.append("- **Data-Driven Values**: Economy values (prices, rewards, XP, timers) MUST come from config/JSON files, never hardcoded in scripts.\n")
    lines.append("- **Empty States**: Never show a blank screen. Empty inventories say 'No items yet!', empty lists show helpful guidance.\n")
    lines.append("- **Single Responsibility**: One script = one system. Scripts over 500 lines should be split.\n")
    lines.append("- **GDD Compliance**: Always check gdd.md before implementing features. Follow the spec.\n")
    if is_flutter:
        lines.append("\n### Flutter\n")
        lines.append("- Flutter path: `{flutter_path}`\n")
        lines.append("- Always run `flutter analyze` after changes.\n")
    if is_godot:
        lines.append("\n### Godot\n")
        lines.append("- Godot path: `{godot_path}`\n")
        lines.append("- Never use `:=` inferred typing in GDScript lambdas (Godot 4.6.1 parser bug).\n")
        lines.append("- **PixelLab MCP available** — use for sprites, tilesets, animations.\n")
        lines.append("- **ElevenLabs MCP available** — use for sound effects and music.\n")
        lines.append("- **Meshy AI MCP available** — use for 3D model generation: `create_text_to_3d_task`, `create_image_to_3d_task`, `create_text_to_texture_task`, `create_remesh_task`, `create_rigging_task`, `create_animation_task`.\n")
    with open(claude_md_path, "w", encoding="utf-8") as f:
        f.writelines(lines)

    # Create initial gdd.md with available info so it exists from the start
    gdd_path = os.path.join(project_path_win, "gdd.md")
    gdd_lines = [f"# {project_name} — Game Design Document\n\n"]
    gdd_lines.append("## 1. Overview\n")
    overview_parts = [f"**{project_name}**"]
    if body.concept:
        overview_parts.append(f" — {body.concept.strip()}")
    overview_parts.append(f"\n\n- **Platform:** {body.platform}\n")
    overview_parts.append(f"- **Engine:** {body.app_type}\n")
    if body.genre:
        overview_parts.append(f"- **Genre:** {body.genre}\n")
    gdd_lines.extend(overview_parts)
    gdd_lines.append("\n## 2. Player Fantasy / User Value\n*To be defined during brainstorm.*\n")
    gdd_lines.append("\n## 3. Core Loop / Core Flow\n*To be defined during brainstorm.*\n")
    gdd_lines.append("\n## 4. Detailed Mechanics / Features\n*To be defined during brainstorm.*\n")
    gdd_lines.append("\n## 5. Formulas & Data\n*To be defined during brainstorm.*\n")
    gdd_lines.append("\n## 6. Edge Cases & Error Handling\n*To be defined during brainstorm.*\n")
    gdd_lines.append("\n## 7. Dependencies & Technical Notes\n*To be defined during brainstorm.*\n")
    gdd_lines.append("\n## 8. Monetization & Retention\n*To be defined during brainstorm.*\n")
    with open(gdd_path, "w", encoding="utf-8") as f:
        f.writelines(gdd_lines)

    # Create DB entry
    app_id = db().create_app(
        name=project_name,
        slug=slug,
        project_path=project_path,
        app_type=body.app_type,
        current_version="0.0.1",
        status="idle",
        publish_status="development",
        fix_strategy="auto",
    )

    return {
        "ok": True,
        "app_id": app_id,
        "slug": slug,
        "project_path": project_path_win,
        "message": f"Project '{project_name}' created with brainstorm task. Start automation or run the task to generate the GDD.",
    }


@app.get("/api/studio/knowledge")
def list_studio_knowledge():
    """List all available Game Studio specialist knowledge files."""
    studio_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "config", "studio")
    files = []
    if os.path.isdir(studio_dir):
        for fname in sorted(os.listdir(studio_dir)):
            if fname.endswith(".md"):
                fpath = os.path.join(studio_dir, fname)
                name = fname.replace(".md", "").replace("_", " ").title()
                size = os.path.getsize(fpath)
                files.append({"filename": fname, "name": name, "key": fname.replace(".md", ""), "size": size})
    return {"files": files}


@app.get("/api/studio/knowledge/{key}")
def get_studio_knowledge(key: str):
    """Read a specific Game Studio knowledge file."""
    content = _load_studio_knowledge(key)
    if not content:
        raise HTTPException(404, f"Knowledge file '{key}' not found")
    return {"key": key, "content": content.strip()}


if __name__ == "__main__":
    import uvicorn
    _s = get_settings()
    uvicorn.run("server:app", host=_s.get("host", "0.0.0.0"), port=int(_s.get("port", 8000)), reload=True)


# ---------------------------------------------------------------- yerel uretim
class GenerateRequest(BaseModel):
    task: str
    prompt: str
    prompt2: str = ""          # ikinci pozitif prompt (jigsaw kipinde guzellik sablonu)
    negative: str = ""
    width: int = 0
    height: int = 0
    duration: int = 5
    seed: int | None = None
    turbo: bool = True
    image_path: str | None = None
    source_job: str | None = None
    client: str | None = None
    mode: str = "free"         # free | jigsaw
    category: str = ""         # eski istemcilerden gelebilir, artik yonlendirmede kullanilmaz
    extras: list[str] = []     # secili prompt ekleri (kadraj, aci, poz, isik)
    # is akisinin girdi yuvalari (gorev #287): {"image_1": {"job_id": "ab12"},
    # "video_1": {"path": "C:/.../dans.mp4"}}. Yuva adlari /api/generate/tasks
    # icindeki "inputs" listesinden gelir.
    inputs: dict[str, dict] = {}
    # #337: yerel LLM'e prompt'u isletme secenekleri. Ikisi de kapaliysa hicbir
    # sey degismez; LLM kapaliysa prompt AYNEN gecer (uretim asla engellenmez).
    enrich: bool = False       # kisa fikri zengin prompt'a cevir (video ise hareket cumlesi)
    normalize: bool = False    # kipin ev uslubuna oturt, cop terimleri at


class JobMetaRequest(BaseModel):
    favorite: bool | None = None
    note: str | None = None


class MoveRequest(BaseModel):
    delta: int = -1            # -1 yukari, +1 asagi


class JigsawExportRequest(BaseModel):
    image_job: str
    video_job: str | None = None
    collection: str = ""
    category: str = ""        # eski istemciler bu adi gonderiyor
    number: int | None = None


class JigsawRejectRequest(BaseModel):
    image_job: str


class FlowStageRequest(BaseModel):
    """1 -> 2: uretim islerini _Incoming'e tasi ve etiketle."""
    jobs: list[str]
    rating: str = "hot"
    agent: str = "Gemini"


class FlowItemsRequest(BaseModel):
    """Bir akistaki varliklar uzerinde toplu islem."""
    rating: str = "hot"
    stage: str = "incoming"
    ids: list[str] = []
    collection: str = ""
    duration: int = 5
    turbo: bool = True
    method: str = ""            # #319: CBN asama C cizgi kipi (anyline | qwen); bos = ayar
    # --- video uretimi (2. akis)
    prompt: str = ""            # bos = varligin kendi konu prompt'u
    prompt2: str = ""           # hareket sablonu; bos + rotate = hazir sablonlar
    negative: str = ""          # bos = derecenin varsayilan video negatifi
    rotate_templates: bool = False   # "Que All": sablonlari sirayla dagit
    task: str = ""              # bos = LTX'i sec
    keep_names: bool = False    # #381: kabulde ozgun dosya adini koru (renumbering yok)


class FlowMusicRequest(BaseModel):
    """Koleksiyon muzigi uretimi (ACE-Step, yerel)."""
    rating: str = "hot"
    collections: list[str] = []
    tags: str = ""              # bos = koleksiyon adindan tema uretilir
    seconds: float = 30.0
    overwrite: bool = False


class BulkDeleteRequest(BaseModel):
    ids: list[str]
    keep_files: bool = False


def _gen_ready():
    if comfy_gen is None:
        raise HTTPException(503, "Uretim modulu yuklenemedi")
    return comfy_gen


@app.get("/api/generate/tasks")
def generate_tasks(mode: str = ""):
    """Istemcinin gosterecegi gorev listesi + kipler + prompt ekleri."""
    g = _gen_ready()
    return {"comfy_up": g.comfy_up(), "tasks": g.tasks(mode),
            "modes": g.modes(), "extras": g.extras()}


@app.get("/api/generate/workflows")
def generate_workflows():
    """ComfyUI klasorundeki tum is akislari + manifest'te tanimli mi."""
    return {"workflows": _gen_ready().available_workflows()}


@app.get("/api/generate/queue")
def generate_queue():
    """Kuyrugun anlik hali: calisan is + bekleyenler, sirasiyla."""
    g = _gen_ready()
    st = g.queue_state()
    st["comfy_up"] = g.comfy_up()
    return st


@app.post("/api/generate/queue/clear")
def generate_queue_clear():
    return {"cancelled": _gen_ready().clear_queue()}


@app.get("/api/generate")
def generate_list(limit: int = 30, client: str | None = None,
                  mode: str | None = None, favorites: bool = False):
    return {"jobs": _gen_ready().list_jobs(limit, client, mode, favorites)}


@app.post("/api/generate")
def generate_submit(body: GenerateRequest):
    g = _gen_ready()
    prompt = body.prompt
    # #337: yerel prompt yazari - istege bagli, sessizce basarisiz olur.
    if body.enrich or body.normalize:
        try:
            from core import prompt_smith as PS
            spec = g._task(body.task) or {}
            if body.enrich:
                prompt = (PS.motion(prompt) if spec.get("is_video")
                          else PS.enrich(prompt, body.mode))
            if body.normalize:
                prompt = PS.normalize(prompt, body.mode)
        except Exception:
            prompt = body.prompt         # LLM patlarsa uretim yine de kosar
    try:
        return g.submit(body.task, prompt, prompt2=body.prompt2,
                        negative=body.negative,
                        width=body.width, height=body.height, duration=body.duration,
                        seed=body.seed, turbo=body.turbo, image_path=body.image_path,
                        source_job=body.source_job, client=body.client,
                        mode=body.mode, category=body.category, extras=body.extras,
                        inputs=body.inputs)
    except ValueError as e:
        raise HTTPException(400, str(e))
    except RuntimeError as e:
        raise HTTPException(503, str(e))


class GenerateUploadRequest(BaseModel):
    """Girdi yuvasi icin dosya yukleme (gorev #287 'Dosyadan sec').

    Telefon sunucudaki dosya yollarini bilmez; secilen dosya base64 olarak
    gelir, sunucu data/generated/_uploads altina yazar ve yolu doner.
    """
    name: str = ""             # ozgun dosya adi - uzantisi tur denetiminde kullanilir
    data: str = ""             # base64 (data: URL on eki kabul edilir)


_GEN_UPLOAD_MAX = 96 * 1024 * 1024      # 96 MB - video da gelebilir


@app.post("/api/generate/upload")
def generate_upload(body: GenerateUploadRequest):
    """Yerel bir dosyayi sunucuya alir; girdi yuvasina verilecek yolu doner."""
    import base64 as _b64
    import uuid as _uuid
    g = _gen_ready()
    ext = os.path.splitext(body.name or "")[1].lower()
    if ext not in g.input_extensions():
        raise HTTPException(415, "desteklenmeyen dosya turu: %s" % (ext or "(uzantisiz)"))
    ham = body.data.split(",", 1)[-1] if body.data.startswith("data:") else body.data
    try:
        blob = _b64.b64decode(ham)
    except Exception:
        raise HTTPException(400, "dosya cozulemedi (base64 bekleniyor)")
    if not blob:
        raise HTTPException(400, "dosya bos")
    if len(blob) > _GEN_UPLOAD_MAX:
        raise HTTPException(413, "dosya cok buyuk (en fazla %d MB)"
                            % (_GEN_UPLOAD_MAX // (1024 * 1024)))
    hedef = os.path.join(g.OUT_DIR, "_uploads")
    os.makedirs(hedef, exist_ok=True)
    yol = os.path.join(hedef, _uuid.uuid4().hex[:12] + ext)
    with open(yol, "wb") as fh:
        fh.write(blob)
    return {"path": yol, "name": os.path.basename(body.name), "size": len(blob)}


@app.post("/api/generate/delete")
def generate_delete_many(body: BulkDeleteRequest):
    """Toplu silme - galerideki coklu secim bunu kullanir."""
    g = _gen_ready()
    done = [i for i in body.ids if g.delete_job(i, remove_file=not body.keep_files)]
    return {"deleted": done, "count": len(done)}


# --------------------------------------------------------------- jigsaw kipi
# r2manager'in Incoming -> Accept / Reject akisinin sunucu tarafi.
@app.get("/api/jigsaw/collections")
def jigsaw_collections():
    """Hot Jigsaw havuzundaki koleksiyonlar + siradaki numaralari."""
    c = _gen_ready().jigsaw_collections()
    return {"collections": c, "categories": c}   # 'categories' eski istemciler icin


@app.get("/api/jigsaw/categories")
def jigsaw_categories_legacy():
    return jigsaw_collections()


@app.get("/api/jigsaw/pending")
def jigsaw_pending():
    """Kabul bekleyen gorsel+video ciftleri."""
    return {"pending": _gen_ready().jigsaw_pending()}


@app.post("/api/jigsaw/accept")
def jigsaw_accept(body: JigsawExportRequest):
    """Cifti havuza <n>.jpg / <n>.mp4 / <n>.webp olarak yazar."""
    try:
        return _gen_ready().jigsaw_accept(body.image_job, body.video_job,
                                          body.collection or body.category,
                                          body.number)
    except ValueError as e:
        raise HTTPException(400, str(e))


@app.post("/api/jigsaw/reject")
def jigsaw_reject(body: JigsawRejectRequest):
    """Cifti tumuyle siler (gorsel + ona bagli videolar)."""
    return _gen_ready().jigsaw_reject(body.image_job)


@app.post("/api/jigsaw/export")
def jigsaw_export_legacy(body: JigsawExportRequest):
    return jigsaw_accept(body)


# ------------------------------------------------- jigsaw dort akisli hat
# Akis islemlerinin sunucu tarafi; telefon da
# ayni akisi kullanabilsin diye. Uzun isler (etiketleme, webp, push) arka
# planda calisir, istemci /op ile ilerlemeyi izler.
def _flow():
    if jigsaw_flow is None:
        raise HTTPException(503, "Jigsaw akis modulu yuklenemedi")
    return jigsaw_flow


def _flow_call(fn, *a, **kw):
    try:
        return fn(*a, **kw)
    except ValueError as e:
        raise HTTPException(400, str(e))
    except KeyError as e:
        raise HTTPException(400, "eksik ayar: %s" % e)


@app.get("/api/services/side")
def side_services_status():
    """ComfyUI ve LAN sitesinin anlik durumu."""
    if yan_servisler is None:
        raise HTTPException(503, "Yan servis modulu yuklenemedi")
    return yan_servisler.status()


@app.post("/api/services/side/start")
def side_services_start():
    """Kapali olanlari elle baslatir (acilistaki isin aynisi)."""
    if yan_servisler is None:
        raise HTTPException(503, "Yan servis modulu yuklenemedi")
    yan_servisler.start_all()
    return {"started": True}


@app.get("/api/jigsaw/profiles")
def jigsaw_profiles():
    """Dropdown profilleri (hot/kid) - masaustuyle TEK dosya paylasilir."""
    return _flow().profiles()


class JigsawRollRequest(BaseModel):
    """#353: tutarli karistirma - kilitli alanlar aynen kalir, n adet secim doner."""
    rating: str = "hot"
    values: dict = {}
    locks: list[str] = []
    n: int = 1


@app.post("/api/jigsaw/roll")
def jigsaw_roll(body: JigsawRollRequest):
    """#353: secenek dosyasindaki etiket/kurallarla CELISMEYEN rastgele secim
    (mekan-hava-kimlik-kiyafet-poz uyumu). Uygulama ve LAN ayni ucu
    kullanir; eski istemciler yerel karistirmaya duser."""
    from core import jigsaw_roll as JR
    try:
        return {"rating": body.rating, "rolls": JR.roll(body.rating, body.values, body.locks, body.n)}
    except ValueError as e:
        raise HTTPException(400, str(e))


@app.get("/api/jigsaw/flow/ratings")
def jigsaw_flow_ratings():
    f = _flow()
    return {"ratings": f.ratings(),
            "paths": {r["id"]: _flow_call(f.paths, r["id"]) for r in f.ratings()}}


@app.get("/api/jigsaw/flow/collections")
def jigsaw_flow_collections(rating: str = "hot"):
    return _flow_call(_flow().collections, rating)


@app.get("/api/jigsaw/flow/list")
def jigsaw_flow_list(rating: str = "hot", stage: str = "incoming",
                     collection: str = "", limit: int = 200, offset: int = 0):
    """Bir akisin varliklari - sayfali."""
    return _flow_call(_flow().list_items, rating, stage, collection, limit, offset)


@app.get("/api/jigsaw/flow/thumb")
def jigsaw_flow_thumb(rating: str, stage: str, id: str, size: int = 360):
    t = _flow_call(_flow().thumb, rating, stage, id, max(64, min(1024, size)))
    if not t:
        raise HTTPException(404, "Onizleme yok")
    return FileResponse(t, media_type="image/jpeg",
                        headers={"Cache-Control": "public, max-age=604800"})


@app.get("/api/jigsaw/flow/file")
def jigsaw_flow_file(rating: str, stage: str, id: str, kind: str = "image"):
    p = _flow_call(_flow().item_path, rating, stage, id, kind)
    if not p:
        raise HTTPException(404, "Dosya yok")
    tip = GENERATED_MEDIA_TYPES.get(os.path.splitext(p)[1].lower(),
                                    "application/octet-stream")
    return FileResponse(p, media_type=tip, filename=os.path.basename(p))


@app.post("/api/jigsaw/flow/stage")
def jigsaw_flow_stage(body: FlowStageRequest):
    """1 -> 2. Gorselleri _Incoming'e yazar ve EXIF etiketini isler."""
    if not body.jobs:
        raise HTTPException(400, "is secilmedi")
    return {"op": _flow_call(_flow().stage_jobs, body.jobs, body.rating, body.agent)}


@app.get("/api/jigsaw/flow/video-templates")
def jigsaw_flow_video_templates(rating: str = "hot"):
    """2. akistaki hazir hareket sablonlari + varsayilan negatif."""
    return _flow_call(_flow().video_templates, rating)


@app.post("/api/jigsaw/flow/video")
def jigsaw_flow_video(body: FlowItemsRequest):
    """2. akis: secili gorseller icin LTX video isi acar.

    rotate_templates=true ("Que All") hazir sablonlari siradaki varliga
    sirayla dagitir; boylece parti tek tip olmaz.
    """
    return _flow_call(_flow().make_videos, body.rating, body.ids,
                      body.duration, body.turbo, body.prompt, body.prompt2,
                      body.negative, body.rotate_templates, body.task)


@app.post("/api/jigsaw/flow/accept")
def jigsaw_flow_accept(body: FlowItemsRequest):
    """2 -> 3. Koleksiyona <n>.jpg / .mp4 / .webp olarak tasir.

    keep_names=true numaralandirmaz, ozgun adi korur (#381, r2manager "Save
    Accept"): kovadaki mevcut <n>.jpg icin uretilen video <n>.mp4 olarak doner.
    """
    if not body.ids:
        raise HTTPException(400, "varlik secilmedi")
    return {"op": _flow_call(_flow().accept, body.rating, body.ids, body.collection,
                             body.keep_names)}


@app.post("/api/jigsaw/flow/match")
def jigsaw_flow_match(body: FlowItemsRequest):
    """#381: 2. akistaki videolari ilk karelerine bakarak gorselleriyle esler."""
    return {"op": _flow_call(_flow().match_videos, body.rating)}


@app.get("/api/jigsaw/flow/bundle")
def jigsaw_flow_bundle(rating: str, stage: str, ids: str):
    """#381: secili varliklarla birlikte SILINECEK dosyalar (onay penceresi icin)."""
    liste = [x for x in (ids or "").split(",") if x.strip()]
    if not liste:
        raise HTTPException(400, "varlik secilmedi")
    return _flow_call(_flow().bundle, rating, stage, liste)


@app.post("/api/jigsaw/flow/push")
def jigsaw_flow_push(body: FlowItemsRequest):
    """3 -> 4. R2'ye yukler ve Pushed'a tasir. GERI ALINAMAZ."""
    if not body.ids:
        raise HTTPException(400, "varlik secilmedi")
    return {"op": _flow_call(_flow().push, body.rating, body.ids)}


@app.post("/api/jigsaw/flow/webp")
def jigsaw_flow_webp(body: FlowItemsRequest):
    """3. akista videosu olup webp'i olmayanlar icin webp uretir."""
    return {"op": _flow_call(_flow().webp_missing, body.rating, body.collection)}


@app.get("/api/jigsaw/flow/webp")
def jigsaw_flow_webp_status(rating: str = "hot", collection: str = ""):
    """#381: webp ikizi eksik video sayisi - dugmeyi bosuna basmamak icin."""
    return _flow_call(_flow().webp_status, rating, collection)


@app.post("/api/jigsaw/flow/retag")
def jigsaw_flow_retag(body: FlowStageRequest):
    """2. akistaki varliklari yeniden etiketler (jobs alani = varlik id'leri)."""
    if not body.jobs:
        raise HTTPException(400, "varlik secilmedi")
    return {"op": _flow_call(_flow().retag, body.rating, body.jobs, body.agent)}


@app.get("/api/jigsaw/flow/meta")
def jigsaw_flow_meta(rating: str, stage: str, id: str):
    """Bir varligin EXIF etiketleri + yan dosyasi (telefondaki Etiket dugmesi)."""
    return _flow_call(_flow().item_meta, rating, stage, id)


@app.post("/api/jigsaw/flow/delete-video")
def jigsaw_flow_delete_video(body: FlowItemsRequest):
    """Yalniz mp4 + webp'i siler; gorsel kalir, yeniden video uretilebilir."""
    if not body.ids:
        raise HTTPException(400, "varlik secilmedi")
    return _flow_call(_flow().remove_video, body.rating, body.stage, body.ids)


@app.post("/api/jigsaw/flow/delete")
def jigsaw_flow_delete(body: FlowItemsRequest):
    if not body.ids:
        raise HTTPException(400, "varlik secilmedi")
    return _flow_call(_flow().remove, body.rating, body.stage, body.ids)


@app.get("/api/jigsaw/flow/music")
def jigsaw_flow_music_status(rating: str = "hot"):
    """Koleksiyon muzikleri: hangisinde var, model hazir mi."""
    return _flow_call(_flow().music_status, rating)


@app.post("/api/jigsaw/flow/music")
def jigsaw_flow_music(body: FlowMusicRequest):
    """Secili koleksiyonlar icin yerel ACE-Step ile mp3 uretir."""
    if not body.collections:
        raise HTTPException(400, "koleksiyon secilmedi")
    return {"op": _flow_call(_flow().make_music, body.rating, body.collections,
                             body.tags, body.seconds, body.overwrite)}


class MusicRequest(BaseModel):
    """Game music (ACE-Step, local): one queued job per track."""
    out_dir: str
    tracks: list[dict] = []     # [{"name": ..., "tags": ..., "seconds"?: ...}]
    seconds: float = 60.0


@app.post("/api/music/generate")
def music_generate(body: MusicRequest):
    if not body.tracks:
        raise HTTPException(400, "no tracks")
    from core import music_gen
    try:
        return {"op": music_gen.start(body.tracks, body.out_dir, body.seconds)}
    except ValueError as e:
        raise HTTPException(400, str(e))


@app.get("/api/music/op/{op_id}")
def music_op(op_id: str):
    from core import music_gen
    o = music_gen.status(op_id)
    if not o:
        raise HTTPException(404, "no such op")
    return o


@app.get("/api/jigsaw/flow/ops")
def jigsaw_flow_ops():
    return {"ops": _flow().ops(), "videos": _flow().pending_videos()}


@app.get("/api/jigsaw/flow/op/{op_id}")
def jigsaw_flow_op(op_id: str):
    o = _flow().op_status(op_id)
    if not o:
        raise HTTPException(404, "Islem bulunamadi")
    return o


@app.get("/api/generate/{job_id}")
def generate_status(job_id: str):
    j = _gen_ready().get_job(job_id)
    if not j:
        raise HTTPException(404, "Is bulunamadi")
    return j


@app.delete("/api/generate/{job_id}")
def generate_delete(job_id: str, keep_file: bool = False):
    if not _gen_ready().delete_job(job_id, remove_file=not keep_file):
        raise HTTPException(404, "Is bulunamadi")
    return {"deleted": job_id}


@app.post("/api/generate/{job_id}/cancel")
def generate_cancel(job_id: str):
    if not _gen_ready().cancel_job(job_id):
        raise HTTPException(400, "Is iptal edilebilir durumda degil")
    return {"cancelled": job_id}


@app.post("/api/generate/{job_id}/move")
def generate_move(job_id: str, body: MoveRequest):
    if not _gen_ready().move_job(job_id, body.delta):
        raise HTTPException(400, "Is kuyrukta degil veya zaten ucta")
    return _gen_ready().queue_state()


@app.post("/api/generate/{job_id}/meta")
def generate_meta(job_id: str, body: JobMetaRequest):
    j = _gen_ready().set_meta(job_id, favorite=body.favorite, note=body.note)
    if not j:
        raise HTTPException(404, "Is bulunamadi")
    return j


@app.get("/api/generate/{job_id}/thumb")
def generate_thumb(job_id: str, size: int = 360):
    """Galeri icin kucuk JPEG onizleme (video islerde ilk kare)."""
    t = _gen_ready().thumb(job_id, max(64, min(1024, size)))
    if not t:
        raise HTTPException(404, "Onizleme yok")
    return FileResponse(t, media_type="image/jpeg",
                        headers={"Cache-Control": "public, max-age=604800"})


# Uretim ciktilarinin tipleri. Gorev eklerinin beyaz listesi (ATTACHMENT_MEDIA_TYPES)
# video icermez - o liste kullanicidan gelen dosyalar icin bir guvenlik kontrolu;
# buradaki dosyalari ise ComfyUI uretti, kapsami ayri tutuyoruz.
GENERATED_MEDIA_TYPES = {
    ".png": "image/png", ".jpg": "image/jpeg", ".jpeg": "image/jpeg",
    ".webp": "image/webp", ".gif": "image/gif",
    ".mp4": "video/mp4", ".webm": "video/webm", ".mov": "video/quicktime",
    ".mp3": "audio/mpeg", ".wav": "audio/wav", ".flac": "audio/flac",
    ".ogg": "audio/ogg", ".opus": "audio/ogg", ".m4a": "audio/mp4", ".aac": "audio/aac",
}


@app.get("/api/generate/{job_id}/file")
def generate_file(job_id: str):
    f = _gen_ready().job_file(job_id)
    if not f:
        raise HTTPException(404, "Cikti hazir degil")
    ext = os.path.splitext(f)[1].lower()
    return FileResponse(f, media_type=GENERATED_MEDIA_TYPES.get(ext, "application/octet-stream"),
                        filename=os.path.basename(f), content_disposition_type="inline")


# ------------------------------------------------- CBN (color-by-number) hatti
# Jigsaw hattinin ikizi: 1 uretim (mode="cbn") -> 2 Gelen (etiket) -> 3 Hazir
# (Opus + SAM3 [+ Qwen cizgi] insa) -> 4 Push. Uzun isler arka planda, /op ile.
def _cbn():
    if cbn_flow is None:
        raise HTTPException(503, "CBN akis modulu yuklenemedi")
    return cbn_flow


@app.get("/api/gpu/queue")
def gpu_queue():
    """Ekran karti seridi: calisan is + bekleyenler (uretim, etiketleme, CBN insa, muzik)."""
    from core import gpu_lane
    return gpu_lane.status()


class UnityReviewRequest(BaseModel):
    method: str = Field(min_length=3, max_length=200)
    timeout_seconds: int = Field(default=900, ge=60, le=1800)


@app.post("/api/apps/{app_id}/unity-review")
def start_unity_review(app_id: int, body: UnityReviewRequest):
    from core import unity_review
    a = db().get_app(app_id)
    if a is None:
        raise HTTPException(404, "App not found")
    if a.app_type != "unity":
        raise HTTPException(400, "App is not a Unity project")
    try:
        return unity_review.start(app_id, a.name, a.project_path, body.method, body.timeout_seconds)
    except ValueError as exc:
        raise HTTPException(400, str(exc)) from exc


@app.get("/api/unity-reviews/{op_id}")
def unity_review_status(op_id: str):
    from core import unity_review
    try:
        return unity_review.get(op_id)
    except KeyError as exc:
        raise HTTPException(404, "Unity review not found") from exc


# ------------------------------------------------- Delivery Mod (gorev #363)
# Uygulamalara ne sunulacaginin ac/kapa anahtarlari (rating / safety / voyeur ...).
# Kurallar dagitim worker'inda (KV) yasar; buradan okunur/yazilir,
# degisiklik sonraki manifest isteginde canli. Bkz. core/delivery.py.
def _delivery():
    from core import delivery
    return delivery


class DeliveryRulesRequest(BaseModel):
    default: dict = {}
    apps: dict = {}


@app.get("/api/delivery/overview")
def delivery_overview(pool: str = "jigsaw"):
    """Kurallar + gercek deger dagilimi + uygulama basina sunulan/toplam."""
    return _flow_call(_delivery().overview, pool)


@app.get("/api/delivery/rules")
def delivery_rules(pool: str = "jigsaw"):
    return _flow_call(_delivery().rules, pool)


@app.put("/api/delivery/rules")
def delivery_rules_save(body: DeliveryRulesRequest, pool: str = "jigsaw"):
    """Kurallari worker'a yazar - anlik canli (uygulama guncellemesi gerekmez)."""
    return _flow_call(_delivery().save_rules, {"default": body.default, "apps": body.apps}, pool)


@app.get("/api/delivery/values")
def delivery_values(collection: str = "generic", pool: str = "jigsaw"):
    return _flow_call(_delivery().values, collection, pool)


@app.get("/api/delivery/preview")
def delivery_preview(app: str = "", pool: str = "jigsaw"):
    return _flow_call(_delivery().preview, app, pool)


class DeliveryReindexRequest(BaseModel):
    collection: str = "generic"
    names: list[str] = []
    all: bool = False


@app.post("/api/delivery/reindex")
def delivery_reindex(body: DeliveryReindexRequest):
    """#363b: bucket'ta EXIF'i degisen gorselleri yeniden okut (ad listesi ya da hepsi)."""
    return _flow_call(_delivery().reindex, body.collection, body.names, body.all)


@app.get("/api/delivery/preset")
def delivery_preset(name: str):
    """Hizli on ayar govdesi (istemci bunu bir kural setine yazar)."""
    return _flow_call(_delivery().preset, name)


# ------------------------------------------------- Engel listesi (#385)
# Kurallar ALANLARA gore filtreler; engel listesi TEK TEK ogeyi kapatir
# (resim / koleksiyon / kart / deste / sunucu seviyesi). Kurallardan SONRA
# uygulanir ve `updated` damgasi kenar onbellek anahtarina girer - Kaydet
# aninda canli. Bkz. core/delivery.py, design/delivery_normalizer.md.
class DeliveryBlockRequest(BaseModel):
    global_: dict = Field(default_factory=dict, alias="global")
    apps: dict = Field(default_factory=dict)

    model_config = {"populate_by_name": True}


@app.get("/api/delivery/block")
def delivery_block(pool: str = "jigsaw"):
    return _flow_call(_delivery().block, pool)


@app.put("/api/delivery/block")
def delivery_block_save(body: DeliveryBlockRequest, pool: str = "jigsaw"):
    """Engel listesini worker'a yazar - anlik canli."""
    return _flow_call(_delivery().save_block,
                      {"global": body.global_, "apps": body.apps}, pool)


@app.get("/api/delivery/catalog")
def delivery_catalog(pool: str = "jigsaw"):
    """Engel tarayicisinin listesi: koleksiyon/deste/seviye + kapak gorseli."""
    return _flow_call(_delivery().catalog, pool)


# ------------------------------------------------- Normalizer (#385)
# Uc icerik havuzundaki HER gorselin ayni semayla etiketli olmasini saglar:
# eksik/uyumsuz metadata'yi YEREL Ollama ile uretir, EXIF'i yazar, dosyayi ayni
# anahtara geri koyar ve worker'in okudugu indeksi yayinlar. Op olarak calisir:
# ilerleme `/api/queue`'da, iptal `/api/queue/cancel` ile.
def _normalizer():
    from core import asset_normalizer
    return asset_normalizer


class NormalizeRunRequest(BaseModel):
    pool: str = "gallery-hot"
    dry_run: bool = False
    limit: int = 0
    force: bool = False


@app.get("/api/normalize/pools")
def normalize_pools():
    """Havuzlar + kovadaki gorsel sayilari."""
    return _flow_call(_normalizer().pools)


@app.get("/api/normalize/status")
def normalize_status():
    """Havuz basina calisan op (ilerleme) + son rapor."""
    return _flow_call(_normalizer().status)


@app.post("/api/normalize/run")
def normalize_run(body: NormalizeRunRequest):
    """Havuzu normalize etmeye baslar; op kimligini dondurur."""
    op_id = _flow_call(_normalizer().run, body.pool, body.dry_run, body.limit, body.force)
    return {"ok": True, "op": op_id, "pool": body.pool, "dry_run": body.dry_run}


@app.post("/api/normalize/cancel")
def normalize_cancel(op_id: str):
    return _flow_call(_normalizer().cancel, op_id)


@app.get("/api/normalize/report")
def normalize_report(pool: str = ""):
    return _flow_call(_normalizer().report, pool)


# ------------------------------------------------- Kovalar (gorev #381)
# R2 kovalarinin kendisi: gezinme, basliklar, onizleme, silme/takedown, sunucu
# tarafi kopya, baslik onarimi ve farklar. Kayit defteri config/r2_buckets.json,
# is mantigi core/r2_control.py; kimlik dosyasi ayardan okunur, depoya girmez.
def _r2():
    from core import r2_control
    return r2_control


def _r2_client(request: Request, verilen: str = "") -> str:
    """Denetim defterine yazilan istemci adi (anahtar/gizli bilgi degil)."""
    return (verilen or request.headers.get("User-Agent", "") or "bilinmiyor")[:120]


class R2DeleteRequest(BaseModel):
    """Silme/takedown - yazili onay zorunlu, tek cagrida en fazla 500 anahtar."""
    bucket: str
    keys: list[str] = []
    takedown: bool = False       # ikiz (ESKI) kovadaki karsiligini da sil
    confirm: str = ""            # kullanicinin yazdigi kova adi
    client: str = ""


class R2CopyRequest(BaseModel):
    """Sunucu tarafi kopya: tek anahtar ya da onek agaci."""
    src_bucket: str
    dst_bucket: str
    src_key: str = ""
    dst_key: str = ""
    src_prefix: str = ""
    dst_prefix: str = ""
    client: str = ""


class R2HeaderRequest(BaseModel):
    bucket: str
    prefix: str = ""
    client: str = ""


@app.get("/api/r2/buckets")
def r2_buckets(refresh: bool = False, bucket: str = ""):
    """Kova kayit defteri + nesne sayisi / toplam bayt (diskte onbellekli).

    `refresh=true` sayimi yeniden yapar (yalniz listeleme - bayt inmez);
    `bucket=` verilirse yalniz o kova sayilir.
    """
    return _flow_call(_r2().buckets, refresh, bucket)


@app.get("/api/r2/list")
def r2_list(bucket: str, prefix: str = "", cursor: str = "", limit: int = 200):
    """Klasor gibi gezinme: alt klasorler + nesneler (genel adres ve onizleme bayragi ile)."""
    return _flow_call(_r2().list_prefix, bucket, prefix, cursor, limit)


@app.get("/api/r2/head")
def r2_head(bucket: str, key: str):
    """Bir nesnenin basliklari + onbellek standardina uygunlugu + ikiz anahtari."""
    return _flow_call(_r2().head, bucket, key)


@app.get("/api/r2/thumb")
def r2_thumb(bucket: str, key: str, size: int = 220):
    """Kucuk JPEG onizleme. Video / hareketli webp / 2 MB ustu nesne INDIRILMEZ:
    415 ile tipli bir "onizleme yok" yaniti doner, istemci ikon + boyut gosterir."""
    r2 = _r2()
    try:
        t = _flow_call(r2.thumb, bucket, key, max(64, min(512, size)))
    except r2.NoPreview as e:
        return JSONResponse(status_code=415,
                            content={"detail": "onizleme yok (%s)" % e.reason,
                                     "preview": "none", "reason": e.reason,
                                     "size": e.size, "content_type": e.content_type})
    return FileResponse(t, media_type="image/jpeg",
                        headers={"Cache-Control": "public, max-age=604800"})


@app.post("/api/r2/delete-plan")
def r2_delete_plan(body: R2DeleteRequest):
    """Silmeden ONCE: hangi kovada hangi anahtarlar gidecek (onay penceresi)."""
    return _flow_call(_r2().takedown_plan, body.bucket, body.keys)


@app.post("/api/r2/delete")
def r2_delete(body: R2DeleteRequest, request: Request):
    """Nesneleri siler. GERI ALINAMAZ.

    `confirm` kova adiyla birebir ayni olmali; tek cagrida en fazla 500 anahtar.
    `takedown=true` ayrica ESKI ikizdeki karsiligini da siler - strike yaniti
    YENI ve ESKI kopyayi birlikte dusurmek zorunda. Her cagri denetim defterine
    (server/data/r2_audit.log) yazilir.
    """
    return _flow_call(_r2().delete, body.bucket, body.keys, body.takedown,
                      body.confirm, _r2_client(request, body.client))


@app.post("/api/r2/copy")
def r2_copy(body: R2CopyRequest, request: Request):
    """Sunucu tarafi kopya (Cloudflare icinde calisir - bu hattan bayt gecmez)."""
    return {"op": _flow_call(_r2().copy, body.src_bucket, body.dst_bucket,
                             body.src_key, body.dst_key, body.src_prefix,
                             body.dst_prefix, _r2_client(request, body.client))}


@app.post("/api/r2/fix-headers")
def r2_fix_headers(body: R2HeaderRequest, request: Request):
    """Onbellek standardindan sapan Cache-Control'u yerinde duzeltir (arka plan)."""
    return {"op": _flow_call(_r2().fix_headers, body.bucket, body.prefix,
                             _r2_client(request, body.client))}


@app.get("/api/r2/diff")
def r2_diff(rating: str = "hot", collection: str = ""):
    """Yerel "Push edilmis" klasoru <-> kova: kovada eksik, yerelde eksik, boyut farki."""
    return _flow_call(_r2().diff, rating, collection)


@app.get("/api/r2/twin-diff")
def r2_twin_diff(bucket: str):
    """YENI kova <-> ESKI ikizi (ay sonu emeklilik listesinin ihtiyaci olan fark)."""
    return _flow_call(_r2().twin_diff, bucket)


@app.get("/api/r2/audit")
def r2_audit(limit: int = 50):
    """Denetim defterinin sonu - en yeni kayit basta."""
    return {"entries": _flow_call(_r2().audit_tail, limit)}


@app.get("/api/r2/ops")
def r2_ops():
    return {"ops": _r2().ops()}


@app.get("/api/r2/op/{op_id}")
def r2_op(op_id: str):
    o = _r2().op_status(op_id)
    if not o:
        raise HTTPException(404, "Islem bulunamadi")
    return o


@app.post("/api/r2/op/{op_id}/cancel")
def r2_op_cancel(op_id: str):
    return _r2().cancel_op(op_id)


@app.get("/api/queue")
def unified_queue():
    """#299: TEK Sira ekrani. Serit biletleri (op ilerlemesi eklenmis) +
    comfy_gen kuyrugunda bekleyen isler tek govdede:
    {"running": bilet|null, "waiting": [bilet], "comfy_pending": [is],
     "depth": int, "recent": [bilet]}. Bilet: {id,kind,label,op_id,job_id,
     total,queued_at,...,"op":{done,total,message,...}|null,"job":{...}|null}."""
    from core import queue_view
    return queue_view.snapshot()


class QueueCancelRequest(BaseModel):
    """#352: birlesik siradan iptal - bilet, op ya da comfy isi kimligiyle."""
    ticket_id: str = ""
    op_id: str = ""
    job_id: str = ""


@app.post("/api/queue/cancel")
def unified_queue_cancel(body: QueueCancelRequest):
    """#352: Sira ekranindaki HER SATIR iptal edilebilir.

    * comfy isi (job_id): kuyruktan cikar / calisani keser (comfy_gen.cancel_job)
    * akis op'u (op_id): op defterine bayrak + actigi comfy isleri + serit bileti
      (jigsaw_flow.cancel_op); govde bir sonraki ilerleme adiminda durur
    * yalniz bilet (ticket_id): bilet op/is tasiyorsa onlara cevrilir, bekleyen
      bilet seritten dusurulur
    """
    from core import gpu_lane
    from core import jigsaw_flow as JF
    op_id, job_id = (body.op_id or "").strip(), (body.job_id or "").strip()
    tid = (body.ticket_id or "").strip()
    if tid and not (op_id or job_id):
        st = gpu_lane.status()
        adaylar = ([st["running"]] if st.get("running") else []) + (st.get("waiting") or [])
        for w in adaylar:
            if w and w.get("id") == tid:
                op_id, job_id = w.get("op_id") or "", w.get("job_id") or ""
                break
    out = {"ok": False, "job": False, "op": None, "ticket": None}
    if job_id.startswith("build:"):
        try:
            out["job"] = bool(deploy_engine().cancel(int(job_id.split(":", 1)[1])).get("ok"))
        except ValueError:
            raise HTTPException(400, "gecersiz build kimligi")
    elif job_id:
        try:
            out["job"] = bool(_gen_ready().cancel_job(job_id))
        except Exception:
            out["job"] = False
    if op_id:
        out["op"] = JF.cancel_op(op_id)
    if tid:
        out["ticket"] = gpu_lane.cancel_ticket(ticket_id=tid)
    out["ok"] = bool(out["job"] or (out["op"] or {}).get("ok")
                     or (out["ticket"] or {}).get("cancelled"))
    if not out["ok"]:
        raise HTTPException(400, (out["op"] or {}).get("detail")
                            or "iptal edilecek is bulunamadi")
    return out


@app.get("/api/cbn/profiles")
def cbn_profiles():
    return _flow_call(_cbn().profiles)


@app.get("/api/cbn/flow/ratings")
def cbn_flow_ratings():
    """Dereceler + klasor kokleri."""
    f = _cbn()
    return {"ratings": _flow_call(f.ratings),
            "paths": {r["id"]: _flow_call(f.paths, r["id"]) for r in f.ratings()}}


@app.get("/api/cbn/flow/collections")
def cbn_flow_collections(rating: str = "hot"):
    return _flow_call(_cbn().collections, rating)


@app.get("/api/cbn/flow/list")
def cbn_flow_list(rating: str = "hot", stage: str = "incoming",
                  collection: str = "", limit: int = 200, offset: int = 0):
    return _flow_call(_cbn().list_items, rating, stage, collection, limit, offset)


@app.get("/api/cbn/flow/meta")
def cbn_flow_meta(rating: str, stage: str, id: str):
    """#318: EXIF etiketleri + yan dosya + Gelen ara ciktilari (nesne listesi,
    SAM/cizgi var mi). Gelen on izlemesi "Nesneler" sekmesini bundan doldurur."""
    return _flow_call(_cbn().item_meta, rating, stage, id)


@app.get("/api/cbn/flow/thumb")
def cbn_flow_thumb(rating: str, stage: str, id: str, kind: str = "image", size: int = 360):
    # #318: kind=lineart|segments Gelen'de de calisir (ara ciktilar <stem>.work/)
    t = _flow_call(_cbn().thumb, rating, stage, id, kind, max(64, min(1024, size)))
    if not t:
        raise HTTPException(404, "Onizleme yok")
    return FileResponse(t, media_type="image/jpeg",
                        headers={"Cache-Control": "public, max-age=604800"})


@app.get("/api/cbn/flow/file")
def cbn_flow_file(rating: str, stage: str, id: str, kind: str = "image"):
    p = _flow_call(_cbn().item_path, rating, stage, id, kind)
    if not p:
        raise HTTPException(404, "Dosya yok")
    tip = GENERATED_MEDIA_TYPES.get(os.path.splitext(p)[1].lower(), "application/octet-stream")
    if p.endswith(".svg"):
        tip = "image/svg+xml"
    elif p.endswith(".json"):
        tip = "application/json"
    return FileResponse(p, media_type=tip, filename=os.path.basename(p))


@app.post("/api/cbn/flow/stage")
def cbn_flow_stage(body: FlowStageRequest):
    """1 -> 2. Uretim islerini Gelen'e yazar ve EXIF etiketler."""
    if not body.jobs:
        raise HTTPException(400, "is secilmedi")
    return {"op": _flow_call(_cbn().stage_jobs, body.jobs, body.rating, body.agent)}


@app.post("/api/cbn/flow/retag")
def cbn_flow_retag(body: FlowStageRequest):
    """Gelen'deki varliklari yeniden etiketler (jobs alani = varlik id'leri)."""
    if not body.jobs:
        raise HTTPException(400, "varlik secilmedi")
    return {"op": _flow_call(_cbn().retag, body.rating, body.jobs, body.agent)}


@app.post("/api/cbn/flow/objects")
def cbn_flow_objects(body: FlowItemsRequest):
    """Asama A: secili Gelen varliklari icin nesne listesi (parti halinde)."""
    if not body.ids:
        raise HTTPException(400, "varlik secilmedi")
    return {"op": _flow_call(_cbn().stage_objects, body.rating, body.ids)}


@app.post("/api/cbn/flow/sam")
def cbn_flow_sam(body: FlowItemsRequest):
    """Asama B: SAM3 maskeleri (parti halinde, model bir kez yuklenir)."""
    if not body.ids:
        raise HTTPException(400, "varlik secilmedi")
    return {"op": _flow_call(_cbn().stage_sam, body.rating, body.ids)}


@app.post("/api/cbn/flow/lineart")
def cbn_flow_lineart(body: FlowItemsRequest):
    """Asama C (hot): cizgi sayfasi (parti halinde).
    #319: body.method = anyline (varsayilan) | qwen; bos = settings hot_cbn.lineart."""
    if not body.ids:
        raise HTTPException(400, "varlik secilmedi")
    return {"op": _flow_call(_cbn().stage_lineart, body.rating, body.ids, body.method)}


@app.post("/api/cbn/flow/build")
def cbn_flow_build(body: FlowItemsRequest):
    """2 -> 3. Secili Gelen varliklarini koleksiyona insa eder (uzun surer)."""
    if not body.ids:
        raise HTTPException(400, "varlik secilmedi")
    return {"op": _flow_call(_cbn().build, body.rating, body.ids, body.collection)}


@app.post("/api/cbn/flow/push")
def cbn_flow_push(body: FlowItemsRequest):
    """3 -> 4. R2'ye yukler ve Pushed'a tasir. GERI ALINAMAZ."""
    if not body.ids:
        raise HTTPException(400, "varlik secilmedi")
    return {"op": _flow_call(_cbn().push, body.rating, body.ids)}


@app.post("/api/cbn/flow/delete")
def cbn_flow_delete(body: FlowItemsRequest):
    if not body.ids:
        raise HTTPException(400, "varlik secilmedi")
    return _flow_call(_cbn().remove, body.rating, body.stage, body.ids)


@app.get("/api/cbn/flow/ops")
def cbn_flow_ops():
    return {"ops": _flow().ops()}


@app.get("/api/cbn/flow/op/{op_id}")
def cbn_flow_op(op_id: str):
    o = _flow().op_status(op_id)
    if not o:
        raise HTTPException(404, "islem yok")
    return o


# ------------------------------------------------- Kart Modu (gorev #321)
# Hot Card Games koleksiyon kartlari. Kullanicinin dort asamasi (design/kart_modu.md
# bolum 0): 1 Still -> 2 Video (LTX i2v) -> 3 WebP (SAM3 kesim + sheet) -> 4 Push
# (manifest push'un ICINDE uretilir, once dosyalar sonra manifest; geri alinamaz).
# Iki tur: card (Normal) ve dealer (Krupiye). Uzun isler arka planda, /op ile.
def _card():
    if card_flow is None:
        raise HTTPException(503, "Kart akis modulu yuklenemedi")
    return card_flow


class CardCollectionCreateRequest(BaseModel):
    id: str
    name: str = ""
    theme: str = ""
    jokers: int = 0               # 0 | 2
    kind: str = "card"            # card | dealer (dealer bu uctan da acilabilir)
    style: str = "realistic"
    gesture: str = "idle"         # #324: krupiye varsayilan jesti
    outfit: str = ""              # #324: krupiye kiyafeti (bos = rotasyondan)


class CardDealerCreateRequest(BaseModel):
    """#323/#324: `id` ya da `name` ile krupiye acilir."""
    id: str = ""
    name: str = ""
    theme: str = ""
    gesture: str = "idle"
    outfit: str = ""


class CardStageRequest(BaseModel):
    """Uretilenler'den bir isi rutbenin still'i yapar (rutbe bos = Gelen klasoru)."""
    collection: str = ""
    rank: str = ""
    job_id: str = ""
    file: str = ""
    kind: str = "card"


class CardStillsRequest(BaseModel):
    collection: str
    ranks: list[str] = []
    kind: str = "card"
    n: int = 1


class CardRewriteRequest(BaseModel):
    collection: str
    kind: str = "card"
    theme: str = ""


class CardTemplateRequest(BaseModel):
    collection: str
    rank: str
    kind: str = "card"
    template: dict = {}          # eksen degerleri + locked[] + manual


class CardAxisRequest(BaseModel):
    collection: str
    axis: str
    value: str
    kind: str = "card"
    lock: bool = True
    ranks: list[str] = []


class CardRollRequest(BaseModel):
    collection: str
    kind: str = "card"
    ranks: list[str] = []        # bos = hepsi
    axes: list[str] = []         # bos = butun eksenler


class CardSettingsRequest(BaseModel):
    collection: str
    kind: str = "card"
    model: str | None = None          # zimage | qwen
    face_detail: bool | None = None   # yuz rotusu acik/kapali
    video_engine: str | None = None   # #357: ltx | wan


class CardThemeRequest(BaseModel):
    collection: str
    theme: str
    kind: str = "card"


class PromptSmithRequest(BaseModel):
    """#337: butun kiplerin ortak prompt yazari - tek uc, bes is."""
    op: str                      # enrich | normalize | variants | motion | looks
    prompt: str = ""
    mode: str = "free"           # free | jigsaw | cbn | card | character
    n: int = 3                   # variants
    hint: str = ""               # enrich ipucu / motion ipucu
    subject: str = ""            # motion: goruntudeki ozne
    theme: str = ""              # looks
    ranks: list[str] = []        # looks
    kind: str = "card"           # looks: card | dealer


class CardPickRequest(BaseModel):
    collection: str
    rank: str
    file: str
    kind: str = "card"


class CardEditRequest(BaseModel):
    collection: str
    rank: str
    prompt: str
    kind: str = "card"
    nsfw: bool = False      # #361: MCNL LoRA'li duzenleme (sinirsiz)


class CardAnimDeleteRequest(BaseModel):
    collection: str
    rank: str
    anim: str
    kind: str = "card"


class CardAnimateRequest(BaseModel):
    collection: str
    ranks: list[str] = []
    gesture: str = "idle"   # hazir anahtar YA DA serbest hareket cumlesi (#335)
    kind: str = "card"
    anim: str = ""          # #338: bos/idle = kokteki ana animasyon
    pool_only: bool = False  # #357: True = yalniz havuza, etiket atama yok
    engine: str = ""         # #357: ltx | wan (bos = koleksiyon ayari)


class CardVideoAssignRequest(BaseModel):
    """#357: havuzdaki videoyu bir animasyon etiketine ata."""
    collection: str
    rank: str
    video: str
    tag: str = "idle"
    kind: str = "card"


class CardCutRequest(BaseModel):
    collection: str
    ranks: list[str] = []
    mode: str = "sam"             # sam | hybrid (eski yesil Grok masterlari)
    kind: str = "card"
    dealers_v3: bool = False
    anim: str = ""          # #338: bos/idle = kokteki ana animasyon; "*" = videosu olan hepsi (#362)


class CardAnimateSetRequest(BaseModel):
    """#362: secili kartlarin her birine ANIM_SET (idle + victory) uretir."""
    collection: str
    ranks: list[str] = []
    kind: str = "card"
    engine: str = ""


class CardReanimateRequest(BaseModel):
    """Gece modu: still -> i2v -> kesim tek zincirde. collection "all" = hepsi."""
    collection: str = "all"
    gesture: str = "idle"
    kind: str = "card"
    include_dealers: bool = False
    dealers_v3: bool = False
    restill_first: bool = False   # #325: once yesil fonlari duz acik griye al
    realify_first: bool = False   # #325: once anime koleksiyonlari gercekci yap


class CardRestillRequest(BaseModel):
    """#325: yesil fonlu still'leri duz acik gri studyo fonuna cevirir.
    `force` zaten gri olanlari da yeniden isler (varsayilan: atlanir)."""
    collection: str = "all"
    kind: str = "card"
    include_dealers: bool = True
    force: bool = False
    ranks: list[str] = []


class CardRealifyRequest(BaseModel):
    """#325: anime stilli koleksiyonun still'lerini gercekci kadina cevirir
    (edit_qwen). Koleksiyonun id/ad'i degismez, yalniz gorseller + `style`."""
    collection: str
    kind: str = "card"
    ranks: list[str] = []


class CardRecutRequest(BaseModel):
    collection: str = "all"
    kind: str = "card"
    include_dealers: bool = False
    dealers_v3: bool = False


class CardManifestRequest(BaseModel):
    """Kuru calisma / onizleme: manifest'i uretir ama YUKLEMEZ."""
    dealers_v3: bool = False
    out_dir: str = ""
    published_only: bool = False


class CardPushRequest(BaseModel):
    collection: str
    kind: str = "card"
    ranks: list[str] = []
    dealers_v3: bool = False


class CardMigrateRequest(BaseModel):
    """Grok masterlarini card.root altina KOPYALAR (kaynak silinmez)."""
    collection: str = ""
    include_dealers: bool = True
    dry_run: bool = False


@app.get("/api/card/profiles")
def card_profiles():
    """Dropdown profilleri (card/dealer) + turler + jestler + v3 geometrisi."""
    return _flow_call(_card().profiles)


@app.get("/api/card/flow/profiles")
def card_flow_profiles():
    return _flow_call(_card().profiles)


@app.get("/api/card/flow/collections")
def card_flow_collections(kind: str = ""):
    """Koleksiyon listesi (kart + krupiye): kapak, sayaclar, asama bayraklari."""
    return _flow_call(_card().collections, kind)


@app.post("/api/card/flow/collections")
def card_flow_collection_create(body: CardCollectionCreateRequest):
    """Yeni koleksiyon: 13 (+2 joker) rutbe icin 1'er still kuyruga girer (asama 1).
    Rutbe basina ten/sac/kiyafet/poz rotasyonu collection.json'a yazilir."""
    if (body.kind or "card").lower() == "dealer":
        # #324: studyo krupiyeyi de bu uctan aciyor (gesture/outfit govdede).
        return _flow_call(_card().dealer_create, body.id, body.name, body.theme,
                          body.gesture, body.outfit)
    return _flow_call(_card().create, body.id, body.name, body.theme, body.jokers,
                      body.kind, body.style)


@app.post("/api/card/flow/dealers")
def card_flow_dealer_create(body: CardDealerCreateRequest):
    """Yeni krupiye: _Dealers/<ad>/ tek ogeli koleksiyon (rutbe ["main"]) + 1 still."""
    return _flow_call(_card().dealer_create, body.id or body.name, body.name, body.theme,
                      body.gesture, body.outfit)


@app.get("/api/card/flow/collection")
def card_flow_collection(id: str, kind: str = "card"):
    """Koleksiyon detayi: her rutbenin still/video/sheet/push bayraklari + guard."""
    return _flow_call(_card().collection, id, kind)


@app.post("/api/card/flow/stage")
def card_flow_stage(body: CardStageRequest):
    """Uretilenler'deki bir isi (Kart Modu filtresi) rutbeye still olarak baglar."""
    return _flow_call(_card().stage, body.collection, body.rank, body.job_id,
                      body.kind, body.file)


@app.post("/api/card/flow/stills")
def card_flow_stills(body: CardStillsRequest):
    """Asama 1: secili rutbeler icin still uretir, otomatik kabul eder."""
    return {"op": _flow_call(_card().stills, body.collection, body.ranks, body.kind, body.n)}


@app.get("/api/card/flow/templates")
def card_flow_templates(collection: str, kind: str = "card"):
    """#347: koleksiyonun 13 sablonu + karistirici listeleri + onizleme."""
    return _flow_call(_card().templates, collection, kind)


@app.post("/api/card/flow/templates/axis")
def card_flow_set_axis(body: CardAxisRequest):
    """#347: bir ekseni butun rutbelere yazar ve (varsayilan) kilitler."""
    return _flow_call(_card().set_axis, body.collection, body.axis, body.value,
                      body.kind, body.lock, body.ranks)


@app.post("/api/card/flow/templates/roll")
def card_flow_roll(body: CardRollRequest):
    """#347: kilitli OLMAYAN eksenleri yeniden karistirir."""
    return _flow_call(_card().roll_templates, body.collection, body.kind,
                      body.ranks, body.axes)


@app.post("/api/card/flow/templates")
def card_flow_set_template(body: CardTemplateRequest):
    """#347: tek sablonu yazar (eksenler, kilitler, manuel metin)."""
    return _flow_call(_card().set_template, body.collection, body.rank,
                      body.template, body.kind)


@app.post("/api/card/flow/settings")
def card_flow_settings(body: CardSettingsRequest):
    """#353: koleksiyonun uretim ayarlari - model (zimage|qwen) ve yuz rotusu.
    #357: video_engine (ltx|wan)."""
    return _flow_call(_card().set_settings, body.collection, body.kind,
                      body.model, body.face_detail, body.video_engine)


@app.post("/api/card/flow/theme")
def card_flow_set_theme(body: CardThemeRequest):
    """#346: koleksiyonun temasini degistirir (promptlara dokunmaz)."""
    return _flow_call(_card().set_theme, body.collection, body.theme, body.kind)


@app.post("/api/card/flow/rewrite-looks")
def card_flow_rewrite_looks(body: CardRewriteRequest):
    """#337: koleksiyonun rutbe promptlarini yerel LLM'e yeniden yazdirir
    (dosyalara dokunmaz - sonra '1 Still' ile yeniden uretilir)."""
    return _flow_call(_card().rewrite_looks, body.collection, body.kind, body.theme)


@app.get("/api/prompt/smith")
def prompt_smith_status():
    """#337: yerel prompt yazari hazir mi + hangi model."""
    try:
        from core import prompt_smith as PS
    except Exception as e:
        return {"ready": False, "model": "", "error": str(e)[:200]}
    try:
        return {"ready": PS.ready(), "model": PS.model_adi(),
                "ops": ["enrich", "normalize", "variants", "motion", "looks"],
                "age_range": [PS.YAS_ALT, PS.YAS_UST]}
    except Exception as e:
        return {"ready": False, "model": "", "error": str(e)[:200]}


@app.post("/api/prompt/smith")
def prompt_smith_run(body: PromptSmithRequest):
    """#337: enrich | normalize | variants | motion | looks - hepsi yerel LLM.

    LLM kapaliysa GIRDI AYNEN doner (istemci bozulmaz), `changed: false` ile."""
    try:
        from core import prompt_smith as PS
    except Exception as e:
        raise HTTPException(503, "prompt_smith yuklenemedi: %s" % str(e)[:200])
    op = (body.op or "").strip().lower()
    try:
        if op == "enrich":
            y = PS.enrich(body.prompt, body.mode, body.hint)
            return {"op": op, "prompt": y, "changed": y.strip() != (body.prompt or "").strip()}
        if op == "normalize":
            y = PS.normalize(body.prompt, body.mode)
            return {"op": op, "prompt": y, "changed": y.strip() != (body.prompt or "").strip()}
        if op == "variants":
            v = PS.variants(body.prompt, body.n, body.mode)
            return {"op": op, "variants": v, "changed": bool(v)}
        if op == "motion":
            y = PS.motion(body.hint or body.prompt, body.subject)
            return {"op": op, "motion": y,
                    "changed": y.strip() != (body.hint or body.prompt or "").strip()}
        if op == "looks":
            d = PS.looks(body.theme, body.ranks, body.kind)
            return {"op": op, "ranks": d, "changed": bool(d)}
    except Exception as e:
        raise HTTPException(400, str(e)[:300])
    raise HTTPException(400, "bilinmeyen op: %s" % op)


@app.get("/api/card/flow/presets")
def card_flow_presets():
    """#339: hazir koleksiyon kartlari (kart + krupiye). Dosyadan canli okunur."""
    return _flow_call(_card().presets)


@app.get("/api/card/flow/anims")
def card_flow_anims(collection: str, rank: str = "", kind: str = "card"):
    """#338: rutbenin animasyonlari (idle once). Her oge {name, video, sheet, thumb, stage}."""
    return {"anims": _flow_call(_card().anims_of, collection, rank or _card().MAIN, kind)}


@app.delete("/api/card/flow/anim")
def card_flow_anim_delete(collection: str, rank: str = "", anim: str = "", kind: str = "card"):
    """#338: bir animasyonu siler. idle silinemez - kartin ana animasyonudur."""
    return _flow_call(_card().anim_delete, collection, rank or _card().MAIN, anim, kind)


@app.get("/api/card/flow/candidates")
def card_flow_candidates(collection: str, rank: str, kind: str = "card"):
    """#336: rutbenin aday still'leri (secilebilir/silinebilir dosya adlari).
    #356: `revs` = ad -> mtime; istemci kucuk resim URL'sine `v=` ekler."""
    return {"candidates": _flow_call(_card().candidates, collection, rank, kind),
            "revs": _flow_call(_card().candidate_revs, collection, rank, kind)}


@app.post("/api/card/flow/pick")
def card_flow_pick(body: CardPickRequest):
    """#336: bir adayi secili still yapar; onceki still aday olarak saklanir."""
    return _flow_call(_card().pick, body.collection, body.rank, body.file, body.kind)


@app.delete("/api/card/flow/candidate")
def card_flow_candidate_delete(collection: str, rank: str, file: str, kind: str = "card"):
    """#336: bir adayi siler (secili still'e dokunmaz)."""
    return _flow_call(_card().delete_candidate, collection, rank, file, kind)


@app.delete("/api/card/flow/rank")
def card_flow_rank_clear(collection: str, rank: str, kind: str = "card"):
    """#352: rutbeyi bosa dondurur - still/aday/video/sheet/animasyon silinir,
    klasor kalir. Krupiyede rank=main."""
    return _flow_call(_card().clear_rank, collection, rank, kind)


@app.delete("/api/card/flow/collection")
def card_flow_collection_delete(id: str, kind: str = "card"):
    """#352: koleksiyonu / krupiyeyi klasoruyle siler. GERI ALINAMAZ (R2 kalir)."""
    return _flow_call(_card().delete_collection, id, kind)


@app.post("/api/card/flow/edit")
def card_flow_edit(body: CardEditRequest):
    """Duzenle: kabul edilmis still'i kisa bir cumleyle duzeltir (edit_qwen)."""
    return {"op": _flow_call(_card().edit, body.collection, body.rank, body.prompt, body.kind,
                             body.nsfw)}


@app.post("/api/card/flow/animate")
def card_flow_animate(body: CardAnimateRequest):
    """Asama 2: still -> FLF2V video (jest/serbest prompt + kilitli kamera), guard.
    #357: cikti havuza girer; pool_only degilse `anim` etiketine atanir."""
    return {"op": _flow_call(_card().animate, body.collection, body.ranks,
                             body.gesture, body.kind, body.anim, body.pool_only, body.engine)}


@app.post("/api/card/flow/animate-set")
def card_flow_animate_set(body: CardAnimateSetRequest):
    """#362: her karta 2 animasyon (idle + victory) - toplu '2 Video' bunu cagirir."""
    return {"op": _flow_call(_card().animate_set, body.collection, body.ranks, body.kind,
                             body.engine)}


@app.get("/api/card/flow/videos")
def card_flow_videos(collection: str, rank: str = "", kind: str = "card"):
    """#357: rutbenin video havuzu + animasyon etiketleri."""
    r = rank or _card().MAIN
    return {"videos": _flow_call(_card().videos_of, collection, r, kind),
            "anims": _flow_call(_card().anims_of, collection, r, kind)}


@app.post("/api/card/flow/video/assign")
def card_flow_video_assign(body: CardVideoAssignRequest):
    """#357: havuzdaki videoyu etikete ata (idle = kartin ana animasyonu)."""
    return _flow_call(_card().assign_video, body.collection, body.rank, body.kind,
                      body.video, body.tag)


@app.delete("/api/card/flow/video")
def card_flow_video_delete(collection: str, rank: str, video: str, kind: str = "card"):
    """#357: havuzdan video sil (etiketlere atanmis kopyalar kalir)."""
    return _flow_call(_card().delete_video, collection, rank, kind, video)


@app.delete("/api/card/flow/asset")
def card_flow_asset_delete(collection: str, rank: str, what: str, kind: str = "card",
                           anim: str = ""):
    """#357: secili varligi tek basina sil: what = still | video | sheet (webp)."""
    return _flow_call(_card().delete_asset, collection, rank, kind, what, anim)


@app.post("/api/card/flow/cut")
def card_flow_cut(body: CardCutRequest):
    """Asama 3: SAM3 kesim + 12x6 sheet + thumb + hi-res still (tek gpu_lane bileti)."""
    return {"op": _flow_call(_card().cut, body.collection, body.ranks, body.mode,
                             body.kind, body.dealers_v3, body.anim)}


@app.post("/api/card/flow/reanimate")
def card_flow_reanimate(body: CardReanimateRequest):
    """Gece modu: goc + eksik still + (#325 gercekci/gri fon) + i2v + kesim tek op
    zincirinde (all = hepsi)."""
    return {"op": _flow_call(_card().reanimate, body.collection, body.gesture, body.kind,
                             body.include_dealers, body.dealers_v3,
                             body.restill_first, body.realify_first)}


@app.post("/api/card/flow/restill")
def card_flow_restill(body: CardRestillRequest):
    """#325: her still'in YESIL fonunu duz acik gri studyo fonuna cevirir (kadin
    aynen kalir). Ilk hal `still_green.png` olarak saklanir; zaten gri olanlar
    atlanir; SAM'in bulamadigi rutbeye DOKUNULMAZ, op mesajinda listelenir."""
    return {"op": _flow_call(_card().restill, body.collection, body.kind,
                             body.include_dealers, body.force, body.ranks)}


@app.post("/api/card/flow/realify")
def card_flow_realify(body: CardRealifyRequest):
    """#325: anime still'leri gercekci kadina cevirir (edit_qwen), eskisini
    `still_anime.png` olarak saklar, bitince collection.json style -> realistic."""
    return {"op": _flow_call(_card().realify, body.collection, body.kind, body.ranks)}


@app.post("/api/card/flow/recut")
def card_flow_recut(body: CardRecutRequest):
    """Yedek yol: eski Grok videolarini hybrid (chroma + SAM) kiple yeniden keser."""
    return {"op": _flow_call(_card().recut, body.collection, body.kind,
                             body.include_dealers, body.dealers_v3)}


@app.get("/api/card/flow/manifest")
def card_flow_manifest_preview(kind: str = "", preview: int = 1, dealers_v3: bool = False,
                               published_only: bool = False):
    """#323: SALT OKUNUR onizleme - dosya yazmaz, yuklemez. Gercek yayin push icinde."""
    res = _flow_call(_card().manifest, dealers_v3, "", published_only, True)
    return {k: v for k, v in res.items() if k != "file"}


@app.post("/api/card/flow/manifest")
def card_flow_manifest(body: CardManifestRequest):
    """Manifest onizlemesi (kuru calisma) - YUKLEMEZ. Gercek yayin push icindedir."""
    res = _flow_call(_card().manifest, body.dealers_v3, body.out_dir, body.published_only)
    return {k: v for k, v in res.items() if k != "manifest"}


@app.post("/api/card/flow/push")
def card_flow_push(body: CardPushRequest):
    """Asama 4: once dosyalar sonra manifest, R2 cards. GERI ALINAMAZ."""
    return {"op": _flow_call(_card().push, body.collection, body.kind, body.ranks,
                             body.dealers_v3)}


@app.post("/api/card/flow/migrate")
def card_flow_migrate(body: CardMigrateRequest):
    """Grok masterlarini card.root altina KOPYALAR (kaynak silinmez); dry_run plani verir."""
    return _flow_call(_card().migrate, body.collection, body.include_dealers, body.dry_run)


@app.get("/api/card/flow/thumb")
def card_flow_thumb(collection: str = "", rank: str = "", kind: str = "still",
                    view: str = "", type: str = "card", size: int = 360,
                    rel: str = "", v: str = ""):
    """Onizleme. Iki parametre kalibi da gecerlidir:

      telefon (#323): ?collection=&rank=&kind=still|frame|thumb&type=card|dealer&size=&v=
      studyo  (#324): ?collection=&rank=&view=still|video|cut|sheet|cover&type=
      dogrudan       : ?rel=<card.root'a gore yol>

    `cut`/`frame` ALFALI PNG doner (damali zemin uzerinde gosterilir), digerleri
    onbellekli JPEG kucuk resimdir. `v` yalniz onbellek kiricidir.
    """
    # #363: studyo turu `kind=card|dealer` diye gonderir (view= ile birlikte);
    # telefon `type=` kullanir. Krupiye kucuk resimleri bu yuzden 404 donuyordu.
    if view and kind in ("card", "dealer") and type == "card":
        type = kind
    a = _flow_call(_card().asset, collection, rank, view or kind, type, rel)
    if not a:
        raise HTTPException(404, "Onizleme yok")
    onbellek = {"Cache-Control": "public, max-age=604800"}
    if rel:
        # #356: ?rel= (aday still'leri) ad yeniden kullanilan dosyalardir -
        # tarayici/LAN sayfasi 7 gun tutmasin, her seferinde dogrulasin.
        onbellek = {"Cache-Control": "no-cache"}
    if a.get("media") == "image/png" and (view or kind) in ("cut", "frame"):
        return FileResponse(a["path"], media_type="image/png", headers=onbellek)
    t = _flow_call(_card().thumb, a["rel"], max(64, min(1024, size)))
    if not t:
        raise HTTPException(404, "Onizleme yok")
    return FileResponse(t, media_type="image/jpeg", headers=onbellek)


@app.get("/api/card/flow/file")
def card_flow_file(collection: str = "", rank: str = "", kind: str = "still",
                   view: str = "", type: str = "card", rel: str = "", v: str = ""):
    """Ham dosya: video.mp4 | sheet.webp | still.webp/png | thumb.webp (ya da ?rel=)."""
    if view and kind in ("card", "dealer") and type == "card":     # #363 (bkz. thumb)
        type = kind
    a = _flow_call(_card().asset, collection, rank, view or kind, type, rel)
    if not a:
        raise HTTPException(404, "Dosya yok")
    p = a["path"]
    tip = a.get("media") or GENERATED_MEDIA_TYPES.get(
        os.path.splitext(p)[1].lower(), "application/octet-stream")
    return FileResponse(p, media_type=tip, filename=os.path.basename(p),
                        content_disposition_type="inline")


@app.get("/api/card/flow/ops")
def card_flow_ops():
    return {"ops": _flow().ops()}


@app.get("/api/card/flow/op/{op_id}")
def card_flow_op(op_id: str):
    o = _flow().op_status(op_id)
    if not o:
        raise HTTPException(404, "islem yok")
    return o


# ------------------------------------------------- Karakter Modu (gorev #286)
# Uretim hattinin 4. kipi. Jigsaw/CBN'in dort akisini KOPYALAMAZ; uc asamasi
# var: 1 Karakter (aday -> kabul -> isim), 2 sekiz Yon (Qwen Edit), 3 Animasyon
# (manken/Blender -> Wan Animate 2 ya da saf i2v -> kabul -> SAM3 sprite).
# Uzun isler arka planda, jigsaw/cbn ile ayni op defterinden izlenir.
def _char():
    if character_flow is None:
        raise HTTPException(503, "Karakter akis modulu yuklenemedi")
    return character_flow


async def _json_body(request: Request) -> dict:
    """DELETE govdesi (varsa) - istemciler ya sorgu parametresi ya govde yollar."""
    try:
        raw = await request.body()
        d = json.loads(raw) if raw else {}
        return d if isinstance(d, dict) else {}
    except Exception:
        return {}


class CharacterCreateRequest(BaseModel):
    name: str
    cls: str = Field("", alias="class")
    job_id: str = ""
    file: str = ""
    prompt: str = ""              # #305: kimlik prompt'u (job_id/file yoksa zorunlu)
    kind: str = ""                # #314: female (vars.) | male | animal | machine
    model_config = {"populate_by_name": True}


class CharacterStageRequest(BaseModel):
    name: str
    job_ids: list[str] = []
    jobs: list[str] = []          # eski istemciler bu adi gonderiyor


class CharacterPickRequest(BaseModel):
    name: str
    file: str
    # #305: "look" KALDIRILDI -> base | portrait | dir:<yon> | skin:<slug>:<yon>
    kind: str = "base"


class CharacterDirsRequest(BaseModel):
    name: str
    dirs: list[str] = []
    n: int = 2
    skin: str = ""                # #305: bos = base yonleri, dolu = skin giydirme


class CharacterPipelineRequest(BaseModel):
    """#305: otomatik hattin secili adimlarini yeniden kosar."""
    name: str
    steps: list[str] = []         # bos = portrait + story + dirs


class CharacterEditRequest(BaseModel):
    """#305: ince ayar - kabul edilmis gorseli kisa bir cumleyle duzeltir."""
    name: str
    target: str                   # base | portrait | dir:<yon> | skin:<slug>:<yon>
    prompt: str


class CharacterSkinCreateRequest(BaseModel):
    """#305: skin = kutuphanedeki KIYAFET + karakterin base'i (South + 7 yon).

    #313: set YERINE ya da SETIN USTUNE parca kombinasyonu da verilebilir.
    Eski `{name, outfit}` govdesi aynen calisir (pieces bos kalir).
    """
    name: str
    outfit: str = ""              # set kiyafet slug'i (bos birakilabilir)
    skin_name: str = ""           # gorunen ad / skin slug'i (bos = set adi)
    pieces: list[str] = []        # #313: parca slug'lari (kategori sirasiyla uygulanir)


class CharacterOutfitCreateRequest(BaseModel):
    """#305: kiyafet kutuphanesi - hayalet manken urun fotografi."""
    name: str
    prompt: str
    style: str = ""              # #312: '' | 'hot' (yalniz female/male giysisinde)
    template: str = ""           # #312: sablon id'si (outfits/templates)
    category: str = ""           # #313: set|top|bottom|shoes|socks|hat|headgear|accessory|weapon|other
    kind: str = ""               # #314: female (vars.) | male | animal | machine


class CharacterOutfitEditRequest(BaseModel):
    slug: str
    prompt: str


class CharacterSkinEditRequest(BaseModel):
    """#334: skinin South'unu daha da duzenle - metin (tek gorsel) ya da metin + kiyafet (iki gorsel)."""
    name: str
    skin: str
    prompt: str
    outfit: str = ""


class CharacterOutfitExtractRequest(BaseModel):
    """#329: baska bir gorselden kiyafet cikarma - kaynak comfy_gen isi (job_id)
    YA DA Jigsaw akisi ogesi (rating/stage/item_id)."""
    name: str
    category: str = "set"
    kind: str = "female"
    job_id: str = ""
    rating: str = ""
    stage: str = ""
    item_id: str = ""
    note: str = ""


class CharacterSkinDirsRequest(BaseModel):
    name: str
    skin: str
    dirs: list[str] = []
    n: int = 1


class CharacterPortraitRequest(BaseModel):
    name: str
    n: int = 2


class CharacterAnimsRequest(BaseModel):
    name: str
    anims: dict = {}


class CharacterMankenRequest(BaseModel):
    name: str
    clips: list[str] = []
    dirs: list[str] = []
    skin: str = ""                # #305


class CharacterAnimateRequest(BaseModel):
    name: str
    dir: str
    mode: str = "mixamo"          # mixamo | i2v
    clips: list[str] = []
    clip: str = ""                # i2v: klip adi (bos = prompt'tan turetilir)
    prompt: str = ""              # i2v: hareket metni
    engine: str = ""              # i2v: comfy_gen gorev id'si (bos = varsayilan)
    n: int = 1
    padding: float | None = None  # 0 | 0.1 | 0.2 | 0.3 (bos = character.json)
    skin: str = ""                # #305: bos = base skini


class CharacterVersionRequest(BaseModel):
    name: str = ""
    dir: str = ""
    clip: str = ""
    version: str = ""
    skin: str = ""                # #305


class CharacterSpritesRequest(BaseModel):
    name: str
    dir: str
    clips: list[str] = []
    skin: str = ""                # #305


class CharacterCardRequest(BaseModel):
    name: str
    card: str = ""
    text: str = ""                # istemciler iki adi da gonderebiliyor


class CharacterSettingsRequest(BaseModel):
    name: str
    padding: float | None = None
    sprite_canvas: int | None = None


class CharacterEnrichRequest(BaseModel):
    """#299: kart zenginlestirme - n oneri uretilir, oneriler diske yazilir."""
    name: str
    n: int = 2


class CharacterProposalRequest(BaseModel):
    name: str
    id: str


@app.get("/api/character/profiles")
def character_profiles():
    """Dropdown profilleri + sinif presetleri + kutuphane koku + 8 yon."""
    return _flow_call(_char().profiles)


@app.get("/api/character/flow/dirs_list")
def character_flow_dirs_list():
    """8 yon, sabit sira: [{id, label, azimuth}]."""
    return {"dirs": _flow_call(_char().dirs_list), "paddings": _flow_call(_char().paddings)}


@app.get("/api/character/flow/kinds")
def character_flow_kinds():
    """#314: karakter turleri - [{id,label}] (female varsayilan)."""
    return {"kinds": _flow_call(_char().kinds)}


@app.get("/api/character/flow/list")
def character_flow_list():
    """#305 satirlari; #314: her satir `kind`, `subject` ve `anim_modes` tasir."""
    return _flow_call(_char().list_characters)


@app.post("/api/character/flow/create")
def character_flow_create(body: CharacterCreateRequest):
    """#305: klasor + OTOMATIK HAT. job_id/file verilirse o gorsel dogrudan base
    olur, yoksa prompt (kimlik) ile n=1 base adayi uretilir; ardindan portre,
    hikaye ve 7 yon otomatik kabul edilerek kosar. Donen "op" Sira'da izlenir.
    #314: `kind` (female|male|animal|machine, bos = female) karaktere yazilir;
    butun istemler (base/yon/portre/hikaye/giydirme) o turden uretilir."""
    return _flow_call(_char().create, body.name, body.cls, body.job_id, body.file, body.prompt,
                      body.kind)


@app.post("/api/character/flow/stage")
def character_flow_stage(body: CharacterStageRequest):
    ids = body.job_ids or body.jobs
    if not ids:
        raise HTTPException(400, "is secilmedi")
    return _flow_call(_char().stage, body.name, ids)


@app.post("/api/character/flow/pick")
def character_flow_pick(body: CharacterPickRequest):
    """#305: kind base | portrait | dir:<yon> | skin:<slug>:<yon> ("look" -> 400).
    base secimi 2-4. adimlari yeniden kosturur; donen sozlukte "op" bulunur."""
    return _flow_call(_char().pick, body.name, body.file, body.kind)


@app.post("/api/character/flow/pipeline/rebuild")
def character_flow_pipeline_rebuild(body: CharacterPipelineRequest):
    """#305: otomatik hattin adimlarini yeniden kosar (vars. portrait+story+dirs)."""
    return {"op": _flow_call(_char().rebuild, body.name, body.steps)}


@app.post("/api/character/flow/edit")
def character_flow_edit(body: CharacterEditRequest):
    """#305: Duzenle - kabul edilmis gorseli kullanicinin cumlesiyle duzeltir
    (edit_qwen + KEEP kimlik/poz/fon kilidi), sonuc OTOMATIK kabul edilir, eski
    gorsel aday olarak saklanir. Base duzenlenince 2-4. adimlar yeniden KOSMAZ."""
    return {"op": _flow_call(_char().edit, body.name, body.target, body.prompt)}


@app.get("/api/character/flow/skins")
def character_flow_skins(name: str):
    """#305: karakterin skinleri - ilk eleman her zaman `base`.
    #314: satirlar `kind` + `anim_modes` tasir (animal/machine: yalniz i2v)."""
    return _flow_call(_char().skins, name)


@app.post("/api/character/flow/skins/create")
def character_flow_skin_create(body: CharacterSkinCreateRequest):
    """#305/#313: op kind char-skin (adim sayisi + 7): South = base; set varsa once
    o giydirilir, sonra parcalar kategori sirasiyla (top -> bottom -> socks -> shoes
    -> hat -> headgear -> accessory -> weapon) tek tek eklenir; en son 7 yon
    giydirilmis South'tan uretilir. Skin slug = skin_name > set slug'i > parcalar."""
    return _flow_call(_char().create_skin, body.name, skin_name=body.skin_name,
                      outfit=body.outfit, pieces=body.pieces)


# ------------------------------------------------- #305 kiyafet kutuphanesi
# Karakterden BAGIMSIZ: <character.root>/_outfits/<slug>.png + <slug>.json.
@app.get("/api/character/flow/outfits")
def character_flow_outfits(category: str = "", kind: str = ""):
    """#305: kutuphanedeki kiyafetler. #313: `category` bos = hepsi.
    #314: `kind` bos = hepsi; dolu ise yalniz o turun kiyafetleri."""
    return _flow_call(_char().outfits, category, kind)


@app.get("/api/character/flow/outfits/templates")
def character_flow_outfit_templates(kind: str = ""):
    """#312/#313: kategoriler + hazir sablonlar (set/top/bottom/... ) + modifier'lar.
    #314: `kind` sablonlari suzer; yanit ayrica `kinds` (tur listesi) tasir."""
    return _flow_call(_char().outfit_templates, kind)


@app.post("/api/character/flow/outfits/create")
def character_flow_outfit_create(body: CharacterOutfitCreateRequest):
    """#305: op kind char-outfit (1 is) - image_zimage, mode 'free', 832x1472.
    #313: istem kategoriye gore kurulur; sablon secildiyse kategori sablondan gelir.
    #314: istem ayrica TURE gore kurulur (male hayalet manken, animal hayvan
    mankeni, machine mankensiz ek donanim); sablon secildiyse tur de sablondan."""
    return _flow_call(_char().create_outfit, body.name, body.prompt, body.style, body.template,
                      body.category, body.kind)


@app.post("/api/character/flow/outfits/edit")
def character_flow_outfit_edit(body: CharacterOutfitEditRequest):
    """#305: kiyafeti kisa bir cumleyle duzeltir (edit_qwen, otomatik kabul)."""
    return _flow_call(_char().edit_outfit, body.slug, body.prompt)


@app.post("/api/character/flow/skins/edit")
def character_flow_skin_edit(body: CharacterSkinEditRequest):
    """#334: skin South'unu duzenle. outfit bos = edit_qwen metin duzeltmesi;
    outfit dolu = iki gorselli giydirme (South + kiyafet) + metin. Op doner."""
    return {"op": _flow_call(_char().edit_skin_south, body.name, body.skin, body.prompt, body.outfit)}


@app.post("/api/character/flow/outfits/extract")
def character_flow_outfit_extract(body: CharacterOutfitExtractRequest):
    """#329: secili gorseldeki kiyafeti gardiroba cikarir (edit_qwen, tek gorsel,
    kuyruk; op kind char-outfit). Kaynak: her kipten comfy_gen isi ya da Jigsaw
    akisi incoming/staging/pushed ogesi -> {"slug", "op", "kind", "category"}."""
    return _flow_call(_char().extract_outfit, body.name, body.category, body.kind,
                      body.job_id, body.rating, body.stage, body.item_id, body.note)


@app.delete("/api/character/flow/candidate")
async def character_flow_candidate_delete(request: Request, name: str = "", file: str = ""):
    """#310: bir base adayini (candidates/<dosya>) siler -> {"deleted": 1}."""
    b = await _json_body(request)
    return _flow_call(_char().delete_candidate, name or b.get("name", ""), file or b.get("file", ""))


@app.delete("/api/character/flow/outfit")
async def character_flow_outfit_delete(request: Request, slug: str = ""):
    b = await _json_body(request)
    return _flow_call(_char().delete_outfit, slug or b.get("slug", ""))


@app.get("/api/character/flow/outfits/thumb")
def character_flow_outfit_thumb(slug: str, size: int = 360):
    t = _flow_call(_char().outfit_thumb, slug, max(64, min(1024, size)))
    if not t:
        raise HTTPException(404, "Onizleme yok")
    return FileResponse(t, media_type="image/jpeg",
                        headers={"Cache-Control": "public, max-age=604800"})


@app.get("/api/character/flow/outfits/file")
def character_flow_outfit_file(slug: str):
    """#305: kiyafetin tam boy gorseli."""
    p = _flow_call(_char().outfit_path, slug)
    if not p or not os.path.isfile(p):
        raise HTTPException(404, "Dosya yok")
    return FileResponse(p, media_type="image/png", filename=os.path.basename(p),
                        content_disposition_type="inline")


@app.post("/api/character/flow/skins/dirs")
def character_flow_skin_dirs(body: CharacterSkinDirsRequest):
    """#305: secili yonleri yeniden giydirir (aday uretir)."""
    return {"op": _flow_call(_char().generate_skin_dirs, body.name, body.skin, body.dirs, body.n)}


@app.delete("/api/character/flow/skin")
async def character_flow_delete_skin(request: Request, name: str = "", skin: str = ""):
    """#305: skini komple siler (`base` silinemez)."""
    b = await _json_body(request)
    return _flow_call(_char().delete_skin, name or b.get("name", ""), skin or b.get("skin", ""))


@app.post("/api/character/flow/dirs")
def character_flow_dirs(body: CharacterDirsRequest):
    """op: secili yonlerin adaylarini uretir (Qwen Edit, comfy_gen kuyrugu).
    #305: skin dolu ise o skinin yonleri giydirilir (iki gorselli gorev)."""
    return {"op": _flow_call(_char().generate_dirs, body.name, body.dirs, body.n, body.skin)}


@app.delete("/api/character/flow/dir")
async def character_flow_delete_dir(request: Request, name: str = "", dir: str = "", skin: str = ""):
    b = await _json_body(request)
    return _flow_call(_char().delete_dir, name or b.get("name", ""), dir or b.get("dir", ""),
                      skin or b.get("skin", ""))


@app.post("/api/character/flow/portrait")
def character_flow_portrait(body: CharacterPortraitRequest):
    """op: base'ten KARE vesikalik portre adaylari (Qwen Edit, comfy_gen kuyrugu)."""
    return {"op": _flow_call(_char().generate_portrait, body.name, body.n)}


@app.get("/api/character/flow/anims")
def character_flow_anims(name: str):
    return _flow_call(_char().anims, name)


@app.put("/api/character/flow/anims")
def character_flow_anims_put(body: CharacterAnimsRequest):
    return _flow_call(_char().save_anims, body.name, body.anims)


@app.get("/api/character/flow/mixamo")
def character_flow_mixamo(q: str = "", limit: int = 100, offset: int = 0):
    """Mixamo arsivinde klip arar: [{name, hash, filename}], sayfali."""
    return _flow_call(_char().mixamo, q, limit, offset)


@app.post("/api/character/flow/manken")
def character_flow_manken(body: CharacterMankenRequest):
    """op: Blender manken videolari (CPU - gpu seridi ALMAZ).
    #314: animal/machine turunde 400 (manken insansi iskelet ister)."""
    return {"op": _flow_call(_char().render_manken, body.name, body.clips, body.dirs, body.skin)}


@app.post("/api/character/flow/animate")
def character_flow_animate(body: CharacterAnimateRequest):
    """op: her klip icin n YENI surum. mode=mixamo (Wan Animate 2, gpu seridi)
    ya da mode=i2v (comfy_gen video hatti).
    #314: animal/machine turunde mixamo/manken 400 doner - yalniz i2v."""
    return {"op": _flow_call(_char().animate, body.name, body.dir, body.clips, body.n,
                             body.mode, body.prompt, body.clip, body.engine, body.padding,
                             body.skin)}


@app.get("/api/character/flow/anims_of")
def character_flow_anims_of(name: str, dir: str, skin: str = ""):
    return _flow_call(_char().anims_of, name, dir, skin)


@app.post("/api/character/flow/accept")
def character_flow_accept(body: CharacterVersionRequest):
    return _flow_call(_char().accept, body.name, body.dir, body.clip, body.version, body.skin)


@app.delete("/api/character/flow/version")
async def character_flow_delete_version(request: Request, name: str = "", dir: str = "",
                                        clip: str = "", version: str = "", skin: str = ""):
    b = await _json_body(request)
    return _flow_call(_char().delete_version, name or b.get("name", ""), dir or b.get("dir", ""),
                      clip or b.get("clip", ""), version or b.get("version", ""),
                      skin or b.get("skin", ""))


@app.delete("/api/character/flow/clip")
async def character_flow_delete_clip(request: Request, name: str = "", dir: str = "", clip: str = "",
                                    skin: str = ""):
    b = await _json_body(request)
    return _flow_call(_char().delete_clip, name or b.get("name", ""), dir or b.get("dir", ""),
                      clip or b.get("clip", ""), skin or b.get("skin", ""))


@app.post("/api/character/flow/sprites")
def character_flow_sprites(body: CharacterSpritesRequest):
    """op: kabul edilen surumlerden SAM3 kare kare kesim -> anim.webp + sheet.png."""
    return {"op": _flow_call(_char().sprites, body.name, body.dir, body.clips, body.skin)}


@app.get("/api/character/flow/thumb")
def character_flow_thumb(name: str, rel: str, size: int = 360):
    t = _flow_call(_char().thumb, name, rel, max(64, min(1024, size)))
    if not t:
        raise HTTPException(404, "Onizleme yok")
    return FileResponse(t, media_type="image/jpeg",
                        headers={"Cache-Control": "public, max-age=604800"})


@app.get("/api/character/flow/file")
def character_flow_file(name: str, rel: str):
    """Karakter klasorundeki dosya - video da buradan akar (anim.webp, wan.mp4)."""
    p = _flow_call(_char().file_path, name, rel)
    if not p:
        raise HTTPException(404, "Dosya yok")
    tip = GENERATED_MEDIA_TYPES.get(os.path.splitext(p)[1].lower(), "application/octet-stream")
    if p.endswith(".json"):
        tip = "application/json"
    elif p.endswith(".md"):
        tip = "text/markdown; charset=utf-8"
    return FileResponse(p, media_type=tip, filename=os.path.basename(p),
                        content_disposition_type="inline")


@app.get("/api/character/flow/card")
def character_flow_card(name: str):
    return _flow_call(_char().card, name)


@app.put("/api/character/flow/card")
def character_flow_card_put(body: CharacterCardRequest):
    return _flow_call(_char().save_card, body.name, body.card or body.text)


@app.put("/api/character/flow/settings")
def character_flow_settings(body: CharacterSettingsRequest):
    """Karakter basina varsayilanlar: padding (0/0.1/0.2/0.3), sprite_canvas."""
    return _flow_call(_char().settings, body.name, body.padding, body.sprite_canvas)


@app.post("/api/character/flow/card/enrich")
def character_flow_card_enrich(body: CharacterEnrichRequest):
    """#297/#299: op doner ({"op": id}) - Ollama arka planda n oneri yazar.
    Oneriler ARTIK POP-UP ILE GELMIYOR: her biri card_proposals.json'a duser,
    op sonucu {"proposals": [id]}. Istemci listeden secip accept eder."""
    return {"op": _flow_call(_char().enrich_card, body.name, body.n)}


@app.get("/api/character/flow/card/proposals")
def character_flow_card_proposals(name: str):
    """#299: {"name", "proposals": [{id, created, model, card, accepted}]} -
    en yenisi basta."""
    return _flow_call(_char().card_proposals, name)


@app.post("/api/character/flow/card/proposals/accept")
def character_flow_card_proposal_accept(body: CharacterProposalRequest):
    """#299: oneriyi card.md'ye yazar -> {"name", "id", "card"}."""
    return _flow_call(_char().accept_proposal, body.name, body.id)


@app.delete("/api/character/flow/card/proposal")
async def character_flow_card_proposal_delete(request: Request, name: str = "", id: str = ""):
    """#299: oneriyi siler -> {"deleted": 0|1}."""
    b = await _json_body(request)
    return _flow_call(_char().delete_proposal, name or b.get("name", ""), id or b.get("id", ""))


class CharacterExpandRequest(BaseModel):
    name: str
    dir: str = ""
    text: str = ""
    mode: str = "i2v"             # i2v | mixamo


@app.post("/api/character/flow/prompt/expand")
def character_flow_prompt_expand(body: CharacterExpandRequest):
    """rev8: kisa istegi ("idle", "kick") yerel Ollama ile genisletir.
    #297: op doner ({"op": id}); sonuc op kaydinin "result" alanindadir -
    mode=i2v -> {prompt} (kadraj/fon sablonu KOD tarafindan eklenir),
    mode=mixamo -> {clips:[{name,hash,filename,why}]}. Ollama yoksa 503."""
    try:
        return {"op": _char().expand_prompt(body.name, body.dir, body.text, body.mode)}
    except ConnectionError as e:
        raise HTTPException(503, str(e))
    except ValueError as e:
        raise HTTPException(400, str(e))


@app.delete("/api/character/flow/character")
async def character_flow_delete_character(request: Request, name: str = ""):
    b = await _json_body(request)
    return _flow_call(_char().remove, name or b.get("name", ""))


@app.get("/api/character/flow/ops")
def character_flow_ops():
    return {"ops": _flow().ops()}


@app.get("/api/character/flow/op/{op_id}")
def character_flow_op(op_id: str):
    o = _flow().op_status(op_id)
    if not o:
        raise HTTPException(404, "islem yok")
    return o
