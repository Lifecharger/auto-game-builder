"""Hot Color level pipeline: one command from a recipe to finished, checked levels.

    python make_levels.py --count 12                      # new batch, recipe recipes/hot_pinup.json
    python make_levels.py --count 12 --add-to-game        # ...and pack the passing levels into the game
    python make_levels.py --count 12 --add-to-game --publish   # ...and put them on cbn.lifechargergames.com
    python make_levels.py --resume batch_20261205_2300 --add-to-game --publish   # finish / continue a batch
    python make_levels.py --count 4 --themes pool_side,golden_bar     # only these recipe themes

Collections (10 pictures tied to an event; recipes/collections/<id>.json, see design/EVENTS.md in the game):
    python make_levels.py --collection recipes/collections/night_creatures.json             # a team: make + check
    python make_levels.py --collection recipes/collections/elena_winter.json --ref-only     # a woman: reference candidates
    python make_levels.py --collection recipes/collections/elena_winter.json --ref 123456   # pick her reference, make 10
    python make_levels.py --collection recipes/collections/elena_winter.json --publish      # pack into collections.json,
                                                                    # re-plan events.json, put the site live

Steps (all local: ComfyUI on this PC + Ollama; no paid API, no Claude agents):
  1. picks.json: one prompt per level from the recipe (theme scene + outfit + woman + expression +
     framing, in the recipe's source style). Themes used least often in the game come first.
  2. Candidates: --seeds Z-Image pictures per level, each through the content gate (young face,
     uniforms, nudity, logos, look-alikes = out), then a Qwen line-art page each; cpick keeps the
     page with enough closed cells and no big plain area.
  3. A level with no good candidate gets --seeds more, up to --max-seeds.
  4. Build: object list, SAM, face parts, regions from the line cells, palette, numbered page.
     A level whose build fails the structure check gets its picked candidate rejected and tries
     the next one (while candidates/seeds are left).
  5. Review files in the batch folder: index.html (every level, every candidate) and _sheet.jpg
     (picture + numbered page of each passing level). _summary.json lists pass / fail.
  6. --add-to-game: tools/pack_levels.py appends the passing levels to the game's level set.
     --publish: cbn-web/publish.py uploads the site + levels and checks the live URLs.

Every stage caches its output in the level folder, so a rerun (or --resume) only does what is
missing. One GPU, one job at a time: the batch waits while ComfyUI is busy with other clients.
"""
from __future__ import annotations

import argparse
import json
import random
import re
import shutil
import subprocess
import sys
import time
from pathlib import Path

HERE = Path(__file__).resolve().parent


def _local_settings() -> dict:
    """Machine paths live in cbn_settings.local.json next to this script (not in the repo):
    {"hot_color": {"root": "<Hot CBN folder>", "packer": "<game>/tools/pack_levels.py",
                   "publisher": "<cbn-web worker>/publish.py"}}"""
    try:
        return json.loads((HERE / "cbn_settings.local.json").read_text(encoding="utf-8")).get("hot_color") or {}
    except Exception:
        return {}


_LS = _local_settings()
HOT_CBN = Path(_LS.get("root") or HERE.parent)            # batches/ and _game_levels/ live here
BATCHES = HOT_CBN / "batches"
GAME_LEVELS = HOT_CBN / "_game_levels"                    # levels/ inside = what the game serves
PACKER = Path(_LS["packer"]) if _LS.get("packer") else None
PUBLISHER = Path(_LS["publisher"]) if _LS.get("publisher") else None
BATCH = HERE / "hot_cbn_batch.py"
CAND_MIN_CELLS = 180                                      # same bar as hot_cbn_batch.cpick
CAND_MAX_PLAIN = 0.15


def log(msg: str) -> None:
    print(time.strftime("%H:%M:%S ") + msg, flush=True)


def jload(p: Path, default=None):
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except Exception:
        return {} if default is None else default


def jsave(p: Path, obj) -> None:
    tmp = p.with_suffix(p.suffix + ".part")
    tmp.write_text(json.dumps(obj, indent=1, ensure_ascii=False), encoding="utf-8")
    tmp.replace(p)


# ------------------------------------------------------------------ 1. picks from the recipe
def game_ids() -> list[str]:
    return [lv["id"] for lv in jload(GAME_LEVELS / "levels" / "index.json").get("levels", [])]


