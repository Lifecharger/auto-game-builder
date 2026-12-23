"""Server log output: time stamps, no personal data in addresses, and a size limit.

`install()` runs inside the API server and formats what uvicorn and our own
loggers print. `rotate()` runs in main.py, which owns the log file.
"""

from __future__ import annotations

import logging
import os
import re
import shutil

LOG_MAX_BYTES = 10 * 1024 * 1024
LOG_KEEP = 5

_FORMAT = "%(asctime)s %(levelname)s %(name)s: %(message)s"
_PRIVATE_QUERY = re.compile(r"([?&](?:email|code|api_key|key|token)=)[^&\s\"]+", re.IGNORECASE)
# Chatty libraries: only their problems are worth a line.
_QUIET = ("googleapiclient", "google", "urllib3", "asyncio", "PIL")


def redact(text: str) -> str:
    """Hide the values of private query parameters (e-mail, codes, keys)."""
    return _PRIVATE_QUERY.sub(r"\1***", text)


class RedactFilter(logging.Filter):
    """uvicorn's access record carries the address with its query as an argument."""

    def filter(self, record: logging.LogRecord) -> bool:
        if isinstance(record.args, tuple):
            record.args = tuple(redact(a) if isinstance(a, str) else a for a in record.args)
        return True


def install() -> None:
    """Give every log line a time and our own loggers an output."""
    formatter = logging.Formatter(_FORMAT)
    root = logging.getLogger()
    if not root.handlers:
        handler = logging.StreamHandler()
        handler.setFormatter(formatter)
        root.addHandler(handler)
        root.setLevel(logging.INFO)
    for name in _QUIET:
        logging.getLogger(name).setLevel(logging.WARNING)
    for name in ("uvicorn", "uvicorn.access"):
        if logging.getLogger(name).handlers:
            logging.getLogger(name).propagate = False  # or the root prints it again
        for handler in logging.getLogger(name).handlers:
            handler.setFormatter(formatter)
            if not any(isinstance(f, RedactFilter) for f in handler.filters):
                handler.addFilter(RedactFilter())


def rotate(path: str, max_bytes: int = LOG_MAX_BYTES, keep: int = LOG_KEEP) -> bool:
    """Move the content of a log that grew past `max_bytes` to `path`.1 (.2, ...).

    The server keeps the file open in append mode, so the content is copied and
    the file emptied in place; the next line then lands at its new start.
    """
    try:
        if os.path.getsize(path) < max_bytes:
            return False
    except FileNotFoundError:
        return False
    for i in range(keep - 1, 0, -1):
        if os.path.isfile(f"{path}.{i}"):
            os.replace(f"{path}.{i}", f"{path}.{i + 1}")
    shutil.copyfile(path, f"{path}.1")
    os.truncate(path, 0)
    return True
