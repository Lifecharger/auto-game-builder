"""One view of the queue: builds, Unity reviews and picture tagging.

Everything that needs the machine for itself takes a ticket in `gpu_lane`. This
adds the progress of the operation behind a ticket (`background_ops`) and
returns one body for GET /api/queue. It reads memory only, never the disk.
"""
from __future__ import annotations

from . import background_ops, gpu_lane

_OP_FIELDS = ("id", "kind", "status", "done", "total", "ok", "failed", "message")


def _ticket(ticket: dict) -> dict:
    view = {k: v for k, v in ticket.items() if k not in ("t0", "t1")}
    op = background_ops.op_status(view.get("op_id") or "")
    view["op"] = {k: op.get(k) for k in _OP_FIELDS} if op else None
    view["job"] = None          # older clients read this key
    if op:
        # Clients read done / total / message on the ticket itself.
        for k in ("done", "total", "message"):
            if op.get(k) not in (None, ""):
                view[k] = op[k]
    return view


def snapshot() -> dict:
    """Body of GET /api/queue."""
    lane = gpu_lane.status()
    running = _ticket(lane["running"]) if lane["running"] else None
    waiting = [_ticket(w) for w in lane["waiting"]]
    for w in waiting:
        w["can_move_up"] = w["can_move_down"] = False
    return {
        "running": running,
        "waiting": waiting,
        "comfy_pending": [],    # older clients read this key
        "depth": len(waiting) + (1 if running else 0),
        "recent": lane["recent"],
    }