def batch_ids() -> list[str]:
    """Level ids already planned in other batches (so two batches never reuse one)."""
    out = []
    for p in BATCHES.glob("*/picks.json"):
        out += [x.get("id", "") for x in jload(p, [])]
    return out


def make_picks(recipe: dict, count: int, rng: random.Random, only_themes: list[str]) -> list[dict]:
    themes = [t for t in recipe["themes"] if not only_themes or t["id"] in only_themes]
    if not themes:
        raise SystemExit("no recipe theme matches --themes")
    taken = set(game_ids()) | set(batch_ids())
    used = {t["id"]: sum(1 for i in taken if i == t["id"] or i.startswith(t["id"] + "_")) for t in themes}
    order = sorted(themes, key=lambda t: (used[t["id"]], rng.random()))
    n_smile = int(round(count * float(recipe.get("smile_share", 0.2))))
    smile_slots = set(rng.sample(range(count), min(n_smile, count))) if recipe.get("smiles") else set()
    women = list(recipe["women"])
    rng.shuffle(women)
    picks = []
    for k in range(count):
        t = order[k % len(order)]
        used[t["id"]] += 1
        n = used[t["id"]]
        lid = t["id"] if n == 1 and t["id"] not in taken else f"{t['id']}_{n}"
        while lid in taken:
            n += 1
            lid = f"{t['id']}_{n}"
        taken.add(lid)
        woman = women[k % len(women)]
        age = rng.choice(recipe["ages"])
        expr = rng.choice(recipe["smiles"]) if k in smile_slots else rng.choice(recipe["expressions"])
        outfit = rng.choice(t["outfits"])
        # "a blonde woman with ..." -> "a blonde woman in her mid-twenties with ..."
        who = re.sub(r"\bwoman\b", f"woman {age}", woman, count=1)
        subject = (f"{who}, {recipe['face']}, {recipe['body']}, wearing {outfit}, {t['scene']}, "
                   f"{t.get('framing', 'framed from the knees up')}, {expr}")
        title = t["title"] if n == 1 else f"{t['title']} {_roman(n)}"
        picks.append({"nn": k + 1, "folder": f"{k + 1:02d}_{lid}", "id": lid, "title": title,
                      "category": t.get("category", "Glamour"), "theme": t["id"], "style": recipe.get("style", "pinup"),
                      "aspect": t.get("aspect", recipe.get("aspect", "portrait")), "subject": subject, "cands": 0})
    return picks


def _roman(n: int) -> str:
    return {2: "II", 3: "III", 4: "IV", 5: "V", 6: "VI", 7: "VII", 8: "VIII", 9: "IX"}.get(n, str(n))



# ------------------------------------------------------------------ 1b. collections (event sets of 10)
COLLECTION_SIZE = 10
REF_SEEDS = 6


def collection_batch(col: dict) -> Path:
    return BATCHES / f"col_{col['id']}"


def ref_subject(col: dict) -> str:
    ch = col["character"]
    return (f"{ch['look']}, {col.get('face', '')}, {col.get('body', '')}, wearing {ch.get('ref_outfit', 'a simple fitted black dress')}, "
            "standing and facing the viewer with her arms relaxed at her sides, her whole face clearly visible and "
            "evenly lit, framed from the thighs up, calm confident expression, plain soft light grey studio background")


def collection_picks(col: dict, ref: Path | None) -> list[dict]:
    """One pick per recipe picture, ids <collection>_01..10 (fixed, so a rerun or redo keeps them)."""
    pics = col["pictures"]
    if len(pics) != COLLECTION_SIZE:
        raise SystemExit(f"{col['id']}: {len(pics)} pictures, a collection has {COLLECTION_SIZE}")
    if col["kind"] == "character" and ref is None:
        raise SystemExit(f"{col['id']}: pick her reference first (--ref-only, then --ref <seed>)")
    picks = []
    for k, pic in enumerate(pics):
        who = col["character"]["look"] if col["kind"] == "character" else pic["woman"]
        subject = (f"{who}, {col.get('face', '')}, {col.get('body', '')}, wearing {pic['outfit']}, {pic['scene']}, "
                   f"{pic.get('framing', 'framed from the knees up')}, {pic.get('expression', 'calm alluring look')}")
        lid = f"{col['id']}_{k + 1:02d}"
        pk = {"nn": k + 1, "folder": f"{k + 1:02d}_{lid}", "id": lid, "title": pic["title"],
              "category": col.get("category", "Glamour"), "theme": col["id"], "collection": col["id"],
              "style": col.get("style", "pinup"), "aspect": col.get("aspect", "portrait"), "subject": subject, "cands": 0}
        if ref is not None:
            pk["ref"] = str(ref)
        picks.append(pk)
    return picks


