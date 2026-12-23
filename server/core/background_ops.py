"""Background operations and the local tagging model, shared by several features.

* A small in-memory ledger: a long job gets an id, reports progress into it, and
  can be cancelled. The queue screen and the picture tagger read it.
* Access to a local Ollama model (settings.json -> `ollama`), used to tag
  pictures. The model runs in the same single lane as builds (`gpu_lane`), so
  the two never compete for the machine.
"""
from __future__ import annotations

import json
import logging
import os
import threading
import urllib.request
import uuid
from datetime import datetime

from . import gpu_lane

logger = logging.getLogger(__name__)

_SETTINGS = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))),
                         "config", "settings.json")
_KEEP = 200                     # finished operations remembered
_ops: dict[str, dict] = {}
_ops_lock = threading.Lock()


class OpCancelled(RuntimeError):
    """The user cancelled the operation; raised by the next progress report."""


def start_op(kind: str, total: int) -> str:
    op_id = uuid.uuid4().hex[:12]
    with _ops_lock:
        finished = [k for k, o in _ops.items() if o["status"] != "running"]
        for k in finished[:max(0, len(finished) - _KEEP)]:
            del _ops[k]
        _ops[op_id] = {"id": op_id, "kind": kind, "status": "running",
                       "done": 0, "total": total, "ok": 0, "failed": 0,
                       "message": "", "log": [], "cancel": False,
                       "started_at": datetime.now().isoformat(timespec="seconds")}
    return op_id


def update_op(op_id: str, **fields) -> None:
    """Report progress. Raises OpCancelled when the user asked to stop."""
    with _ops_lock:
        op = _ops.get(op_id)
        if not op:
            return
        line = fields.pop("log", None)
        if line:
            op["log"] = (op["log"] + [line])[-200:]
        op.update(fields)
        cancelled = op["cancel"] and op["status"] == "running"
    if cancelled:
        raise OpCancelled("iptal edildi")


def cancel_op(op_id: str) -> dict:
    """Ask a running operation to stop; a waiting one also leaves the lane."""
    with _ops_lock:
        op = _ops.get(op_id)
        if not op:
            return {"ok": False, "detail": "islem yok"}
        if op["status"] != "running":
            return {"ok": False, "detail": "islem zaten bitmis (%s)" % op["status"]}
        op["cancel"] = True
        op["message"] = "iptal ediliyor..."
    gpu_lane.cancel_ticket(op_id=op_id)
    return {"ok": True, "op": op_id}


def op_status(op_id: str) -> dict | None:
    with _ops_lock:
        op = _ops.get(op_id)
        return dict(op) if op else None


def _finish(op_id: str, status: str, message: str) -> None:
    with _ops_lock:
        op = _ops.get(op_id)
        if not op:
            return
        op["status"] = status
        if message:
            op["message"] = message
        op["finished_at"] = datetime.now().isoformat(timespec="seconds")


def run_op(op_id: str, fn) -> None:
    """Run fn in a thread and record how it ended."""
    def body():
        try:
            fn()
            _finish(op_id, "done", "")
        except (OpCancelled, gpu_lane.LaneCancelled):
            _finish(op_id, "cancelled", "iptal edildi")
        except Exception as e:
            logger.exception("background operation %s failed", op_id)
            _finish(op_id, "error", str(e)[:400])
    threading.Thread(target=body, daemon=True).start()


def ollama_config() -> tuple[str, str]:
    """(url, model) from the environment or settings.json `ollama`."""
    url = os.environ.get("OLLAMA_URL", "").strip()
    model = os.environ.get("OLLAMA_MODEL", "").strip()
    try:
        with open(_SETTINGS, encoding="utf-8") as fh:
            saved = (json.load(fh) or {}).get("ollama") or {}
    except FileNotFoundError:
        saved = {}
    url = url or saved.get("url") or "http://127.0.0.1:11434"
    return url.rstrip("/"), model or saved.get("model") or "gemma3:12b"


def ollama_ready(timeout: float = 2.0) -> bool:
    try:
        urllib.request.urlopen(ollama_config()[0] + "/api/tags", timeout=timeout).read()
        return True
    except OSError:
        return False


def _ollama_unload() -> None:
    """Free the model's memory for the next job in the lane."""
    url, model = ollama_config()
    try:
        req = urllib.request.Request(url + "/api/generate",
                                     data=json.dumps({"model": model, "keep_alive": 0}).encode(),
                                     headers={"Content-Type": "application/json"})
        urllib.request.urlopen(req, timeout=30).read()
    except OSError as e:
        logger.warning("could not unload the tagging model: %s", e)


class tagging_lane:
    """Hold the shared lane while the local model tags `count` pictures."""

    def __init__(self, count: int, op_id: str = ""):
        self._lane = gpu_lane.hold("etiketleme (%d)" % count, kind="tag",
                                   op_id=op_id, total=count)

    def __enter__(self):
        self._lane.__enter__()
        return self

    def __exit__(self, *exc):
        try:
            _ollama_unload()
        finally:
            self._lane.__exit__(*exc)
        return False
