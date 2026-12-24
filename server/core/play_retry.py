"""What to do when the connection to Google Play breaks.

* Before a commit nothing has changed on Play: start again with a fresh client.
* A commit that got no answer may have gone through. It is never repeated
  blindly: ``commit_went_through`` reads the track first.

Always make a new client after an error. httplib2 keeps the broken socket, and
a socket that was idle for minutes (a release gate runs that long) is dead.
"""
from __future__ import annotations

import errno
import http.client
import logging
import ssl
import time
from typing import Callable, Optional

import httplib2
from google.auth.exceptions import TransportError

logger = logging.getLogger(__name__)

# Two more tries after a broken connection, after these pauses (seconds).
RETRY_WAITS = (5, 15)

_CONNECTION_ERRNOS = frozenset({
    errno.ETIMEDOUT, errno.ECONNRESET, errno.EPIPE, errno.ECONNABORTED, errno.ECONNREFUSED,
    errno.ENETDOWN, errno.ENETUNREACH, errno.ENETRESET, errno.EHOSTDOWN, errno.EHOSTUNREACH,
    errno.ENOTCONN, errno.EADDRNOTAVAIL,
})
_BUSY_STATUSES = frozenset({408, 429, 500, 502, 503, 504})


class CommitUnclear(RuntimeError):
    """The commit got no answer and Play could not be read afterwards."""


def is_connection_error(error: BaseException) -> bool:
    if isinstance(error, ssl.SSLCertVerificationError):
        return False
    if isinstance(error, (TimeoutError, ConnectionError, ssl.SSLError, httplib2.ServerNotFoundError,
                          http.client.HTTPException, TransportError)):
        return True
    return isinstance(error, OSError) and error.errno in _CONNECTION_ERRNOS


def is_transient(error: BaseException) -> bool:
    """A broken connection or a Play outage: says nothing about the release."""
    status = getattr(getattr(error, "resp", None), "status", None)
    if status is not None:
        try:
            return int(status) in _BUSY_STATUSES
        except (TypeError, ValueError):
            return False
    return is_connection_error(error)


def with_fresh_client(client: Callable, step: Callable, what: str):
    """``step(client())``, tried again with a new client after a transient
    error. Only for steps that change nothing on Play."""
    for wait in (*RETRY_WAITS, None):
        try:
            return step(client())
        except Exception as e:
            if wait is None or not is_transient(e):
                raise
            logger.warning("Play: %s failed, trying again in %ss: %s", what, wait, e)
            time.sleep(wait)


def _track_has(service, package: str, track: str, codes: set[int], status: Optional[str],
               fraction: Optional[float]) -> bool:
    edits = service.edits()
    edit_id = edits.insert(packageName=package, body={}).execute()["id"]
    try:
        resp = edits.tracks().get(packageName=package, editId=edit_id, track=track).execute()
    finally:
        try:
            edits.delete(packageName=package, editId=edit_id).execute()
        except Exception as e:  # an unused edit expires by itself
            logger.debug("Play: could not discard the checking edit of %s: %s", package, e)
    for rel in resp.get("releases") or []:
        held = {int(c) for c in rel.get("versionCodes") or []}
        if (codes <= held and (status is None or rel.get("status") == status)
                and (fraction is None or abs(float(rel.get("userFraction") or 0) - fraction) < 1e-6)):
            return True
    return False


def commit_went_through(client: Callable, package: str, track: str, codes,
                        status: Optional[str] = None, fraction: Optional[float] = None) -> bool:
    """Read the published track: is the release of an unanswered commit there?"""
    try:
        found = with_fresh_client(
            client, lambda s: _track_has(s, package, track, {int(c) for c in codes}, status, fraction),
            f"reading the {track} track of {package}")
    except Exception as e:
        raise CommitUnclear(
            f"The connection broke while Play was publishing to {track}, and the track could not be "
            f"read afterwards ({e}). It may be out: check the track before you try again.") from e
    logger.warning("Play: unanswered commit of %s to %s %s", package, track,
                   "went through" if found else "did not go through")
    return found
