"""Tells an unattended agent run which project documents to read first.

An auto run starts with no memory and no chat: the project's own documents are
all it knows. Every prompt built by AGB therefore opens with the same order to
read them in full. Only the file names go into the prompt, never the content,
so a long design document costs nothing until the agent opens it.
"""
from __future__ import annotations

import os

GDD = "gdd.md"
ART_BIBLE = "design/art-bible.md"
CLAUDE_MD = "CLAUDE.md"
AGENTS_MD = "AGENTS.md"

_PURPOSE = {
    CLAUDE_MD: "how to work in this project: rules, commands, traps",
    AGENTS_MD: "how to work in this project: rules, commands, traps",
    GDD: "the design document: what the product is today",
    ART_BIBLE: "the visual style every screen and asset must follow",
}


def documents(project_path: str, agent: str = "claude") -> list[str]:
    """The documents this project has, in reading order, as relative paths.

    Claude reads CLAUDE.md, every other agent AGENTS.md; when a project has
    only one of the two, that one is used."""
    def exists(name: str) -> bool:
        return bool(project_path) and os.path.isfile(os.path.join(project_path, *name.split("/")))

    own, other = (CLAUDE_MD, AGENTS_MD) if agent == "claude" else (AGENTS_MD, CLAUDE_MD)
    rules = own if exists(own) else other
    return [name for name in (rules, GDD, ART_BIBLE) if exists(name)]


def read_first(project_path: str, agent: str = "claude") -> str:
    """The opening block of a prompt; empty when the project has no documents."""
    names = documents(project_path, agent)
    if not names:
        return ""
    lines = "\n".join(f"{i}. {name} - {_PURPOSE[name]}" for i, name in enumerate(names, 1))
    return f"""BEFORE YOU START - READ THE PROJECT DOCUMENTS IN FULL:
{lines}
Paths are relative to the project folder. Read each file from the first line to the last before you change any other file; if a file is long, read it in parts until the end. You have no memory of earlier sessions: these files are all you know about the project. Follow them. If one contradicts the code, trust the code and say so in your report.

"""


def with_documents(prompt: str, project_path: str, agent: str = "claude") -> str:
    """The prompt with the order to read the documents in front of it."""
    return read_first(project_path, agent) + prompt


def aider_read_arguments(project_path: str) -> list[str]:
    """Aider cannot open a file because a prompt names it, so it gets them as
    read-only files on its command line."""
    return [part for name in documents(project_path, "local") for part in ("--read", name)]
