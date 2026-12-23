"""Cross-platform path utilities."""

import platform
import re


def to_unix_path(path: str) -> str:
    """Convert a path to Git-Bash-compatible POSIX format.

    On Windows: C:\\Work\\foo -> /c/Work/foo
    On Linux/macOS: returns path unchanged.
    """
    if not path:
        return path
    if platform.system() != "Windows":
        return path
    path = path.replace("\\", "/")
    # Handle any drive letter (C:, D:, etc.)
    path = re.sub(r"^([A-Za-z]):", lambda m: "/" + m.group(1).lower(), path)
    return path
