"""deploy.sync_both_stores: whether an AAB/iOS upload of an app on both stores
becomes a Dual build (owner 2026-12-05: Android only while the Apple appeal is open).
Loads only the functions under test, not the live server."""
from __future__ import annotations

import ast
import json
import os
from pathlib import Path
import sys
import tempfile
import types
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from config import settings_loader  # noqa: E402


def extract(path, names, env):
    body = ast.parse(path.read_text(encoding="utf-8-sig")).body
    selected = [n for n in body if isinstance(n, ast.FunctionDef) and n.name in names]
    assert len(selected) == len(names), names
    module = ast.Module(body=selected, type_ignores=[])
    exec(compile(ast.fix_missing_locations(module), str(path), "exec"), env)
    return env


class BothStoresSwitchTest(unittest.TestCase):
    def setUp(self):
        self.sync = True
        engine = types.SimpleNamespace(get_targets=lambda app_type: {"aab": {}, "ios": {}, "dual": {}})
        env = {
            "get_live_setting": lambda section, key, default=None: self.sync
            if (section, key) == ("deploy", "sync_both_stores") else default,
            "deploy_engine": lambda: engine,
        }
        self.fn = extract(ROOT / "api/server.py", {"_both_stores_target"}, env)["_both_stores_target"]
        self.both = types.SimpleNamespace(apple_app_id="123", package_name="com.x.y", app_type="flutter")
        self.play_only = types.SimpleNamespace(apple_app_id="", package_name="com.x.y", app_type="flutter")

    def test_sync_on_turns_aab_into_dual(self):
        self.assertEqual(self.fn(self.both, "aab", True, False), "dual")

    def test_sync_off_keeps_android_only(self):
        self.sync = False
        self.assertEqual(self.fn(self.both, "aab", True, False), "aab")
        self.assertEqual(self.fn(self.both, "ios", True, False), "ios")

    def test_single_store_and_play_only_apps_untouched(self):
        self.assertEqual(self.fn(self.both, "aab", True, True), "aab")
        self.assertEqual(self.fn(self.play_only, "aab", True, False), "aab")
        self.assertEqual(self.fn(self.both, "aab", False, False), "aab")


class LiveSettingTest(unittest.TestCase):
    def test_reads_the_file_on_every_call(self):
        with tempfile.TemporaryDirectory() as d:
            p = os.path.join(d, "settings.json")
            old = settings_loader._SETTINGS_PATH
            settings_loader._SETTINGS_PATH = p
            try:
                with open(p, "w", encoding="utf-8") as f:
                    json.dump({"deploy": {"sync_both_stores": False}}, f)
                self.assertIs(settings_loader.get_live_setting("deploy", "sync_both_stores", True), False)
                with open(p, "w", encoding="utf-8") as f:
                    json.dump({"deploy": {"sync_both_stores": True}}, f)
                self.assertIs(settings_loader.get_live_setting("deploy", "sync_both_stores", False), True)
                with open(p, "w", encoding="utf-8") as f:
                    json.dump({}, f)
                self.assertEqual(settings_loader.get_live_setting("deploy", "sync_both_stores", "dflt"), "dflt")
            finally:
                settings_loader._SETTINGS_PATH = old


if __name__ == "__main__":
    unittest.main()
