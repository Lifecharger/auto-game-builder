"""platforms.{android,apple} (owner 2026-12-08: "disable android or apple. And disable apple. The build pipelines
should check for this setting; if it is disabled it shouldn't work even if the build API proceeds").
Loads only the functions under test against a temporary settings.json, not the live server."""
from __future__ import annotations

import ast
import json
import os
from pathlib import Path
import sys
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))

from config import settings_loader  # noqa: E402


def extract(path, names, env):
    body = ast.parse(path.read_text(encoding="utf-8-sig")).body
    selected = [n for n in body if isinstance(n, ast.FunctionDef) and n.name in names]
    assert len(selected) == len(names), names
    exec(compile(ast.fix_missing_locations(ast.Module(body=selected, type_ignores=[])), str(path), "exec"), env)
    return env


class PlatformSwitchTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.path = os.path.join(self.dir.name, "settings.json")
        with open(self.path, "w", encoding="utf-8") as f:
            json.dump({"deploy": {"sync_both_stores": False}, "security": {"api_key": "k"}}, f)
        self._old = settings_loader._SETTINGS_PATH
        settings_loader._SETTINGS_PATH = self.path
        env = {"platform_enabled": settings_loader.platform_enabled, "platform_block": settings_loader.platform_block}
        self.target = extract(ROOT / "core/deploy_engine.py", {"platform_target"}, env)["platform_target"]

    def tearDown(self):
        settings_loader._SETTINGS_PATH = self._old
        self.dir.cleanup()

    def test_missing_section_means_both_on(self):
        self.assertEqual(settings_loader.platforms(), {"android": True, "apple": True})
        self.assertEqual(self.target("dual"), ("dual", ""))
        self.assertEqual(self.target("ios"), ("ios", ""))

    def test_apple_off_refuses_ios_and_makes_dual_android_only(self):
        settings_loader.set_platforms(apple=False)
        self.assertEqual(self.target("dual"), ("aab", ""))
        t, why = self.target("ios")
        self.assertIn("Apple", why)
        self.assertEqual(self.target("aab"), ("aab", ""))
        with self.assertRaises(settings_loader.PlatformDisabled):
            settings_loader.require_platform("apple")
        settings_loader.require_platform("android")

    def test_android_off_refuses_play_builds(self):
        settings_loader.set_platforms(android=False)
        self.assertIn("Android", self.target("aab")[1])
        self.assertIn("Android", self.target("apk")[1])
        self.assertEqual(self.target("dual"), ("ios", ""))
        self.assertEqual(self.target("web"), ("web", ""), "non-store targets are not switched")

    def test_both_off_refuses_dual(self):
        settings_loader.set_platforms(android=False, apple=False)
        self.assertTrue(self.target("dual")[1])

    def test_writing_keeps_every_other_key_and_is_read_live(self):
        settings_loader.set_platforms(apple=False)
        with open(self.path, encoding="utf-8") as f:
            raw = json.load(f)
        self.assertEqual(raw["deploy"], {"sync_both_stores": False})
        self.assertEqual(raw["security"], {"api_key": "k"})
        self.assertEqual(raw["platforms"], {"apple": False})
        raw["platforms"]["apple"] = True
        with open(self.path, "w", encoding="utf-8") as f:
            json.dump(raw, f)
        self.assertTrue(settings_loader.platform_enabled("apple"), "no restart needed")


if __name__ == "__main__":
    unittest.main()
