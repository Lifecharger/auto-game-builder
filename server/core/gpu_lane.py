"""Tek serit: makineyi tek basina isteyen isler sirayla calisir.

Derlemeler, Unity editor incelemesi ve yerel Ollama etiketlemesi ayni anda
calisirsa makine tasar ya da kilitlenir. Bu modul hepsini tek bir FIFO
seridinden gecirir: kim once geldiyse o calisir, sonraki bekler.

    with gpu_lane.hold("etiketleme (8)", kind="tag"):
        ...   # serit senin

`status()` calisan isi ve bekleyenleri verir (/api/gpu/queue, /api/queue).
"""
from __future__ import annotations

import threading
import time
import uuid
from contextlib import contextmanager
from datetime import datetime

_cv = threading.Condition()
_waiting: list[dict] = []          # FIFO biletler
_current: dict | None = None
_history: list[dict] = []          # son 30 tamamlanan


class LaneCancelled(RuntimeError):
    """#352: bilet daha serit alinmadan kullanici tarafindan dusuruldu."""


def cancel_ticket(ticket_id: str = "", op_id: str = "", job_id: str = "") -> dict:
    """#352: BEKLEYEN bir bileti dusurur (bilet id'si, op id'si ya da is id'si ile).

    Calisan bilet buradan kesilmez - onun isi (derleme ya da op govdesi)
    kendi kanalindan iptal edilir: deploy_engine.cancel / background_ops.cancel_op.
    Bekleyen bileti tutan is parcacigi hold() icinde uyanir ve LaneCancelled
    ile cikar; serit hic alinmaz.
    """
    with _cv:
        hedef = [w for w in _waiting
                 if (ticket_id and w["id"] == ticket_id)
                 or (op_id and w.get("op_id") == op_id)
                 or (job_id and w.get("job_id") == job_id)]
        for w in hedef:
            w["cancelled"] = True
        _cv.notify_all()
        return {"cancelled": len(hedef), "ids": [w["id"] for w in hedef]}


def _ticket(label: str, kind: str, op_id: str = "", job_id: str = "", total: int = 0) -> dict:
    # #299: bilet artik hangi op/isten geldigini tasir - Sira ekrani ilerlemeyi
    # (done/total/message) op defterinden bu alanla buluyor.
    return {"id": uuid.uuid4().hex[:8], "label": label, "kind": kind,
            "op_id": op_id or "", "job_id": job_id or "", "total": int(total or 0),
            "queued_at": datetime.now().isoformat(timespec="seconds"), "t0": time.time()}


def reserve(label: str, kind: str = "gpu", *, op_id: str = "", job_id: str = "", total: int = 0) -> dict:
    """#356: siraya SIMDI gir, seridi SONRA al.

    Is kuyruga girdigi anda bilet ayirtir; serit gercek gelis sirasini uygular.
    Ayrilan bilet `hold_reserved(t)` ile kullanilir.
    """
    t = _ticket(label, kind, op_id, job_id, total)
    with _cv:
        _waiting.append(t)
        _cv.notify_all()
    return t


@contextmanager
def hold_reserved(t: dict):
    """#356: `reserve()` ile alinmis bileti FIFO sirasi gelince kullan; blok
    bitince birak. Bilet dusurulmus ya da iptal edilmisse LaneCancelled."""
    global _current
    with _cv:
        while True:
            if t not in _waiting:
                raise LaneCancelled("bilet siradan dusurulmus: %s" % t.get("label"))
            if t.get("cancelled"):
                # #352: kullanici Sira ekranindan bekleyen bileti dusurdu -
                # serit hic alinmaz, is govdesi hic baslamaz.
                _waiting.remove(t)
                _cv.notify_all()
                raise LaneCancelled("sirada iptal edildi: %s" % t.get("label"))
            if _current is None and _waiting[0] is t:
                break
            _cv.wait()
        _waiting.remove(t)
        t["started_at"] = datetime.now().isoformat(timespec="seconds")
        t["t1"] = time.time()
        _current = t
    try:
        yield t
    finally:
        with _cv:
            t["finished_at"] = datetime.now().isoformat(timespec="seconds")
            t["seconds"] = round(time.time() - t["t1"], 1)
            _history.append(t)
            del _history[:-30]
            _current = None
            _cv.notify_all()


@contextmanager
def hold(label: str, kind: str = "gpu", *, op_id: str = "", job_id: str = "", total: int = 0):
    """Seridi FIFO sirayla al; blok bitince birak.

    #299: op_id / job_id / total istege baglidir (eski cagiranlar degismedi).
    #356: reserve + hold_reserved kisayolu.
    """
    t = reserve(label, kind, op_id=op_id, job_id=job_id, total=total)
    with hold_reserved(t) as tt:
        yield tt


def status() -> dict:
    with _cv:
        cur = dict(_current) if _current else None
        if cur:
            cur["running_seconds"] = round(time.time() - cur["t1"], 1)
        return {"running": cur,
                "waiting": [{k: v for k, v in w.items() if k != "t0"} | {"waited_seconds": round(time.time() - w["t0"], 1)}
                            for w in _waiting],
                "recent": [{k: v for k, v in h.items() if k not in ("t0", "t1")} for h in reversed(_history)]}
