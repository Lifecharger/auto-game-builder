"""Every unattended run is told to read the project documents in full.

Covers each agent and each kind of run: automation loop, one-shot, single task,
issue fix, failed-build fix and hung-build fix. The documents are named, never
pasted, and a prompt the user wrote does not switch the order off.
"""
from __future__ import annotations

import subprocess
import sys
import tempfile
import types
import unittest
from pathlib import Path
from unittest.mock import MagicMock, patch

SERVER = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(SERVER))
sys.path.insert(0, str(SERVER / "tests"))

from core import agent_docs, deploy_engine, local_agent  # noqa: E402
from core.autofix_engine import AutoFixEngine  # noqa: E402
from test_multi_user import _import_server  # noqa: E402

SECRET_LINE = "last line of a very long document"
AGENTS = ("claude", "gemini", "codex", "local")


class AgentDocsTest(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        (self.root / "design").mkdir()
        for name in ("CLAUDE.md", "AGENTS.md", "gdd.md", "design/art-bible.md"):
            (self.root / name).write_text("text\n" * 5000 + SECRET_LINE, encoding="utf-8")
        self.app = types.SimpleNamespace(
            id=1, name="Fixture", slug="fixture", app_type="flutter", project_path=str(self.root),
            mcp_config_path="", claude_md_path="", fix_strategy="claude")

    def check(self, prompt: str, agent: str):
        rules, other = ("CLAUDE.md", "AGENTS.md") if agent == "claude" else ("AGENTS.md", "CLAUDE.md")
        order = [prompt.index(f"{i}. {name}") for i, name in
                 enumerate((rules, "gdd.md", "design/art-bible.md"), 1)]
        self.assertEqual(order, sorted(order))
        self.assertIn("IN FULL", prompt)
        self.assertNotIn(f"1. {other}", prompt)
        self.assertNotIn(SECRET_LINE, prompt)
        self.assertNotIn("text\ntext\n", prompt)

    # -- the list itself

    def test_only_documents_that_exist_are_named(self):
        (self.root / "AGENTS.md").unlink()
        (self.root / "design/art-bible.md").unlink()
        self.assertEqual(agent_docs.documents(str(self.root), "codex"), ["CLAUDE.md", "gdd.md"])
        with tempfile.TemporaryDirectory() as empty:
            self.assertEqual(agent_docs.with_documents("Do it.", empty), "Do it.")

    # -- scripts written by the server

    def scripts(self, config: dict, agent: str):
        server = _import_server()
        paths = {k: k for k in ("claude_bin", "gemini_bin", "codex_bin", "aider_bin", "bash_exe")}
        automations = self.root / "automations"
        with patch.object(server, "_get_tool_paths", return_value=paths), \
                patch.object(server, "_resolve_mcp_config", return_value=""), \
                patch.object(server, "AUTOMATIONS_DIR", str(automations)):
            config = {"ai_agent": agent, **config}
            loop = server._generate_auto_build_script(self.app, config)
            once = server._generate_one_shot_script(self.app, config)
            task = server._generate_task_script(self.app, config, {"id": 7, "title": "Add a door"})
        prompt = (automations / "fixture_task_7.prompt.txt").read_text(encoding="utf-8")
        return loop, once, task, prompt

    def test_every_script_for_every_agent(self):
        for agent in AGENTS:
            for config in ({}, {"prompt": "My own instructions."}):
                with self.subTest(agent=agent, config=config):
                    loop, once, task, prompt = self.scripts(config, agent)
                    for text in (loop, once, prompt):
                        self.check(text, agent)
                    for script in (loop, once, task):
                        done = subprocess.run(["bash", "-n"], input=script, text=True,
                                              capture_output=True, encoding="utf-8")
                        self.assertEqual(done.returncode, 0, done.stderr)
                    has_files = '"--read" "gdd.md"' in task
                    self.assertEqual(has_files, agent == "local")

    # -- issue fixes

    def test_issue_fix_with_and_without_a_custom_prompt(self):
        engine = AutoFixEngine.__new__(AutoFixEngine)
        for agent in AGENTS:
            for custom in ("", "Only touch the menu."):
                with self.subTest(agent=agent, custom=custom):
                    issue = types.SimpleNamespace(
                        fix_prompt=custom, raw_data="", title="Crash", category="bug",
                        priority=1, description="It crashes")
                    prompt = engine._build_prompt(issue, self.app, agent)
                    self.check(prompt, agent)
                    self.assertIn(custom or "It crashes", prompt)

    def test_local_agent_gets_the_files_themselves(self):
        process = MagicMock(returncode=0)
        process.communicate.return_value = ("ok", None)
        with patch.object(local_agent.subprocess, "Popen", return_value=process) as popen:
            local_agent.run_local_task("Fix the menu", str(self.root))
        command = popen.call_args.args[0]
        for name in ("AGENTS.md", "gdd.md", "design/art-bible.md"):
            self.assertEqual(command[command.index(name) - 1], "--read")

    # -- build fixes

    def test_failed_and_hung_build_fixes(self):
        engine = deploy_engine.DeployEngine.__new__(deploy_engine.DeployEngine)
        engine.settings = {}
        engine._cancelled = set()
        engine._active_deploys = {}
        engine._update_status = MagicMock()
        process = MagicMock(returncode=1)
        process.communicate.return_value = ("", None)
        with patch.object(deploy_engine.subprocess, "Popen", return_value=process):
            engine._auto_fix_hung_build(self.app)
            self.check(process.communicate.call_args.kwargs["input"], "claude")
            process.communicate.reset_mock()
            engine._auto_fix_build(self.app, types.SimpleNamespace(log_output="error: x"))
            self.check(process.communicate.call_args.kwargs["input"], "claude")


if __name__ == "__main__":
    unittest.main()
