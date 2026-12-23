"""Run a long command that can't hang the caller.

``subprocess.run(capture_output=True, timeout=...)`` has a trap: on a timeout it
kills only the command itself and then reads its pipes to the end. A grandchild
that lives on (a Godot editor, a Gradle or Xcode daemon) keeps those pipes open,
so the call never returns, and with it the whole build queue stands still.

Here the output goes to files and the command gets its own process group, which
is stopped as a whole on a timeout and once the command is done.
"""
from __future__ import annotations

import logging
import os
import signal
import subprocess
import tempfile

logger = logging.getLogger(__name__)


def run_tree(cmd: list, *, timeout: float, cwd: str | None = None) -> subprocess.CompletedProcess:
    """Like ``subprocess.run(cmd, capture_output=True, text=True, timeout=...)``.
    Raises ``subprocess.TimeoutExpired`` with the output so far."""
    with tempfile.TemporaryFile() as out, tempfile.TemporaryFile() as err:
        p = subprocess.Popen(cmd, cwd=cwd, stdin=subprocess.DEVNULL, stdout=out, stderr=err,
                             start_new_session=os.name != "nt")
        try:
            p.wait(timeout=timeout)
            timed_out = False
        except subprocess.TimeoutExpired:
            timed_out = True
        finally:
            _stop_group(p)
        stdout, stderr = _read(out), _read(err)
    if timed_out:
        raise subprocess.TimeoutExpired(cmd, timeout, output=stdout, stderr=stderr)
    return subprocess.CompletedProcess(cmd, p.returncode, stdout, stderr)


def _read(f) -> str:
    f.seek(0)
    return f.read().decode("utf-8", errors="replace")


def _stop_group(p: subprocess.Popen) -> None:
    """Stop the command and whatever it left running (its own group only)."""
    try:
        if os.name == "nt":
            p.kill()
        else:
            os.killpg(p.pid, signal.SIGKILL)
    except (ProcessLookupError, PermissionError) as e:
        logger.debug("proc_run: nothing left to stop (%s)", e)
    try:
        p.wait(timeout=10)
    except subprocess.TimeoutExpired:
        logger.warning("proc_run: pid %s could not be stopped", p.pid)
