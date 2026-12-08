"""Make several collections one after another (one GPU, one batch at a time).

    python run_collections.py night_creatures elena_winter mira_valentine valeria_summer olympus fantasy_realms

A character collection waits (up to --wait-ref minutes) until its reference portrait has been chosen with
`make_levels.py --collection ... --ref <seed>`, so a long chain can start before every reference is picked.
Nothing is published: review each batch's _sheet.jpg, then `make_levels.py --collection ... --publish`.
"""
from __future__ import annotations

import argparse
import json
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))
from make_levels import BATCHES, log  # noqa: E402


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("ids", nargs="+", help="collection recipe ids (recipes/collections/<id>.json)")
    ap.add_argument("--wait-ref", type=int, default=240, help="minutes to wait for a character's reference")
    a = ap.parse_args()
    results = {}
    for cid in a.ids:
        recipe = HERE / "recipes" / "collections" / f"{cid}.json"
        col = json.loads(recipe.read_text(encoding="utf-8"))
        if col["kind"] == "character":
            ref = BATCHES / f"col_{cid}" / "_ref" / "ref.png"
            deadline = time.time() + a.wait_ref * 60
            if not ref.exists():
                log(f"{cid}: waiting for its reference portrait ({ref})")
            while not ref.exists() and time.time() < deadline:
                time.sleep(60)
            if not ref.exists():
                log(f"{cid}: no reference chosen in {a.wait_ref} min, skipped")
                results[cid] = "skipped: no reference"
                continue
        log(f"=== {cid}")
        r = subprocess.run([sys.executable, "-u", str(HERE / "make_levels.py"), "--collection", str(recipe)],
                           cwd=str(HERE), check=False)
        summ = BATCHES / f"col_{cid}" / "_summary.json"
        try:
            s = json.loads(summ.read_text(encoding="utf-8"))
            results[cid] = f"{len(s.get('passed', []))}/10 pass, {s.get('minutes')} min"
        except Exception as e:
            results[cid] = f"exit {r.returncode}, no summary ({e})"
        log(f"=== {cid}: {results[cid]}")
    log("chain done: " + json.dumps(results))
    return 0


if __name__ == "__main__":
    sys.exit(main())