def ref_candidates(out: Path, col: dict, n: int) -> Path | None:
    """Z-Image reference portraits of the collection's woman, content-checked, on _ref_sheet.jpg."""
    rdir = out / "_ref"
    rdir.mkdir(parents=True, exist_ok=True)
    picks = [{"nn": 1, "folder": "ref", "id": f"{col['id']}_ref", "title": col["character"]["name"],
              "category": col.get("category", ""), "style": col.get("style", "pinup"), "aspect": "portrait",
              "subject": ref_subject(col), "cands": n}]
    old = jload(rdir / "picks.json", [])
    if old and old[0].get("cands", 0) >= n:
        picks[0]["cands"] = old[0]["cands"]
    jsave(rdir / "picks.json", picks)
    cmd = [sys.executable, str(BATCH), "--picks", str(rdir / "picks.json"), "--out", str(rdir), "--stages", "cgen,ccontent"]
    log(f"reference candidates for {col['character']['name']}: {n}")
    with open(rdir / "_log.txt", "a", encoding="utf-8") as f:
        subprocess.run(cmd, cwd=str(HERE), stdout=f, stderr=subprocess.STDOUT, check=False)
    return ref_sheet(rdir)


def ref_sheet(rdir: Path) -> Path | None:
    import cv2
    import numpy as np
    tiles = []
    for c in sorted((rdir / "ref" / "_cands").glob("s*")):
        im = cv2.imread(str(c / "_gen.png"))
        if im is None:
            continue
        ct = jload(c / "_content.json")
        im = cv2.resize(im, (416, int(im.shape[0] * 416 / im.shape[1])), interpolation=cv2.INTER_AREA)
        ok = ct.get("pass")
        cv2.rectangle(im, (0, 0), (416, 30), (0, 110, 0) if ok else (0, 0, 150), -1)
        cv2.putText(im, f"{c.name[1:]}  age {ct.get('apparent_age')}  {'ok' if ok else 'FLAGGED'}", (6, 21),
                    cv2.FONT_HERSHEY_SIMPLEX, 0.58, (255, 255, 255), 1)
        tiles.append(im)
    if not tiles:
        return None
    cols = 3
    th = max(t.shape[0] for t in tiles)
    rows = (len(tiles) + cols - 1) // cols
    sheet = np.full((rows * th, cols * 416, 3), 40, np.uint8)
    for i, t in enumerate(tiles):
        y, x = (i // cols) * th, (i % cols) * 416
        sheet[y:y + t.shape[0], x:x + t.shape[1]] = t
    dest = rdir / "_ref_sheet.jpg"
    cv2.imwrite(str(dest), sheet, [cv2.IMWRITE_JPEG_QUALITY, 88])
    return dest


def choose_ref(out: Path, seed: str) -> Path:
    src = out / "_ref" / "ref" / "_cands" / f"s{seed.lstrip('s')}" / "_gen.png"
    if not src.exists():
        raise SystemExit(f"no reference candidate {seed} in {out / '_ref'}")
    if not jload(src.parent / "_content.json").get("pass"):
        raise SystemExit(f"reference {seed} failed the content gate; pick a passing one")
    dest = out / "_ref" / "ref.png"
    dest.write_bytes(src.read_bytes())
    jsave(out / "_ref" / "chosen.json", {"seed": seed.lstrip("s"), "src": str(src), "at": time.strftime("%Y-%m-%d %H:%M")})
    log(f"reference = {src}")
    return dest

# ------------------------------------------------------------------ 2-4. run the batch stages
def run_batch(out: Path, stages: str, only: list[int] | None = None) -> None:
    cmd = [sys.executable, str(BATCH), "--picks", str(out / "picks.json"), "--out", str(out),
           "--stages", stages, "--builder", "cells"]
    if only:
        cmd += ["--only", ",".join(str(n) for n in only)]
    log(f"stages {stages}" + (f" for levels {only}" if only else ""))
    with open(out / "_log.txt", "a", encoding="utf-8") as f:
        f.write(f"\n### {time.strftime('%Y-%m-%d %H:%M:%S')} {stages} {only or 'all'}\n")
        f.flush()
        subprocess.run(cmd, cwd=str(HERE), stdout=f, stderr=subprocess.STDOUT, check=False)


def pick_ok(d: Path) -> bool:
    sc = jload(d / "_cands" / "_pick.json").get("score") or {}
    return bool(sc.get("ok_page")) and sc.get("cells", 0) >= CAND_MIN_CELLS and \
        sc.get("largest_plain", 1.0) <= CAND_MAX_PLAIN and (d / "_qwen_lineart.png").exists()


def content_passed_cands(d: Path, p: dict) -> list[Path]:
    root = d / "_cands"
    if not root.exists():
        return []
    return [c for c in root.iterdir() if c.is_dir() and c.name.startswith("s")
            and jload(c / "_content.json").get("pass") and c.name not in (p.get("reject") or [])]


def built_pass(d: Path) -> bool:
    m = jload(d / "asset.json").get("metrics") or {}
    return m.get("verdict") == "pass"


def run(out: Path, seeds: int, max_seeds: int, rounds: int) -> list[dict]:
    picks_p = out / "picks.json"
    for rnd in range(1, rounds + 1):
        picks = jload(picks_p, [])
        # candidates: top up the levels that have no good page yet
        need = [p for p in picks if not p.get("dropped") and not pick_ok(out / p["folder"]) and p["cands"] < max_seeds]
        if need:
            for p in need:
                p["cands"] = min(max_seeds, p["cands"] + seeds)
            jsave(picks_p, picks)
            only = [p["nn"] for p in need]
            run_batch(out, "cgen,ccontent", only)
            run_batch(out, "cqwen,cpick", only)
            picks = jload(picks_p, [])
        # build everything that has a good page and no passing build yet
        todo = [p for p in picks if not p.get("dropped") and pick_ok(out / p["folder"]) and not built_pass(out / p["folder"])]
        if todo:
            run_batch(out, "objects,sam,face,build", [p["nn"] for p in todo])
        # a failed build: reject that candidate, let the next round pick another one
        picks = jload(picks_p, [])
        retry = False
        for p in picks:
            d = out / p["folder"]
            if p.get("dropped"):
                continue
            if pick_ok(d) and (d / "asset.json").exists() and not built_pass(d):
                picked = jload(d / "_cands" / "_pick.json").get("picked")
                left = [c for c in content_passed_cands(d, p) if c.name != picked]
                if picked and (left or p["cands"] < max_seeds):
                    p.setdefault("reject", []).append(picked)
                    (d / "_cands" / "_pick.json").unlink(missing_ok=True)
                    (d / "asset.json").unlink(missing_ok=True)
                    retry = True
            elif not pick_ok(d) and p["cands"] < max_seeds:
                retry = True
        jsave(picks_p, picks)
        done = sum(1 for p in picks if built_pass(out / p["folder"]) and not p.get("dropped"))
        log(f"round {rnd}: {done}/{len(picks)} levels pass")
        if not retry:
            break
        if any(p.get("reject") for p in picks):          # re-pick among the remaining candidates
            run_batch(out, "cpick", [p["nn"] for p in picks
                                     if p.get("reject") and not p.get("dropped") and not built_pass(out / p["folder"])])
    run_batch(out, "report")
    return jload(picks_p, [])


def review(out: Path, drop: list[str], redo: list[str], why: str) -> None:
    """After looking at _sheet.jpg: --drop removes a level from the batch, --redo throws away its
    picked picture so the next run picks another candidate (or makes new seeds)."""
    picks = jload(out / "picks.json", [])
    known = {p["id"] for p in picks}
    for i in drop + redo:
        if i not in known:
            raise SystemExit(f"unknown level id {i!r}; ids in this batch: {', '.join(sorted(known))}")
    for p in picks:
        d = out / p["folder"]
        if p["id"] in drop:
            p["dropped"] = why or "dropped at review"
            log(f"dropped {p['id']}: {p['dropped']}")
        elif p["id"] in redo:
            picked = jload(d / "_cands" / "_pick.json").get("picked")
            if picked:
                p.setdefault("reject", []).append(picked)
                p.setdefault("review_notes", []).append({"rejected": picked, "why": why or "redo at review"})
            for f in ("_pick.json",):
                (d / "_cands" / f).unlink(missing_ok=True)
            (d / "asset.json").unlink(missing_ok=True)
            p.pop("dropped", None)
            log(f"redo {p['id']}: rejected {picked}")
    jsave(out / "picks.json", picks)


# ------------------------------------------------------------------ 5. review sheet + summary
def contact_sheet(out: Path, passed: list[dict]) -> Path | None:
    if not passed:
        return None
    import cv2
    import numpy as np
    w = 420
    tiles = []
    for p in passed:
        d = out / p["folder"]
        row = []
        for name in ("00_source.jpg", "04_numbered.png"):
            im = cv2.imread(str(d / name))
            if im is None:
                continue
            im = cv2.resize(im, (w, int(im.shape[0] * w / im.shape[1])), interpolation=cv2.INTER_AREA)
            row.append(im)
        if len(row) != 2:
            continue
        h = max(r.shape[0] for r in row)
        row = [cv2.copyMakeBorder(r, 0, h - r.shape[0], 0, 0, cv2.BORDER_CONSTANT, value=(40, 40, 40)) for r in row]
        tile = np.hstack(row)
        cv2.rectangle(tile, (0, 0), (tile.shape[1], 30), (0, 0, 0), -1)
        cv2.putText(tile, f"{p['folder']}  {p['title']}", (8, 21), cv2.FONT_HERSHEY_SIMPLEX, 0.6, (0, 230, 255), 1)
        tiles.append(tile)
    cols = 2
    th = max(t.shape[0] for t in tiles)
    tw = tiles[0].shape[1]
    rows = (len(tiles) + cols - 1) // cols
    sheet = np.full((rows * th, cols * tw, 3), 40, np.uint8)
    for i, t in enumerate(tiles):
        y, x = (i // cols) * th, (i % cols) * tw
        sheet[y:y + t.shape[0], x:x + t.shape[1]] = t
    dest = out / "_sheet.jpg"
    cv2.imwrite(str(dest), sheet, [cv2.IMWRITE_JPEG_QUALITY, 85])
    return dest


# ------------------------------------------------------------------ 6. into the game
def portrait_card(level_dir: Path) -> Path | None:
    """The collection card portrait of a character: a 3:4 crop of the upper part of her cover picture."""
    import cv2
    src = level_dir / "00_source.jpg"
    im = cv2.imread(str(src)) if src.exists() else None
    if im is None:
        return None
    h, w = im.shape[:2]
    ch = int(h * 0.62)
    cw = min(w, int(ch * 0.75))
    x0 = (w - cw) // 2
    dest = level_dir.parent / "_ref" / "portrait_card.jpg"
    dest.parent.mkdir(parents=True, exist_ok=True)
    cv2.imwrite(str(dest), im[0:ch, x0:x0 + cw], [cv2.IMWRITE_JPEG_QUALITY, 95])
    return dest


def add_to_game(out: Path, passed: list[dict], col: dict | None = None) -> bool:
    if PACKER is None or not PACKER.exists():
        log("no packer: set hot_color.packer in cbn_settings.local.json")
        return False
    if not passed:
        log("nothing to add")
        return False
    man = {"add": True, "levels": [{"src": str(out / p["folder"]), "id": p["id"], "title": p["title"],
                                    "category": p["category"]} for p in passed]}
    if col is not None:                          # a collection: collections.json, never index.json
        man["collection"] = {k: col[k] for k in ("id", "kind", "title", "theme", "accent", "season", "event_title",
                                                 "category") if k in col}
        if col.get("kind") == "character":
            man["collection"]["character"] = col["character"]["name"]
            card = portrait_card(out / passed[0]["folder"])   # painted like the game, not the photo-style ref
            if card is not None:
                man["collection"]["portrait_src"] = str(card)
    import person_cut                                 # the woman's mask -> the cut-out library card
    for pk in passed:
        if person_cut.write_person_png(out / pk["folder"]) is None:
            log(f"{pk['id']}: no woman mask in {pk['folder']}/_masks.npz for its cut-out card; --redo or --drop it")
            return False
    mp = out / "_game_manifest.json"
    jsave(mp, man)
    (GAME_LEVELS / "_backups").mkdir(parents=True, exist_ok=True)
    idx = GAME_LEVELS / "levels" / "index.json"
    if idx.exists():
        (GAME_LEVELS / "_backups" / f"index_{time.strftime('%Y%m%d_%H%M%S')}.json").write_bytes(idx.read_bytes())
    log(f"packing {len(passed)} levels into {GAME_LEVELS / 'levels'}")
    r = subprocess.run([sys.executable, str(PACKER), "--root", str(GAME_LEVELS), "--manifest", str(mp)],
                       cwd=str(PACKER.parent), check=False)
    if r.returncode != 0:
        log("pack FAILED")
        return False
    r = subprocess.run([sys.executable, str(PACKER), "--root", str(GAME_LEVELS), "--validate"],
                       cwd=str(PACKER.parent), check=False)
    log("validate " + ("ok" if r.returncode == 0 else "FAILED"))
    return r.returncode == 0


def publish() -> bool:
    if PUBLISHER is None or not PUBLISHER.exists():
        log("no publisher: set hot_color.publisher in cbn_settings.local.json")
        return False
    planner = PACKER.parent / "plan_events.py" if PACKER else None
    if planner and planner.exists():
        log("re-planning events.json")
        r = subprocess.run([sys.executable, str(planner), "--root", str(GAME_LEVELS)], cwd=str(planner.parent), check=False)
        if r.returncode != 0:
            log("event planning FAILED")
            return False
    log("publishing cbn.lifechargergames.com")
    r = subprocess.run([sys.executable, str(PUBLISHER)], cwd=str(PUBLISHER.parent), check=False)
    log("publish " + ("ok" if r.returncode == 0 else "FAILED"))
    return r.returncode == 0


# ------------------------------------------------------------------ main
def main() -> int:
    for s in (sys.stdout, sys.stderr):
        try:
            s.reconfigure(encoding="utf-8", errors="replace")
        except Exception:
            pass
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--count", type=int, default=0, help="levels to make (new batch)")
    ap.add_argument("--recipe", type=Path, default=HERE / "recipes" / "hot_pinup.json")
    ap.add_argument("--themes", default="", help="comma list of recipe theme ids (default: all, least used first)")
    ap.add_argument("--name", default="", help="batch folder name (default batch_<date>_<time>)")
    ap.add_argument("--resume", default="", help="continue an existing batch folder")
    ap.add_argument("--seeds", type=int, default=3, help="Z-Image seeds per level per round")
    ap.add_argument("--max-seeds", type=int, default=9, help="give up on a level after this many seeds")
    ap.add_argument("--rounds", type=int, default=4)
    ap.add_argument("--rng", type=int, default=0, help="recipe shuffle seed (default: time)")
    ap.add_argument("--add-to-game", action="store_true")
    ap.add_argument("--publish", action="store_true", help="implies --add-to-game")
    ap.add_argument("--drop", default="", help="review: comma list of level ids to leave out of this batch")
    ap.add_argument("--redo", default="", help="review: comma list of level ids to make again from another picture")
    ap.add_argument("--why", default="", help="review: reason stored with --drop / --redo")
    ap.add_argument("--collection", type=Path, help="a collection recipe (recipes/collections/<id>.json)")
    ap.add_argument("--ref-only", action="store_true", help="collection of one woman: make reference candidates and stop")
    ap.add_argument("--ref", default="", help="collection of one woman: the chosen reference candidate seed")
    ap.add_argument("--ref-seeds", type=int, default=REF_SEEDS)
    ap.add_argument("--allow-short", action="store_true", help="publish a collection with fewer than 10 pictures")
    a = ap.parse_args()

    col = None
    if a.collection:
        col = jload(a.collection)
        if not col.get("id") or col.get("kind") not in ("character", "team"):
            raise SystemExit(f"bad collection recipe {a.collection}")
        out = collection_batch(col)
        out.mkdir(parents=True, exist_ok=True)
        jsave(out / "_collection.json", col)
        ref = None
        if col["kind"] == "character":
            if a.ref:
                ref = choose_ref(out, a.ref)
                if a.ref_only:                        # only choose; run_collections.py (or a later run) makes it
                    log(f"{col['id']}: reference {a.ref} chosen ({ref}); make it with --collection {a.collection}")
                    return 0
            elif (out / "_ref" / "ref.png").exists():
                ref = out / "_ref" / "ref.png"
            if a.ref_only or ref is None:
                sheet = ref_candidates(out, col, a.ref_seeds)
                log(f"look at {sheet} and choose: --collection {a.collection} --ref <seed>")
                return 0
        # Every run re-reads the recipe: a scene whose prompt (or reference) changed since its pictures were made
        # starts again from scratch (its old folder is moved to _replaced/, never deleted); unchanged scenes keep
        # their progress. So "edit the recipe, run again" redoes exactly the edited scenes.
        old = {p["id"]: p for p in jload(out / "picks.json", [])}
        picks = collection_picks(col, ref)
        for pk in picks:
            o = old.get(pk["id"])
            if o and o.get("ref") == pk.get("ref") and o.get("subject") == pk["subject"]:
                pk.update({k: o[k] for k in ("cands", "reject", "dropped", "cand", "review_notes") if k in o})
            elif o and (out / pk["folder"]).exists():
                dest = out / "_replaced" / f"{pk['folder']}_{time.strftime('%Y%m%d_%H%M%S')}"
                dest.parent.mkdir(parents=True, exist_ok=True)
                shutil.move(str(out / pk["folder"]), str(dest))
                log(f"{pk['id']}: recipe changed, old pictures moved to {dest}")
        jsave(out / "picks.json", picks)
    elif a.resume:
        out = BATCHES / a.resume if not Path(a.resume).is_absolute() else Path(a.resume)
        if not (out / "picks.json").exists():
            raise SystemExit(f"no batch at {out}")
    else:
        if a.count < 1:
            raise SystemExit("give --count N for a new batch, or --resume NAME")
        name = a.name or time.strftime("batch_%Y%m%d_%H%M")
        out = BATCHES / name
        out.mkdir(parents=True, exist_ok=True)
        if not (out / "picks.json").exists():
            recipe = jload(a.recipe)
            if not recipe.get("themes"):
                raise SystemExit(f"bad recipe {a.recipe}")
            seed = a.rng or int(time.time())
            picks = make_picks(recipe, a.count, random.Random(seed),
                               [t.strip() for t in a.themes.split(",") if t.strip()])
            jsave(out / "picks.json", picks)
            jsave(out / "_recipe_used.json", {"recipe": str(a.recipe), "rng": seed, "recipe_copy": recipe})
    log(f"batch {out}")
    drop = [i.strip() for i in a.drop.split(",") if i.strip()]
    redo = [i.strip() for i in a.redo.split(",") if i.strip()]
    if drop or redo:
        review(out, drop, redo, a.why)
    t0 = time.time()
    picks = run(out, a.seeds, a.max_seeds, a.rounds)
    passed = [p for p in picks if built_pass(out / p["folder"]) and not p.get("dropped")]
    dropped = [p for p in picks if p.get("dropped")]
    failed = [p for p in picks if p not in passed and p not in dropped]
    sheet = contact_sheet(out, passed)
    summary = {"batch": str(out), "minutes": round((time.time() - t0) / 60, 1),
               "passed": [{"id": p["id"], "title": p["title"], "folder": p["folder"]} for p in passed],
               "failed": [{"id": p["id"], "folder": p["folder"], "seeds_tried": p["cands"],
                           "why": _why(out / p["folder"])} for p in failed],
               "dropped": [{"id": p["id"], "folder": p["folder"], "why": p["dropped"]} for p in dropped],
               "review": {"report": str(out / "index.html"), "sheet": str(sheet) if sheet else None}}
    if a.add_to_game or a.publish:
        if col is not None and len(passed) < COLLECTION_SIZE and not a.allow_short:
            log(f"{col['id']}: only {len(passed)}/{COLLECTION_SIZE} pictures pass; redo the failed ones or pass --allow-short")
            summary["added_to_game"] = False
        else:
            summary["added_to_game"] = add_to_game(out, passed, col)
        if a.publish and summary["added_to_game"]:
            summary["published"] = publish()
    jsave(out / "_summary.json", summary)
    log(f"done: {len(passed)}/{len(picks)} levels pass in {summary['minutes']} min; summary {out / '_summary.json'}")
    return 0 if passed else 1


def _why(d: Path) -> str:
    m = jload(d / "asset.json").get("metrics") or {}
    if m.get("fails"):
        return "build check: " + "; ".join(m["fails"])
    pk = jload(d / "_cands" / "_pick.json")
    if pk.get("score"):
        sc = pk["score"]
        return f"best page {sc.get('cells')} cells, plain {sc.get('largest_plain')}"
    flagged = []
    for c in (d / "_cands").glob("s*/_content.json") if (d / "_cands").exists() else []:
        f = jload(c).get("flags") or {}
        flagged += [k for k, v in f.items() if v]
    return ("content gate: " + ", ".join(sorted(set(flagged)))) if flagged else "no usable candidate"


if __name__ == "__main__":
    sys.exit(main())
