"""Release gate (core/release_gate.py): production never gets a build with test ads,
a failing app release script, or a promoted version AGB cannot inspect.

Run: .venv/bin/python -m unittest server/tests/test_release_gate.py (from the AGB root)."""
from __future__ import annotations

import os
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path
from types import SimpleNamespace
from unittest import mock

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from core import release_gate as rg  # noqa: E402

PUB = "ca-app-pub-4005933384609035"
TEST_APP = "ca-app-pub-3940256099942544~3347511713"
TEST_UNIT = "ca-app-pub-3940256099942544/1033173712"
REAL_UNIT = PUB + "/1234567890"


def settings(**kw):
    g = {"enabled": True, "admob_publisher": PUB, "require_project_gate": False}
    g.update(kw)
    return {"release_gate": g}


class ReleaseGateTest(unittest.TestCase):
    def setUp(self):
        self._tmp = tempfile.TemporaryDirectory()
        self.tmp = Path(self._tmp.name)

    def tearDown(self):
        self._tmp.cleanup()

    def aab(self, manifest_id=None, units=(), name="app.aab"):
        path = self.tmp / name
        with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
            man = b"\x0a\x08manifest" + (manifest_id.encode() if manifest_id else b"")
            z.writestr("base/manifest/AndroidManifest.xml", man)
            z.writestr("base/lib/arm64-v8a/libapp.so", b"\x00".join(u.encode() for u in units) or b"\x00")
            z.writestr("base/dex/classes.dex", b"dex")
        return str(path)

    def app(self, script=None, app_id=7):
        proj = self.tmp / "proj"
        proj.mkdir(exist_ok=True)
        gate = proj / "release_gate.sh"
        if script is None:
            if gate.exists():
                gate.unlink()
        else:
            gate.write_text(script)
        return SimpleNamespace(id=app_id, name="Game", project_path=str(proj))

    def test_real_ads_and_passing_script_pass(self):
        r = rg.check(self.app("exit 0\n"), self.aab(units=[REAL_UNIT]), settings())
        self.assertTrue(r.ok, r.blocking)
        self.assertIn("release_gate.sh", r.checked)

    def test_test_app_id_in_manifest_blocks(self):
        r = rg.check(self.app("exit 0\n"), self.aab(manifest_id=TEST_APP, units=[REAL_UNIT]), settings())
        self.assertFalse(r.ok)
        self.assertTrue(any("TEST id" in b for b in r.blocking))

    def test_only_test_units_block(self):
        r = rg.check(self.app("exit 0\n"), self.aab(units=[TEST_UNIT, TEST_UNIT]), settings())
        self.assertFalse(r.ok)
        self.assertTrue(any("only Google TEST ad units" in b for b in r.blocking))

    def test_test_next_to_real_units_warns_only(self):
        r = rg.check(self.app("exit 0\n"), self.aab(units=[TEST_UNIT, REAL_UNIT]), settings())
        self.assertTrue(r.ok)
        self.assertTrue(any("next to real ones" in w for w in r.warnings))

    def test_failing_project_script_blocks(self):
        r = rg.check(self.app("echo 'Plus granted without purchase'; exit 3\n"),
                     self.aab(units=[REAL_UNIT]), settings())
        self.assertFalse(r.ok)
        self.assertTrue(any("Plus granted without purchase" in b for b in r.blocking))

    def test_missing_script_warns_unless_required(self):
        aab = self.aab(units=[REAL_UNIT])
        self.assertTrue(rg.check(self.app(), aab, settings()).ok)
        r = rg.check(self.app(), aab, settings(require_project_gate=True))
        self.assertFalse(r.ok)
        self.assertTrue(any("no release_gate.sh" in b for b in r.blocking))

    def test_missing_bundle_blocks_and_switch_off_passes(self):
        a = self.app("exit 0\n")
        self.assertFalse(rg.check(a, str(self.tmp / "nope.aab"), settings()).ok)
        r = rg.check(a, str(self.tmp / "nope.aab"), settings(enabled=False))
        self.assertTrue(r.ok)
        self.assertTrue(r.warnings)

    def test_archive_keeps_latest_and_promotion_uses_it(self):
        with mock.patch.object(rg, "ARCHIVE_DIR", str(self.tmp / "archive")):
            a = self.app("exit 0\n")
            good = self.aab(units=[REAL_UNIT], name="good.aab")
            for code in (10, 11, 12, 13):
                rg.archive_bundle(a, good, code, settings(archive_keep=3))
            self.assertEqual(sorted(os.listdir(self.tmp / "archive" / "7")),
                             ["11.aab", "12.aab", "13.aab"])
            self.assertTrue(rg.check_promotion(a, [13], settings()).ok)
            r = rg.check_promotion(a, [10], settings())
            self.assertFalse(r.ok)
            self.assertTrue(any("no archived copy of build 10" in b for b in r.blocking))
            bad = self.aab(units=[TEST_UNIT], name="bad.aab")
            rg.archive_bundle(a, bad, 14, settings())
            r = rg.check_promotion(a, [14], settings())
            self.assertFalse(r.ok)
            self.assertTrue(any("build 14" in b for b in r.blocking))

    def test_summary_reads_plainly(self):
        r = rg.check(self.app("exit 0\n"), self.aab(units=[TEST_UNIT]), settings())
        self.assertTrue(r.summary().startswith("Release gate BLOCKED production"))


if __name__ == "__main__":
    unittest.main()
