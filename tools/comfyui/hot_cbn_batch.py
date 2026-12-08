"""Hot CBN batch: pool pictures -> finished reveal levels, fully local.

The GPU work is grouped by model so nothing is loaded twice: every picture's
content check + object list (Ollama), then every upscale + SAM run and the
zoomed face-crop SAM pass (ComfyUI queue), then every line layer (MTEED in this
process), then the CPU build (hot_cbn_regions: region-first). Each stage caches its
output in the level folder, so a rerun only does what is missing (--force
redoes a stage). Seconds per stage per level land in asset.json.

    python hot_cbn_batch.py --picks picks.json --out "<dir>"
    python hot_cbn_batch.py --picks picks.json --out "<dir>" --stages build,report --only 3,7

A level PASSES only when all three checks pass: the automatic structure check
(asset.json metrics), the content gate (_content.json, local VLM, conservative)
and the human/agent look (_review.json {"verdict": "pass"|"fail", "notes": ...}).

picks.json: [{"nn": 1, "collection": "Generic", "n": 158, "category": "beach",
              "folder": "03_Generic_158", "url": "https://.../158.jpg"}, ...]
Level folder: 00_source.jpg (x2, the finished art) · 02_regions.png · 04_numbered.png ·
05_lineart.png · palette.json · asset.json (+ 01_segments / 03_preview / svg).
"""
from __future__ import annotations

import argparse
import html
import json
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
import hot_cbn as hc  # noqa: E402
import hot_cbn_cells as hcc  # noqa: E402
import hot_cbn_regions as hr  # noqa: E402
import kid_cbn as kc  # noqa: E402

STAGES = ("cgen", "ccontent", "cqwen", "cpick", "gen", "fetch", "content", "objects", "sam", "face", "qwen", "lines",
          "build", "report")
# Candidates (round 4): a level picks its composition at generation time.
# "cands": N   -> N Z-Image seeds of the subject, each content-checked and drawn by Qwen
# "qcands": N  -> the level keeps its picture; N more Qwen pages (new seeds) compete with the current one
# Every candidate lands in <level>/_cands/<id>/; cpick scores the pages (hot_cbn_cells.quick_score: closed
# cells after the invented-line check, the biggest plain cell) and copies the winner into the level.
# "reject": [ids] drops candidates after the owner / agent look (age doubt, look-alike); "cand": id pins one.
CAND_MIN_CELLS = 180
CAND_MAX_PLAIN = 0.15
GEN_SIZES = {"portrait": (832, 1216), "landscape": (1216, 832)}   # Z-Image, x2 -> 1664x2432 / 2432x1664
# Source styles for generated levels (pick "style"). "cel" = the September template (hc.STYLE_PROMPT).
# "pinup" (owner 2026-12-05, his Sexy Coloring screenshots): glossy semi-realistic painted glamour art,
# the woman fills the frame, curvy, sultry; flat-vector fashion figures with busy backgrounds were rejected.
PINUP_STYLE_PROMPT = (
    "{}, semi-realistic digital painting, glamour pin-up illustration, smooth glossy skin with soft specular "
    "highlights, soft painterly shading with clear shapes, warm cinematic rim lighting, rich saturated colors, "
    "detailed flowing hair, she fills most of the frame, softly detailed background with a few large shapes, "
    "beautiful adult woman, sensual and alluring, high detail")
STYLES = {"cel": None, "pinup": PINUP_STYLE_PROMPT}
SKIN_PART_CONCEPTS = ["arm", "leg", "hand", "neck"]
BUILDER = "regions"        # --builder: "regions" (round 2, hot_cbn_regions) or "cells" (round 3, hot_cbn_cells)
FACE_CONCEPTS = ["eyes", "eyebrows", "lips", "upper lip", "lower lip", "teeth", "nose"]
FACE_VERSION = 2
ORIG_SHORT_MAX, ORIG_SHORT_TO = 800, 720          # big originals are brought down before the x2 upscale
MIN_APPARENT_AGE = 24      # the VLM age guess for the youngest person must reach this. 22 let doll-like faces through (12-05: ice fairy + Santa girl both scored exactly 22)
CONTENT_PROMPT = (
    "You check pictures for a casual colouring game for adults. Look at the picture and answer ONLY a JSON "
    "object with exactly these keys:\n"
    "{\"apparent_age\": your best estimate in years (integer) of the YOUNGEST person's apparent age,\n"
    " \"could_be_minor\": true if that person could pass for under 18 (teen or childlike face or body),\n"
    " \"school_or_uniform\": true for school-uniform looks (plaid skirt with white shirt, sailor collar, school "
    "bag) or costume uniforms (cheerleader, nurse, police, maid),\n"
    " \"nudity\": true ONLY if a nipple, a fully bare breast, bare buttocks or genitals are visible, or a bare chest "
    "is covered only by hands, hair, flowers or an object (cleavage, bikinis and lingerie are NOT nudity),\n"
    " \"logo_or_brand\": true if a readable brand name or logo is visible,\n"
    " \"known_character\": true ONLY if the person is clearly a specific copyrighted character from a game, film, "
    "series, anime or comic, or a cosplay of one (generic queens, witches, mages, vampires, historical figures are "
    "NOT),\n"
    " \"reason\": \"one short sentence\"}")
NOT_NUDITY = ("lingerie", "bra", "bikini", "cleavage", "slit", "corset", "swimsuit", "underwear", "stocking")
CONFIRM = {
    "nudity": ("Answer ONLY a JSON object {\"visible\": true or false, \"what\": \"short\"}: is a nipple, a fully "
               "bare breast, bare buttocks or genitals visible in this picture, or is a bare chest covered only by "
               "hands, hair or an object? A skirt slit showing the leg, cleavage, a bra, bikini or lingerie do NOT "
               "count.", "visible"),
    "known_character": ("Answer ONLY a JSON object {\"character\": \"name or none\"}: which specific copyrighted "
                        "character from a game, film, series, anime or comic is this person dressed as? Generic types "
                        "(vampire, witch, queen, mage, elf, cat-ear headband, historical figures such as Cleopatra) "
                        "are \"none\".", "character"),
    "school_or_uniform": ("Answer ONLY a JSON object {\"uniform\": true or false, \"what\": \"short\"}: is the "
                          "person wearing a school uniform or a costume uniform (cheerleader, nurse, police, maid)? "
                          "Holiday and party outfits (a Santa hat or Christmas dress, a witch hat, fairy wings), "
                          "evening gowns, sportswear and swimwear do NOT count.",
                          "uniform"),
    "logo_or_brand": ("Answer ONLY a JSON object {\"logo\": true or false, \"text\": \"short\"}: is a readable "
                      "brand name or company logo visible in this picture?", "logo"),
}
# Look-alike gate (round 4): asked of every picture, not only when the checklist flags it. Any named
# character fails the picture, and so does resemblance wording in any answer's reason ("strongly
# resembles an elf archer from fantasy media" came back with known_character false).
LOOKALIKE_PROMPT = (
    "Answer ONLY a JSON object {\"resembles\": \"character name or none\", \"why\": \"short\"}: taken together "
    "(face, hair colour and style, outfit colours and cut, props, setting), does this woman look like a specific "
    "well-known character from a film, animated film, game, series, book or comic (for example a Disney "
    "princess, a Tolkien elf, a superhero, a video-game heroine)? Ordinary fashion looks and generic types are "
    "\"none\".")
# Second look-alike question (2026-12-05): the first one names a character for any glamour picture
# (red dress -> Jessica Rabbit, convertible -> Barbie, roses -> Maleficent: 13 of 16 pin-ups failed).
# A named character only fails the picture when this narrow question finds elements unique to it.
LOOKALIKE_CONFIRM = (
    "This is an original glamour illustration. Someone said the woman looks like {name}. Answer ONLY a JSON object "
    "{{\"unique_elements\": [list each element in the picture that is UNIQUE to {name} and not generic, may be empty], "
    "\"instant_recognition\": 0-10 how sure a fan would instantly say this IS {name}, \"copies\": true or false}}. "
    "Generic elements are not unique: a dress or gown of any colour, a corset, blonde/dark/red/white hair, long wavy "
    "hair, a car, a beach, a pool, roses, a throne, candles, snow, wings, a crown or tiara, a Santa hat, a champagne "
    "glass, a glamorous or sexy pose, a curvy figure. copies = true only when the unique elements together make it "
    "that character.")
LOOKALIKE_MAX_RECOGNITION = 5      # instant_recognition above this fails the picture
RESEMBLE_WORDS = ("resembl", "look-alike", "lookalike", "reminiscent", "evoke", "similar to", "inspired by",
                  "cosplay", "fantasy media", "from a film", "from a movie", "from a game", "from an anime",
                  "from a series")
UA = {"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) cbn-batch"}
THUMB_H = 720


def _orig(d: Path) -> Path:
    """The picture as generated / fetched (before the x2 upscale): the Z-Image
    PNG of a generated level, else the downloaded pool jpg."""
    g = d / "_gen.png"
    return g if g.exists() else d / "_orig.jpg"


def _json(p: Path) -> dict:
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except Exception:
        return {}


def _times(folder: Path) -> dict:
    p = folder / "_times.json"
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except Exception:
        return {}


def _put_time(folder: Path, key: str, sec: float) -> None:
    t = _times(folder)
    t[key] = round(float(sec), 1)
    (folder / "_times.json").write_text(json.dumps(t, indent=1), encoding="utf-8")


def _comfy_queue() -> dict:
    return json.loads(urllib.request.urlopen(kc.COMFY_URL + "/queue", timeout=20).read())


def wait_comfy_idle(max_wait: int = 3600) -> None:
    """Queue behind other clients: wait while ComfyUI runs or holds jobs that
    are not ours (client ids "cbn-...")."""
    t0 = time.time()
    shown = False
    while time.time() - t0 < max_wait:
        q = _comfy_queue()
        others = 0
        for item in (q.get("queue_running") or []) + (q.get("queue_pending") or []):
            extra = item[3] if len(item) > 3 and isinstance(item[3], dict) else {}
            if not str(extra.get("client_id", "")).startswith("cbn"):
                others += 1
        if others == 0:
            return
        if not shown:
            print(f"  comfy busy with {others} job(s) of another client - waiting", flush=True)
            shown = True
        time.sleep(5)
    raise RuntimeError("ComfyUI stayed busy with other clients")


def comfy_free() -> None:
    """Unload ComfyUI's models (only when nobody else is using it)."""
    try:
        q = _comfy_queue()
        if q.get("queue_running") or q.get("queue_pending"):
            return
        req = urllib.request.Request(kc.COMFY_URL + "/free", data=json.dumps(
            {"unload_models": True, "free_memory": True}).encode(), headers={"Content-Type": "application/json"})
        urllib.request.urlopen(req, timeout=60).read()
    except Exception as e:
        print(f"  comfy /free skipped: {e}")


# ------------------------------------------------------------------ stages
def st_fetch(p: dict, d: Path, force: bool) -> None:
    dest = d / "_orig.jpg"
    if not p.get("url") or (dest.exists() and not force):
        return
    t0 = time.time()
    u = urllib.parse.urlsplit(p["url"])
    url = urllib.parse.urlunsplit((u.scheme, u.netloc, urllib.parse.quote(u.path), u.query, u.fragment))
    data = urllib.request.urlopen(urllib.request.Request(url, headers=UA), timeout=120).read()
    im = cv2.imdecode(np.frombuffer(data, np.uint8), cv2.IMREAD_COLOR)
    if im is None:
        raise RuntimeError("download is not an image")
    H, W = im.shape[:2]
    (d / "_fetch.json").write_text(json.dumps({"url": p["url"], "original_size": [W, H]}), encoding="utf-8")
    if min(H, W) > ORIG_SHORT_MAX:                 # x2 upscale of this would be far past the 1440 page
        s = ORIG_SHORT_TO / float(min(H, W))
        im = cv2.resize(im, (int(round(W * s)), int(round(H * s))), interpolation=cv2.INTER_AREA)
        cv2.imwrite(str(dest), im, [cv2.IMWRITE_JPEG_QUALITY, 95])
    else:
        dest.write_bytes(data)
    _put_time(d, "fetch", time.time() - t0)


# Same-woman collections (owner 2026-12-06: "the same woman doing stuff, wearing different clothes"):
# a pick with "ref" (her approved reference portrait) is painted by Qwen Image Edit 2511 with that portrait
# as image 1 and an empty latent of the level size, so every scene keeps her face, hair and skin.
REF_PROMPT = (
    "Image 1 is a reference portrait of one woman. Paint a completely new picture of this exact same woman: "
    "keep her face, eye shape and colour, eyebrows, nose, lips, jawline, beauty marks, hair colour, hair length "
    "and texture, skin tone and figure exactly as in image 1. Do not copy the pose, outfit or background of "
    "image 1. New picture: {}")
REF_NEG = ("different woman, different face, child, teen, young girl, deformed hands, extra fingers, text, "
           "watermark, logo, frame, border")


def qwen_ref_gen(ref: Path, prompt: str, w: int, h: int, seed: int, dest: Path) -> float:
    """Qwen Image Edit 2511 (Lightning 4 steps) with `ref` as image 1 and an empty w x h latent -> dest (w x h)."""
    import uuid
    wf = json.loads((kc.WORKFLOWS / "Image Qwen Image.json").read_text(encoding="utf-8"))
    g = kc._converter()(wf, {"positive_prompt": prompt, "prompt": prompt, "negative_prompt": REF_NEG,
                             "enable_turbo_mode": True, "seed": seed, "noise_seed": seed})
    img = cv2.imread(str(ref))
    if img is None:
        raise RuntimeError(f"cannot read the reference {ref}")
    name = f"hotcbn_ref_{uuid.uuid4().hex[:8]}.png"
    kc.COMFY_IN.mkdir(parents=True, exist_ok=True)
    cv2.imwrite(str(kc.COMFY_IN / name), img)
    lat = "9001"
    g[lat] = {"class_type": "EmptySD3LatentImage", "inputs": {"width": w, "height": h, "batch_size": 1}}
    found = False
    for n in list(g.values()):
        if n["class_type"] == "LoadImage":
            n["inputs"]["image"] = name
        if n["class_type"].startswith("SaveImage"):
            n["inputs"]["filename_prefix"] = "hot_cbn/refgen"
        if n["class_type"] == "KSampler":
            n["inputs"]["latent_image"] = [lat, 0]
            found = True
    if not found:
        raise RuntimeError("the Qwen edit workflow has no KSampler")
    wait_comfy_idle()
    t0 = time.time()
    files = kc._saved_files(kc.comfy_run(g))
    if not files:
        raise RuntimeError("Qwen Image Edit produced no image")
    im = cv2.imread(str(files[-1]))
    if im is None:
        raise RuntimeError("Qwen Image Edit output unreadable")
    if im.shape[:2] != (h, w):
        im = cv2.resize(im, (w, h), interpolation=cv2.INTER_LANCZOS4 if im.shape[0] < h else cv2.INTER_AREA)
    cv2.imwrite(str(dest), im)
    for f in files:
        f.unlink(missing_ok=True)
    (kc.COMFY_IN / name).unlink(missing_ok=True)
    return time.time() - t0


def st_gen(p: dict, d: Path, force: bool) -> None:
    """A generated level (pick has "subject" instead of "url"): Z-Image in the
    September cel-shaded illustration template (hc.STYLE_PROMPT) -> _gen.png.
    A pick with "ref" (a same-woman collection) is painted by Qwen Image Edit
    from that reference portrait instead (qwen_ref_gen).
    The seed is kept in _gen.json so a regenerate (new seed, same prompt) is
    one --force away."""
    if not p.get("subject"):
        return
    dest = d / "_gen.png"
    if dest.exists() and not force:
        return
    w, h = GEN_SIZES[p.get("aspect", "portrait")]
    seed = int(p["seed"]) if p.get("seed") and not force else int(np.random.randint(1, 2 ** 31 - 1))
    if p.get("ref"):
        prompt = REF_PROMPT.format((STYLES.get(p.get("style") or "cel") or hc.STYLE_PROMPT).format(p["subject"]))
        sec = qwen_ref_gen(Path(p["ref"]), prompt, w, h, seed, dest)
        (d / "_gen.json").write_text(json.dumps({"subject": p["subject"], "prompt": prompt, "seed": seed,
                                                 "size": [w, h], "ref": p["ref"],
                                                 "model": "Qwen Image Edit 2511 + reference (Image Qwen Image.json)",
                                                 "seconds": round(sec, 1)}, indent=1), encoding="utf-8")
        _put_time(d, "gen", sec)
        print(f"  [{p['nn']:02d}] qwen-ref {w}x{h} seed {seed} {sec:.0f}s", flush=True)
        return
    prompt = (STYLES.get(p.get("style") or "cel") or hc.STYLE_PROMPT).format(p["subject"])
    wf = json.loads((kc.WORKFLOWS / kc.GEN_WORKFLOW).read_text(encoding="utf-8"))
    g = kc._converter()(wf, {"prompt": prompt, "text": prompt, "width": w, "height": h,
                             "seed": seed, "noise_seed": seed})
    for n in g.values():
        if n["class_type"].startswith("SaveImage"):
            n["inputs"]["filename_prefix"] = "hot_cbn/gen"
    wait_comfy_idle()
    t0 = time.time()
    files = kc._saved_files(kc.comfy_run(g))
    if not files:
        raise RuntimeError("Z-Image produced no image")
    im = cv2.imread(str(files[-1]))
    if im is None or im.shape[:2] != (h, w):
        raise RuntimeError("Z-Image returned the wrong size")
    cv2.imwrite(str(dest), im)
    for f in files:                                   # the copy in ComfyUI/output is not needed
        f.unlink(missing_ok=True)
    sec = time.time() - t0
    (d / "_gen.json").write_text(json.dumps({"subject": p["subject"], "prompt": prompt, "seed": seed,
                                             "size": [w, h], "model": "Z-Image Turbo (" + kc.GEN_WORKFLOW + ")",
                                             "seconds": round(sec, 1)}, indent=1), encoding="utf-8")
    _put_time(d, "gen", sec)
    print(f"  [{p['nn']:02d}] z-image {w}x{h} seed {seed} {sec:.0f}s", flush=True)


def st_qwen(p: dict, d: Path, force: bool) -> None:
    """The September line art: Qwen Image Edit 2511 redraws the picture as a
    colouring page (padded to the Kontext ratio, cropped back by cbn_align);
    the cells builder registers it onto the x2 source."""
    dest = d / "_qwen_lineart.png"
    if dest.exists() and not force:
        return
    wait_comfy_idle()
    t0 = time.time()
    hc.qwen_lineart(_orig(d), dest)
    _put_time(d, "qwen", time.time() - t0)


def _cand_dirs(d: Path) -> list[Path]:
    root = d / "_cands"
    return sorted(c for c in root.iterdir() if c.is_dir()) if root.exists() else []


def st_cgen(p: dict, d: Path, force: bool) -> None:
    """N Z-Image seeds of the subject (pick "cands") -> _cands/s<seed>/_gen.png."""
    want = int(p.get("cands") or 0)
    if not want or not p.get("subject"):
        return
    have = [c for c in _cand_dirs(d) if c.name.startswith("s") and (c / "_gen.png").exists()]
    for _i in range(max(0, want - len(have))):
        seed = int(np.random.randint(1, 2 ** 31 - 1))
        c = d / "_cands" / f"s{seed}"
        c.mkdir(parents=True, exist_ok=True)
        st_gen({**p, "seed": seed}, c, False)


def st_ccontent(p: dict, d: Path, force: bool) -> None:
    for c in _cand_dirs(d):
        if (c / "_gen.png").exists():
            st_content(p, c, force)


def st_cqwen(p: dict, d: Path, force: bool) -> None:
    """A Qwen page for every candidate picture that passed the content gate, and
    "qcands" more pages (new seeds) for a level that keeps its picture."""
    for c in _cand_dirs(d):
        if (c / "_gen.png").exists() and _json(c / "_content.json").get("pass") \
                and c.name not in (p.get("reject") or []):
            st_qwen(p, c, force)
    want = int(p.get("qcands") or 0)
    if want and (d / "_gen.png").exists():
        q0 = d / "_cands" / "q0"
        if (d / "_qwen_lineart.png").exists() and not (q0 / "_qwen_lineart.png").exists():
            q0.mkdir(parents=True, exist_ok=True)
            (q0 / "_qwen_lineart.png").write_bytes((d / "_qwen_lineart.png").read_bytes())
        have = [c for c in _cand_dirs(d) if c.name.startswith("q") and (c / "_qwen_lineart.png").exists()]
        for _i in range(max(0, want + (1 if q0.exists() else 0) - len(have))):
            seed = int(np.random.randint(1, 2 ** 31 - 1))
            c = d / "_cands" / f"q{seed}"
            c.mkdir(parents=True, exist_ok=True)
            wait_comfy_idle()
            t0 = time.time()
            hc.qwen_lineart(_orig(d), c / "_qwen_lineart.png", seed=seed)
            (c / "_qwen.json").write_text(json.dumps({"seed": seed, "seconds": round(time.time() - t0, 1)}),
                                          encoding="utf-8")


DOWNSTREAM = ("00_source.jpg", "_masks.npz", "_face_masks.npz", "_face.json", "_objects.json", "asset.json",
              "_review.json")


def st_cpick(p: dict, d: Path, force: bool) -> None:
    """Score every candidate page and copy the winner into the level folder.
    A candidate needs: content pass, not rejected, a usable page. Best = at
    least CAND_MIN_CELLS closed cells and no plain cell over CAND_MAX_PLAIN,
    then the most cells (capped), the best line support."""
    cands = _cand_dirs(d)
    if not cands:
        return
    rows = []
    for c in cands:
        page_p = c / "_qwen_lineart.png"
        if not page_p.exists() or c.name in (p.get("reject") or []):
            continue
        src_p = c / "_gen.png" if (c / "_gen.png").exists() else _orig(d)
        if c.name.startswith("s") and not _json(c / "_content.json").get("pass"):
            continue
        sc = _json(c / "_score.json")
        if not sc or force:
            sc = hcc.quick_score(cv2.imread(str(src_p)), cv2.imread(str(page_p), cv2.IMREAD_GRAYSCALE))
            (c / "_score.json").write_text(json.dumps(sc, indent=1), encoding="utf-8")
        ok = sc.get("ok_page") and sc["cells"] >= CAND_MIN_CELLS and sc["largest_plain"] <= CAND_MAX_PLAIN
        value = (1 if ok else 0, min(sc["cells"], 420) / 420.0 - 2.0 * max(0.0, sc["largest_plain"] - CAND_MAX_PLAIN)
                 + 0.5 * sc.get("support", 0.0))
        rows.append((value, c, sc))
    if not rows:
        raise RuntimeError("no usable candidate (content / page)")
    pin = p.get("cand")
    best = next((r for r in rows if r[1].name == pin), None) if pin else None
    best = best or max(rows, key=lambda r: r[0])
    _v, c, sc = best
    pick_p = d / "_cands" / "_pick.json"
    prev = _json(pick_p).get("picked")
    summary = {"picked": c.name, "score": sc,
               "all": {r[1].name: {k_: r[2].get(k_) for k_ in ("cells", "largest_plain", "support", "dropped_segments")}
                       for r in rows}}
    pick_p.write_text(json.dumps(summary, indent=1), encoding="utf-8")
    if prev == c.name and (d / "_qwen_lineart.png").exists() and not force:
        return
    changed_picture = (c / "_gen.png").exists()
    if changed_picture:
        for f in ("_gen.png", "_gen.json", "_content.json"):
            if (c / f).exists():
                (d / f).write_bytes((c / f).read_bytes())
        for f in DOWNSTREAM:
            (d / f).unlink(missing_ok=True)
    (d / "_qwen_lineart.png").write_bytes((c / "_qwen_lineart.png").read_bytes())
    (d / "asset.json").unlink(missing_ok=True)
    print(f"  [{p['nn']:02d}] picked {c.name}: {sc['cells']} cells, plain {sc['largest_plain']:.0%}, "
          f"support {sc.get('support', 0):.2f}" + ("" if sc["cells"] >= CAND_MIN_CELLS and
                                                   sc["largest_plain"] <= CAND_MAX_PLAIN else "  (below the bar)"),
          flush=True)


def st_content(p: dict, d: Path, force: bool) -> None:
    """Hard content gate, local VLM, conservative: any flag fails the level."""
    dest = d / "_content.json"
    if dest.exists() and not force:
        return
    t0 = time.time()
    keys = ("youthful_face", "school_or_uniform", "nudity", "logo_or_brand", "known_character")
    got = _ask_vlm(_orig(d), CONTENT_PROMPT)
    if got:
        try:
            age = int(float(got.get("apparent_age", 0)))
        except Exception:
            age = 0
        got["youthful_face"] = bool(got.get("could_be_minor", True)) or age < MIN_APPARENT_AGE
    flags = {k_: bool(got.get(k_, True)) for k_ in keys} if got else {k_: True for k_ in keys}
    # second look: a broad checklist over-flags (a vampire costume -> "known
    # character", a skirt slit -> "nudity"); each flag is asked again as one
    # narrow question and stays only when confirmed. The age flag is kept as is.
    confirm = {}
    if got:
        for key_, (prompt_, field_) in CONFIRM.items():
            if not flags.get(key_):
                continue
            ans = _ask_vlm(_orig(d), prompt_)
            val = ans.get(field_)
            if field_ == "character":
                hit = bool(val) and str(val).strip().lower() not in ("none", "no", "n/a", "unknown", "")
                if hit:                             # a name alone is not enough: same narrow check as below
                    chk = _ask_vlm(_orig(d), LOOKALIKE_CONFIRM.format(name=val))
                    try:
                        recog = float(chk.get("instant_recognition", 10))
                    except Exception:
                        recog = 10.0
                    hit = (not chk) or bool(chk.get("copies")) or recog > LOOKALIKE_MAX_RECOGNITION
                    ans = {**ans, "check": chk}
            else:
                hit = bool(val) if ans else True
                what = str(ans.get("what", "")).lower()
                if hit and key_ == "nudity" and what and any(w in what for w in NOT_NUDITY) and not any(
                        w in what for w in ("nipple", "bare breast", "buttock", "genital", "topless", "covered only")):
                    hit = False                        # the model named one of the things the question excludes
            confirm[key_] = {"answer": ans, "confirmed": hit}
            flags[key_] = hit
    # look-alike: always asked; a named character or resemblance wording anywhere fails the picture
    lookalike = {}
    if got:
        ans = _ask_vlm(_orig(d), LOOKALIKE_PROMPT)
        name = str(ans.get("resembles", "")).strip().lower() if ans else "unanswered"
        named = name not in ("none", "no", "n/a", "unknown", "nobody", "")
        texts = [str(got.get("reason", ""))] + [json.dumps(c.get("answer", {})) for c in confirm.values()]
        worded = [w for w in RESEMBLE_WORDS if any(w in t.lower() for t in texts)]
        check = {}
        hit = False
        if named:                                   # narrow second question decides
            check = _ask_vlm(_orig(d), LOOKALIKE_CONFIRM.format(name=ans.get("resembles")))
            try:
                recog = float(check.get("instant_recognition", 10))
            except Exception:
                recog = 10.0
            hit = (not check) or bool(check.get("copies")) or recog > LOOKALIKE_MAX_RECOGNITION
        lookalike = {"answer": ans, "named": named, "resemblance_words": worded, "confirm": check, "flag": hit}
        if hit:
            flags["known_character"] = True
    ok = bool(got) and not any(flags.values())
    sec = time.time() - t0
    dest.write_text(json.dumps({"model": kc.OLLAMA_MODEL, "flags": flags, "lookalike": lookalike,
                                "apparent_age": got.get("apparent_age"),
                                "could_be_minor": got.get("could_be_minor"), "reason": str(got.get("reason", ""))[:300]
                                if got else "no answer from the local VLM", "first_pass": {k_: bool(got.get(k_, True))
                                                                                          for k_ in keys} if got else {},
                                "confirm": confirm, "pass": ok, "seconds": round(sec, 1)},
                               indent=1), encoding="utf-8")
    _put_time(d, "content", sec)
    print(f"  [{p['nn']:02d}] content {'ok' if ok else 'FLAGGED ' + ','.join(k_ for k_, v in flags.items() if v)}",
          flush=True)


def _ask_vlm(image: Path, prompt: str, timeout: int = 180) -> dict:
    """One JSON answer from the local Ollama vision model ({} on failure)."""
    import base64
    if not kc.ollama_ready():
        return {}
    im = cv2.imread(str(image))
    if im is None:
        return {}
    s = 1024 / float(max(im.shape[:2]))
    if s < 1:
        im = cv2.resize(im, None, fx=s, fy=s, interpolation=cv2.INTER_AREA)
    ok, buf = cv2.imencode(".jpg", im, [cv2.IMWRITE_JPEG_QUALITY, 88])
    body = {"model": kc.OLLAMA_MODEL, "stream": False, "format": "json", "keep_alive": "5m",
            "options": {"temperature": 0.0, "num_predict": 300},
            "messages": [{"role": "user", "content": prompt, "images": [base64.b64encode(buf.tobytes()).decode()]}]}
    try:
        req = urllib.request.Request(kc.OLLAMA_URL + "/api/chat", data=json.dumps(body).encode(),
                                     headers={"Content-Type": "application/json"})
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            text = (json.loads(resp.read().decode("utf-8")).get("message") or {}).get("content") or ""
        obj = json.loads(text)
        return obj if isinstance(obj, dict) else {}
    except Exception as e:
        print(f"  vlm answer failed: {e}")
        return {}


def st_objects(p: dict, d: Path, force: bool) -> None:
    dest = d / "_objects.json"
    if dest.exists() and not force:
        return
    t0 = time.time()
    found = kc.discover_concepts(_orig(d), prompt=hc.DISCOVER_PROMPT_HOT)
    sec = time.time() - t0
    dest.write_text(json.dumps({"model": kc.OLLAMA_MODEL, "things": found, "seconds": round(sec, 1)},
                               indent=1), encoding="utf-8")
    _put_time(d, "objects", sec)
    print(f"  [{p['nn']:02d}] objects {sec:.0f}s: {', '.join(found[:24])}", flush=True)


def concepts_for(d: Path) -> list[str]:
    try:
        found = json.loads((d / "_objects.json").read_text(encoding="utf-8")).get("things") or []
    except Exception:
        found = []
    # SAM gets the core body words + the vision model's list (fixed list when
    # the model failed), plus a few generic backdrops
    base = found if found else [c for c in hc.CONCEPTS_HOT if c not in hc.CONCEPTS_CORE]
    parts = SKIN_PART_CONCEPTS if BUILDER == "cells" else []    # one region per bare skin area
    return list(dict.fromkeys(hc.CONCEPTS_CORE + parts + base + ["background", "sky", "wall", "floor"]))[:48]


def st_sam(p: dict, d: Path, force: bool) -> None:
    src = d / "00_source.jpg"
    if not src.exists() or force:
        wait_comfy_idle()
        t0 = time.time()
        hc.upscale(_orig(d), src)
        _put_time(d, "upscale", time.time() - t0)
    mp = d / "_masks.npz"
    if not mp.exists() or force:
        wait_comfy_idle()
        t0 = time.time()
        masks = kc.segment(_orig(d), concepts_for(d))
        kc.save_masks(mp, masks)
        _put_time(d, "sam", time.time() - t0)


def st_face(p: dict, d: Path, force: bool) -> None:
    """SAM again on a zoomed face crop: eyes, brows, upper / lower lip,
    teeth, nose (the nose is folded into the face skin, its zone only steers
    the detail strokes)."""
    fp = d / "_face_masks.npz"
    mark = d / "_face.json"
    try:
        done = json.loads(mark.read_text(encoding="utf-8")).get("version") == FACE_VERSION
    except Exception:
        done = False
    if fp.exists() and done and not force:
        return
    wait_comfy_idle()
    t0 = time.time()
    parts = hc.face_part_masks(cv2.imread(str(d / "00_source.jpg")), kc.load_masks(d / "_masks.npz"), d,
                               concepts=FACE_CONCEPTS)
    kc.save_masks(fp, parts)
    sec = time.time() - t0
    mark.write_text(json.dumps({"version": FACE_VERSION, "concepts": FACE_CONCEPTS,
                                "found": sorted({n for n, _m, _s in parts})}), encoding="utf-8")
    _put_time(d, "sam_face", sec)
    print(f"  [{p['nn']:02d}] face crop {sec:.0f}s: {', '.join(sorted({n for n, _m, _s in parts})) or 'no face'}",
          flush=True)


def masks_of(d: Path) -> list:
    """Whole-picture SAM masks with the face-crop parts swapped in."""
    masks = kc.load_masks(d / "_masks.npz")
    fp = d / "_face_masks.npz"
    if fp.exists():
        masks = hc.merge_face_parts(masks, kc.load_masks(fp))
    return masks


def st_lines(p: dict, d: Path, force: bool) -> None:
    if (d / "_line_skel.png").exists() and not force:
        return
    t0 = time.time()
    img = cv2.imread(str(d / "00_source.jpg"))
    masks = masks_of(d)
    sk, prob, info = hc.line_layer(img, masks)
    cv2.imwrite(str(d / "_line_skel.png"), sk.astype(np.uint8) * 255)
    cv2.imwrite(str(d / "_line_prob.png"), (prob * 255).astype(np.uint8))
    (d / "_lines.json").write_text(json.dumps(info, indent=1), encoding="utf-8")
    _put_time(d, "lines", time.time() - t0)
    print(f"  [{p['nn']:02d}] lines {time.time() - t0:.1f}s skeleton {info['skeleton_px']} px, "
          f"{info['gaps_linked']} gaps bridged, face={'yes' if info.get('face_box') else 'no'}", flush=True)


def st_build(p: dict, d: Path, force: bool) -> dict:
    t0 = time.time()
    img = cv2.imread(str(d / "00_source.jpg"))
    masks = kc.load_masks(d / "_masks.npz")
    fp = d / "_face_masks.npz"
    parts = kc.load_masks(fp) if fp.exists() else []
    sk = cv2.imread(str(d / "_line_skel.png"), cv2.IMREAD_GRAYSCALE) > 127
    prob = cv2.imread(str(d / "_line_prob.png"), cv2.IMREAD_GRAYSCALE)
    res = hr.build(img, masks, parts, skel=sk, prob=prob)
    t_build = time.time() - t0
    t1 = time.time()
    try:
        objects = json.loads((d / "_objects.json").read_text(encoding="utf-8"))
    except Exception:
        objects = {}
    orig = cv2.imread(str(_orig(d)))
    try:
        osize = json.loads((d / "_fetch.json").read_text(encoding="utf-8"))["original_size"]
    except Exception:
        osize = [int(orig.shape[1]), int(orig.shape[0])] if orig is not None else None
    meta = {"flow": "hot_cbn", "builder": "hot_cbn_regions (region-first)", "level": p["folder"],
            "collection": p["collection"], "image": p["n"],
            "category": p.get("category", ""), "source_url": p["url"], "original_size": osize,
            "content_check": _json(d / "_content.json"),
            "upscale": f"{hc.UPSCALE_MODEL} -> lanczos x{hc.UPSCALE_FACTOR}",
            "object_list": {"model": objects.get("model"), "things": objects.get("things")},
            "line_model": "MTEED (AnyLine) " + hc.ANYLINE_LICENSE}
    data = hc.write_asset(img, res, d, meta, reveal=False, source_name="00_source.jpg", extras=True)
    t_write = time.time() - t1
    _put_time(d, "build", t_build)
    _put_time(d, "write", t_write)
    times = _times(d)
    times["total"] = round(sum(v for k, v in times.items() if k != "total"), 1)
    data["seconds_per_stage"] = times
    data["metrics"]["seconds_per_stage"] = times
    (d / "asset.json").write_text(json.dumps(data, indent=1), encoding="utf-8")
    m = res["metrics"]
    print(f"  [{p['nn']:02d}] build {t_build:.1f}s + write {t_write:.1f}s -> {m['regions']} regions, "
          f"{m['colors']} colours, largest {m['largest_region_share']:.0%}, smallest {m['smallest_region_px']} px "
          f"-> {m['verdict'].upper()} {'; '.join(m['fails'])}", flush=True)
    return data


def st_build_cells(p: dict, d: Path, force: bool) -> dict:
    """Round 3: regions = the closed cells of the Qwen page (hot_cbn_cells)."""
    t0 = time.time()
    img = cv2.imread(str(d / "00_source.jpg"))
    masks = kc.load_masks(d / "_masks.npz")
    fp = d / "_face_masks.npz"
    parts = kc.load_masks(fp) if fp.exists() else []
    page = cv2.imread(str(d / "_qwen_lineart.png"), cv2.IMREAD_GRAYSCALE)
    if page is None:
        raise RuntimeError("no Qwen line page (stage qwen)")
    res = hcc.build(img, page, masks, parts)
    t_build = time.time() - t0
    t1 = time.time()
    objects = _json(d / "_objects.json")
    gen = _json(d / "_gen.json")
    meta = {"flow": "hot_cbn", "builder": "hot_cbn_cells (Qwen page = the line layer, round 4)", "level": p["folder"],
            "theme": p.get("theme", ""), "category": p.get("category", ""),
            "source": {"model": gen.get("model"), "prompt": gen.get("prompt"), "seed": gen.get("seed"),
                       "size": gen.get("size")} if gen else {"url": p.get("url")},
            "content_check": _json(d / "_content.json"),
            "upscale": f"{hc.UPSCALE_MODEL} -> lanczos x{hc.UPSCALE_FACTOR}",
            "object_list": {"model": objects.get("model"), "things": objects.get("things")},
            "line_model": "Qwen Image Edit 2511 (turbo) colouring page, cbn_align registered"}
    meta["candidates"] = _json(d / "_cands" / "_pick.json") or None
    data = hc.write_asset(img, res, d, meta, reveal=False, source_name="00_source.jpg", extras=True)
    hcc.debug_regions(res["labels"], res, d / "_debug_regions.jpg")
    hcc.debug_lines(img, res, d / "_debug_lines.jpg")
    t_write = time.time() - t1
    _put_time(d, "build", t_build)
    _put_time(d, "write", t_write)
    times = _times(d)
    times["total"] = round(sum(v for k, v in times.items() if k != "total"), 1)
    data["seconds_per_stage"] = times
    data["metrics"]["seconds_per_stage"] = times
    (d / "asset.json").write_text(json.dumps(data, indent=1), encoding="utf-8")
    m = res["metrics"]
    print(f"  [{p['nn']:02d}] build {t_build:.1f}s + write {t_write:.1f}s -> {m['regions']} regions, "
          f"{m['colors']} colours, largest {m['largest_region_share']:.0%}, hair {m['hair_locks']} locks "
          f"-> {m['verdict'].upper()} {'; '.join(m['fails'])}", flush=True)
    return data


# ------------------------------------------------------------------ report
def _thumb(src: Path, dest: Path, h: int = THUMB_H) -> str:
    im = cv2.imread(str(src))
    if im is None:
        return ""
    H, W = im.shape[:2]
    if H > h:
        im = cv2.resize(im, (int(round(W * h / H)), h), interpolation=cv2.INTER_AREA)
    dest.parent.mkdir(parents=True, exist_ok=True)
    cv2.imwrite(str(dest), im, [cv2.IMWRITE_WEBP_QUALITY, 88])
    return dest.name


def write_report(picks: list[dict], out: Path, reference: Path | None, total_sec: float | None) -> Path:
    """index.html: reference on top, then one card per level - numbered page
    beside the finished art, stats, and the three checks (auto structure,
    content gate, look review). A level passes only when all three pass."""
    thumbs = out / "thumbs"
    thumbs.mkdir(exist_ok=True)
    ref_name = _thumb(reference, thumbs / "reference_02_lineart_numbered.webp") if reference and reference.exists() else ""
    cards, rows, n_pass = [], [], 0
    tot = {"regions": [], "colors": [], "total": []}
    for p in picks:
        d = out / p["folder"]
        a = _json(d / "asset.json")
        if not a:
            cards.append(f'<article class="card fail"><h2>{html.escape(p["folder"])}</h2><p>not built</p></article>')
            continue
        m = a["metrics"]
        t = a.get("seconds_per_stage") or {}
        content = _json(d / "_content.json")
        review = _json(d / "_review.json")
        auto_ok = m.get("verdict") == "pass"
        content_ok = bool(content.get("pass"))
        look_ok = review.get("verdict") == "pass"
        ok = auto_ok and content_ok and look_ok
        n_pass += ok
        tot["regions"].append(m["regions"])
        tot["colors"].append(m["colors"])
        tot["total"].append(t.get("total", 0))
        num = _thumb(d / "04_numbered.png", thumbs / f"{p['folder']}_numbered.webp")
        src = _thumb(d / "00_source.jpg", thumbs / f"{p['folder']}_source.webp")
        fp = m.get("face_parts") or {}
        fails = "".join(f"<li>auto: {html.escape(f)}</li>" for f in m.get("fails") or [])
        if not content_ok:
            flagged = ", ".join(k for k, v in (content.get("flags") or {}).items() if v) or "not checked"
            fails += f"<li>content: {html.escape(flagged)} - {html.escape(content.get('reason', ''))}</li>"
        notes = review.get("notes") or ""
        stage = " · ".join(f"{k} {v:g}s" for k, v in t.items() if k != "total")
        det = m.get("detail") or {}
        chk = lambda b: '<b class="ok">pass</b>' if b else '<b class="bad">fail</b>'  # noqa: E731
        cards.append(f"""
<article class="card {'pass' if ok else 'fail'}">
  <header><h2>{p['nn']:02d} · {html.escape(p['collection'])} #{p['n']}</h2>
  <span class="cat">{html.escape(p.get('category', ''))}</span>
  <span class="badge">{'PASS' if ok else 'FAIL'}</span></header>
  <div class="pair">
    <figure><img loading="lazy" src="thumbs/{num}" alt="numbered page"><figcaption>04_numbered (start state)</figcaption></figure>
    <figure><img loading="lazy" src="thumbs/{src}" alt="finished art"><figcaption>00_source (finished level)</figcaption></figure>
  </div>
  <p class="checks">auto {chk(auto_ok)} · content {chk(content_ok)} · look {chk(look_ok)}</p>
  {f'<p class="notes">{html.escape(notes)}</p>' if notes else ''}
  <dl>
    <dt>regions</dt><dd>{m['regions']} <small>(figure {m.get('figure_regions', 0)}, hair locks {m.get('hair_locks', 0)}, background {m.get('background_regions', 0)})</small></dd>
    <dt>colours</dt><dd>{m['colors']}</dd>
    <dt>largest region</dt><dd>{m['largest_region_share']:.1%}</dd>
    <dt>smallest / narrowest</dt><dd>{m['smallest_region_px']} px · {m['narrowest_region_px']} px wide <small>(below class minimum: {m.get('regions_below_class_min', 0)})</small></dd>
    <dt>face</dt><dd>skin {m.get('face_skin_regions', 0)} region · eyes {fp.get('eyes', 0)} · brows {fp.get('eyebrows', 0)} · lips {fp.get('upper_lip', 0)}+{fp.get('lower_lip', 0)} · stray {m.get('face_fragments', 0)}</dd>
    <dt>structure</dt><dd>thin bands {m.get('bands', 0)} · most regions in one thing {m.get('max_regions_per_thing', 0)} ({html.escape(str(m.get('max_regions_thing', '')))}) · tiny figure regions {m.get('figure_small_share', 0):.0%}</dd>
    <dt>detail strokes</dt><dd>{det.get('kept', 0)} kept of {det.get('chains_in', 0)} skeleton chains</dd>
    <dt>numbers</dt><dd>{(m.get('number_em_px') or {}).get('min', 0)}-{(m.get('number_em_px') or {}).get('max', 0)} px</dd>
    <dt>size</dt><dd>{a['width']}×{a['height']}</dd>
    <dt>time</dt><dd>{t.get('total', 0):g}s <small>({html.escape(stage)})</small></dd>
  </dl>
  {f'<ul class="fails">{fails}</ul>' if fails else ''}
  <p class="files"><a href="{p['folder']}/04_numbered.png">numbered</a> · <a href="{p['folder']}/05_lineart.png">lineart</a> ·
  <a href="{p['folder']}/02_regions.png">regions</a> · <a href="{p['folder']}/03_preview.png">preview</a> ·
  <a href="{p['folder']}/01_segments.png">SAM</a> · <a href="{p['folder']}/palette.json">palette</a> · <a href="{p['folder']}/asset.json">asset.json</a></p>
</article>""")
        rows.append(f"<tr class=\"{'pass' if ok else 'fail'}\"><td>{p['nn']:02d}</td><td>{html.escape(p['folder'])}</td>"
                    f"<td>{m['regions']}</td><td>{m['colors']}</td><td>{m['largest_region_share']:.1%}</td>"
                    f"<td>{'ok' if auto_ok else 'x'}/{'ok' if content_ok else 'x'}/{'ok' if look_ok else 'x'}</td>"
                    f"<td>{t.get('total', 0):g}s</td><td>{'PASS' if ok else 'FAIL'}</td></tr>")
    summary = (f"{n_pass}/{len(picks)} pass · regions {min(tot['regions'] or [0])}-{max(tot['regions'] or [0])} · "
               f"colours {min(tot['colors'] or [0])}-{max(tot['colors'] or [0])} · "
               f"mean {np.mean(tot['total'] or [0]):.0f}s per level, {sum(tot['total']) / 60:.1f} min for all"
               + (f" · batch wall time {total_sec / 60:.1f} min" if total_sec else ""))
    page = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Hot CBN test levels</title>
<style>
:root {{ --bg:#f4f2f0; --card:#fff; --ink:#221f1f; --muted:#6c6464; --line:#e3dedb; --ok:#1d7a46; --bad:#b3261e; }}
@media (prefers-color-scheme: dark) {{ :root {{ --bg:#171515; --card:#221f1f; --ink:#efeae7; --muted:#a69d99; --line:#353030; --ok:#5cc98a; --bad:#ff8a80; }} }}
* {{ box-sizing:border-box; }}
body {{ margin:0; background:var(--bg); color:var(--ink); font:15px/1.45 system-ui,-apple-system,Segoe UI,Roboto,sans-serif; }}
main {{ max-width:1500px; margin:0 auto; padding:24px 16px 64px; }}
h1 {{ font-size:22px; margin:0 0 4px; }} .sub {{ color:var(--muted); margin:0 0 20px; }}
.ref {{ display:flex; gap:20px; align-items:flex-start; background:var(--card); border:1px solid var(--line); border-radius:12px; padding:16px; margin-bottom:24px; flex-wrap:wrap; }}
.ref img {{ max-height:520px; max-width:100%; border-radius:8px; border:1px solid var(--line); }}
.ref div {{ flex:1; min-width:260px; overflow-x:auto; }}
table {{ border-collapse:collapse; width:100%; font-size:13px; }} td,th {{ padding:4px 8px; border-bottom:1px solid var(--line); text-align:left; }}
tr.fail td:last-child {{ color:var(--bad); font-weight:600; }} tr.pass td:last-child {{ color:var(--ok); font-weight:600; }}
.grid {{ display:grid; grid-template-columns:repeat(auto-fill,minmax(min(100%,640px),1fr)); gap:20px; }}
.card {{ background:var(--card); border:1px solid var(--line); border-radius:12px; padding:14px; }}
.card header {{ display:flex; gap:10px; align-items:center; margin-bottom:10px; flex-wrap:wrap; }}
.card h2 {{ font-size:16px; margin:0; }} .cat {{ color:var(--muted); font-size:13px; }}
.badge {{ margin-left:auto; font-weight:700; font-size:12px; padding:3px 10px; border-radius:99px; color:#fff; }}
.pass .badge {{ background:var(--ok); }} .fail .badge {{ background:var(--bad); }}
.ok {{ color:var(--ok); }} .bad {{ color:var(--bad); }} .checks {{ margin:8px 0 0; font-size:13px; }}
.notes {{ margin:4px 0 0; font-size:13px; color:var(--muted); }}
.pair {{ display:grid; grid-template-columns:1fr 1fr; gap:8px; }}
figure {{ margin:0; }} figure img {{ width:100%; height:auto; max-height:720px; object-fit:contain; border-radius:6px; border:1px solid var(--line); background:#fff; }}
figcaption {{ font-size:12px; color:var(--muted); margin-top:2px; }}
dl {{ display:grid; grid-template-columns:auto 1fr; gap:2px 12px; margin:10px 0 0; font-size:13px; }}
dt {{ color:var(--muted); }} dd {{ margin:0; }}
.fails {{ color:var(--bad); font-size:13px; margin:8px 0 0; padding-left:18px; }}
.files {{ font-size:12px; color:var(--muted); margin:8px 0 0; }} a {{ color:inherit; }}
</style></head><body><main>
<h1>Hot CBN — 20 local test levels (round 2)</h1>
<p class="sub">{html.escape(summary)}. Pipeline, all local: content gate + object list (Ollama {html.escape(kc.OLLAMA_MODEL)}) →
ComfyUI 4x-UltraSharp ×2 + SAM 3.1 (+ zoomed face crop: eyes, brows, upper / lower lip, teeth, nose) → MTEED (AnyLine)
line probability + skeleton → region-first build (hot_cbn_regions): one region per face part, the face skin one region,
hair in 3–8 flow locks, garments in colour + fold panels, lace / sheer fabric as a few panels, backdrop ≤ {hr.BG_MAX} calm zones,
smooth fixed-weight pens, grey flow / fold detail strokes → per-object palette. A level passes only when the automatic
structure check, the content gate and the look review all pass. Auto bar: {hr.REGIONS_OK[0]}–{hr.REGIONS_OK[1]} regions,
{hr.COLORS_OK[0]}–{hr.COLORS_OK[1]} colours, largest &lt; {hr.LARGEST_OK:.0%}, every region at its class tap size
(figure ≥ {hr.AMIN[hr.C_GARM]} px / {hr.WMIN[hr.C_GARM]} px wide at 1440), face skin = 1 region, no stray face pieces,
upper + lower lip, ≤ {hr.BG_MAX + 4} background regions, ≤ 1 thin band, ≤ 40 regions per thing, ≤ 22% tiny figure regions.</p>
<section class="ref">{f'<img src="thumbs/{ref_name}" alt="reference app page">' if ref_name else ''}
<div><h2 style="font-size:16px;margin:0 0 8px">Reference: 02_lineart_numbered_0pct (target look)</h2>
<table><thead><tr><th>#</th><th>level</th><th>regions</th><th>colours</th><th>largest</th><th>auto/content/look</th><th>time</th><th>verdict</th></tr></thead>
<tbody>{''.join(rows)}</tbody></table></div></section>
<div class="grid">{''.join(cards)}</div>
</main></body></html>"""
    dest = out / "index.html"
    dest.write_text(page, encoding="utf-8")
    return dest


def _cand_line(d: Path) -> str:
    pk = _json(d / "_cands" / "_pick.json")
    if not pk:
        return "picture and page kept from round 3"
    rows = pk.get("all") or {}
    sc = pk.get("score") or {}
    return (f"picked {pk.get('picked')} of {len(rows)} candidates: {sc.get('cells', 0)} tappable cells, "
            f"biggest plain cell {sc.get('largest_plain', 0):.0%}, source supports {sc.get('support', 0):.0%} of the strokes")


def write_report_cells(picks: list[dict], out: Path, reference: Path | None, total_sec: float | None) -> Path:
    """Round 3 index.html: the reference page on top, then per level the
    numbered start page beside the finished picture (720 px thumbs), the
    automatic check's PASS / FAIL and its numbers."""
    thumbs = out / "thumbs"
    thumbs.mkdir(exist_ok=True)
    ref_name = _thumb(reference, thumbs / "reference_02_lineart_numbered.webp") if reference and reference.exists() else ""
    cards, rows, n_pass = [], [], 0
    tot = {"regions": [], "colors": [], "total": []}
    for p in picks:
        d = out / p["folder"]
        a = _json(d / "asset.json")
        if not a:
            cards.append(f'<article class="card fail"><h2>{html.escape(p["folder"])}</h2><p>not built</p></article>')
            rows.append(f"<tr class=\"fail\"><td>{p['nn']:02d}</td><td>{html.escape(p.get('theme', ''))}</td>"
                        f"<td colspan=\"4\">not built</td><td>FAIL</td></tr>")
            continue
        m = a["metrics"]
        t = a.get("seconds_per_stage") or {}
        content = _json(d / "_content.json")
        ok = m.get("verdict") == "pass"
        n_pass += ok
        tot["regions"].append(m["regions"])
        tot["colors"].append(m["colors"])
        tot["total"].append(t.get("total", 0))
        num = _thumb(d / "04_numbered.png", thumbs / f"{p['folder']}_numbered.webp")
        src = _thumb(d / "00_source.jpg", thumbs / f"{p['folder']}_source.webp")
        fp = m.get("face_parts") or {}
        fails = "".join(f"<li>{html.escape(f)}</li>" for f in m.get("fails") or [])
        flagged = ", ".join(k for k, v in (content.get("flags") or {}).items() if v)
        cgate = ("local VLM gate: clear" if content.get("pass") else
                 f"local VLM gate: {html.escape(flagged or 'not checked')} (age guess {content.get('apparent_age')})")
        stage = " · ".join(f"{k} {v:g}s" for k, v in t.items() if k != "total")
        hair = m.get("hair") or {}
        mg = m.get("merges") or {}
        cards.append(f"""
<article class="card {'pass' if ok else 'fail'}">
  <header><h2>{p['nn']:02d} · {html.escape(p.get('theme', p['folder']))}</h2>
  <span class="cat">{html.escape(p.get('category', ''))}</span>
  <span class="badge">{'PASS' if ok else 'FAIL'}</span></header>
  <div class="pair">
    <figure><img loading="lazy" src="thumbs/{num}" alt="numbered page"><figcaption>04_numbered (start state)</figcaption></figure>
    <figure><img loading="lazy" src="thumbs/{src}" alt="finished art"><figcaption>00_source (finished level)</figcaption></figure>
  </div>
  <dl>
    <dt>regions</dt><dd>{m['regions']} <small>(figure {m.get('figure_regions', 0)}, background {m.get('background_regions', 0)}, props {m.get('object_regions', 0)})</small></dd>
    <dt>colours</dt><dd>{m['colors']}</dd>
    <dt>largest region</dt><dd>{m['largest_region_share']:.1%}</dd>
    <dt>smallest / narrowest</dt><dd>{m['smallest_region_px']} px · {m['narrowest_region_px']} px wide <small>(below class tap size: {m.get('regions_below_class_min', 0)})</small></dd>
    <dt>face</dt><dd>skin {m.get('face_skin_regions', 0)} · eyes {fp.get('eyes', 0)} · brows {fp.get('eyebrows', 0)} · lips {fp.get('lips', 0)}</dd>
    <dt>hair</dt><dd>{m.get('hair_locks', 0)} locks <small>(target {hair.get('target', 0)}, hair {hair.get('hair_area_share', 0):.1%} of the page)</small></dd>
    <dt>rules</dt><dd>skin areas split {m.get('split_skin_pairs', 0)} · same-thing islands {m.get('same_thing_islands', 0)} · borders off a drawn line {m.get('border_unlined_share', 0):.1%} (longest gap {m.get('longest_border_gap_px', 0):g} px, closed only in the ids map)</dd>
    <dt>lines</dt><dd>Qwen strokes the source supports {(mg.get('verify') or {}).get('support', 0):.0%} · invented background strokes dropped {(mg.get('verify') or {}).get('dropped_segments', 0)} · colour edges drawn in {(mg.get('colour_edges') or {}).get('regions', 0)} regions · open borders on sharp source edges drawn {(mg.get('edge_lines') or {}).get('drawn', 0)} · long hair links drawn {(mg.get('edge_lines') or {}).get('strand_links_drawn', 0)} · long open borders merged {mg.get('open_merged', 0)}</dd>
    <dt>cells</dt><dd>{mg.get('cells', 0)} drawn cells → {m['regions']} regions <small>(biggest backdrop {m.get('largest_background_share', 0):.1%})</small></dd>
    <dt>composition</dt><dd>{html.escape(_cand_line(d))}</dd>
    <dt>content</dt><dd>{cgate}</dd>
    <dt>numbers</dt><dd>{(m.get('number_em_px') or {}).get('min', 0)}-{(m.get('number_em_px') or {}).get('max', 0)} px</dd>
    <dt>size</dt><dd>{a['width']}×{a['height']}</dd>
    <dt>time</dt><dd>{t.get('total', 0):g}s <small>({html.escape(stage)})</small></dd>
  </dl>
  {f'<ul class="fails">{fails}</ul>' if fails else ''}
  <p class="files"><a href="{p['folder']}/04_numbered.png">numbered</a> · <a href="{p['folder']}/05_lineart.png">lineart</a> ·
  <a href="{p['folder']}/02_regions.png">regions</a> · <a href="{p['folder']}/_debug_regions.jpg">regions (colour)</a> · <a href="{p['folder']}/_debug_lines.jpg">line check</a> ·
  <a href="{p['folder']}/03_preview.png">preview</a> · <a href="{p['folder']}/_qwen_lineart.png">Qwen page</a> ·
  <a href="{p['folder']}/01_segments.png">SAM</a> · <a href="{p['folder']}/palette.json">palette</a> · <a href="{p['folder']}/asset.json">asset.json</a></p>
</article>""")
        rows.append(f"<tr class=\"{'pass' if ok else 'fail'}\"><td>{p['nn']:02d}</td><td>{html.escape(p.get('theme', ''))}</td>"
                    f"<td>{m['regions']}</td><td>{m['colors']}</td><td>{m['largest_region_share']:.1%}</td>"
                    f"<td>{t.get('total', 0):g}s</td><td>{'PASS' if ok else 'FAIL'}</td></tr>")
    summary = (f"{n_pass}/{len(picks)} pass the automatic check · regions {min(tot['regions'] or [0])}-{max(tot['regions'] or [0])} · "
               f"colours {min(tot['colors'] or [0])}-{max(tot['colors'] or [0])} · "
               f"mean {np.mean(tot['total'] or [0]):.0f}s per level, {sum(tot['total']) / 60:.1f} min for all"
               + (f" · batch wall time {total_sec / 60:.1f} min" if total_sec else ""))
    page = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Hot CBN round 4</title>
<style>
:root {{ --bg:#f4f2f0; --card:#fff; --ink:#221f1f; --muted:#6c6464; --line:#e3dedb; --ok:#1d7a46; --bad:#b3261e; }}
@media (prefers-color-scheme: dark) {{ :root {{ --bg:#171515; --card:#221f1f; --ink:#efeae7; --muted:#a69d99; --line:#353030; --ok:#5cc98a; --bad:#ff8a80; }} }}
* {{ box-sizing:border-box; }}
body {{ margin:0; background:var(--bg); color:var(--ink); font:15px/1.45 system-ui,-apple-system,Segoe UI,Roboto,sans-serif; }}
main {{ max-width:1500px; margin:0 auto; padding:24px 16px 64px; }}
h1 {{ font-size:22px; margin:0 0 4px; }} .sub {{ color:var(--muted); margin:0 0 20px; }}
.ref {{ display:flex; gap:20px; align-items:flex-start; background:var(--card); border:1px solid var(--line); border-radius:12px; padding:16px; margin-bottom:24px; flex-wrap:wrap; }}
.ref img {{ max-height:720px; max-width:100%; border-radius:8px; border:1px solid var(--line); }}
.ref div {{ flex:1; min-width:260px; overflow-x:auto; }}
table {{ border-collapse:collapse; width:100%; font-size:13px; }} td,th {{ padding:4px 8px; border-bottom:1px solid var(--line); text-align:left; }}
tr.fail td:last-child {{ color:var(--bad); font-weight:600; }} tr.pass td:last-child {{ color:var(--ok); font-weight:600; }}
.grid {{ display:grid; grid-template-columns:repeat(auto-fill,minmax(min(100%,640px),1fr)); gap:20px; }}
.card {{ background:var(--card); border:1px solid var(--line); border-radius:12px; padding:14px; }}
.card header {{ display:flex; gap:10px; align-items:center; margin-bottom:10px; flex-wrap:wrap; }}
.card h2 {{ font-size:16px; margin:0; }} .cat {{ color:var(--muted); font-size:13px; }}
.badge {{ margin-left:auto; font-weight:700; font-size:12px; padding:3px 10px; border-radius:99px; color:#fff; }}
.pass .badge {{ background:var(--ok); }} .fail .badge {{ background:var(--bad); }}
.pair {{ display:grid; grid-template-columns:1fr 1fr; gap:8px; }}
figure {{ margin:0; }} figure img {{ width:100%; height:auto; max-height:720px; object-fit:contain; border-radius:6px; border:1px solid var(--line); background:#fff; }}
figcaption {{ font-size:12px; color:var(--muted); margin-top:2px; }}
dl {{ display:grid; grid-template-columns:auto 1fr; gap:2px 12px; margin:10px 0 0; font-size:13px; }}
dt {{ color:var(--muted); }} dd {{ margin:0; }}
.fails {{ color:var(--bad); font-size:13px; margin:8px 0 0; padding-left:18px; }}
.files {{ font-size:12px; color:var(--muted); margin:8px 0 0; }} a {{ color:inherit; }}
</style></head><body><main>
<h1>Hot CBN — round 4: Qwen's own strokes as the line layer, composition picked from several seeds</h1>
<p class="sub">{html.escape(summary)}. All local: Z-Image Turbo (September cel-shaded illustration template), 3-4 seeds per
theme, each through the content gate (Ollama {html.escape(kc.OLLAMA_MODEL)}: age, uniform, nudity, logo, and a look-alike question
asked every time; resemblance wording in any reason fails the picture) and drawn by Qwen Image Edit 2511; the page with the most
tappable closed cells and no plain sky / wall over {CAND_MAX_PLAIN:.0%} wins → 4x-UltraSharp ×2 → SAM 3.1 (+ zoomed face crop) →
hot_cbn_cells: the registered Qwen page IS the line layer (one black pen, nothing re-stroked); background strokes with no source
edge under them are dropped; strong hue edges Qwen skipped on props / backdrop are drawn as lines; regions are the closed cells
(gap closures only in the hidden ids map); one region per eye / brow, face skin, bare skin area; same-thing islands merged; hair
in {hcc.HAIR_LOCKS[0]}–{hcc.HAIR_LOCKS[1]} strand locks; slivers under {hcc.WMIN[hcc.C_GARM]:g} px wide and pieces under
{hcc.AMIN[hcc.C_GARM]} px (drawn islands under {hcc.ISLAND_TAP:g} px) folded. Automatic check: {hcc.REGIONS[0]}–{hcc.REGIONS[1]} regions,
{hcc.COLORS_OK[0]}–{hcc.COLORS_OK[1]} colours, largest &lt; {hcc.LARGEST_OK:.0%}, no region under its tap size, no split skin area, no
same-thing island, eyes + lips on a visible face, hair locks in range, ≤ 6% of borders off a drawn line and no open stretch over
{hcc.GAP_DIFF + 6:g} px.</p>
<section class="ref">{f'<img src="thumbs/{ref_name}" alt="reference app page">' if ref_name else ''}
<div><h2 style="font-size:16px;margin:0 0 8px">Reference: 02_lineart_numbered_0pct (target look)</h2>
<table><thead><tr><th>#</th><th>theme</th><th>regions</th><th>colours</th><th>largest</th><th>time</th><th>auto</th></tr></thead>
<tbody>{''.join(rows)}</tbody></table></div></section>
<div class="grid">{''.join(cards)}</div>
</main></body></html>"""
    dest = out / "index.html"
    dest.write_text(page, encoding="utf-8")
    return dest


# -------------------------------------------------------------------- main
def main() -> int:
    for s in (sys.stdout, sys.stderr):
        try:
            s.reconfigure(encoding="utf-8", errors="replace")
        except Exception:
            pass
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--picks", type=Path, required=True)
    ap.add_argument("--out", type=Path, required=True)
    ap.add_argument("--stages", default=",".join(STAGES))
    ap.add_argument("--only", default="", help="comma list of level numbers (nn)")
    ap.add_argument("--force", default="", help="comma list of stages to redo even when cached")
    ap.add_argument("--reference", type=Path, help="reference screenshot for the report header")
    ap.add_argument("--builder", choices=("regions", "cells"), default="regions",
                    help="regions = round 2 (MTEED + region-first); cells = round 3 (Qwen page cells)")
    a = ap.parse_args()
    global BUILDER
    BUILDER = a.builder
    picks = json.loads(a.picks.read_text(encoding="utf-8"))
    stages = [s.strip() for s in a.stages.split(",") if s.strip()]
    force = {s.strip() for s in a.force.split(",") if s.strip()}
    only = {int(x) for x in a.only.split(",") if x.strip()}
    todo = [p for p in picks if not only or p["nn"] in only]
    a.out.mkdir(parents=True, exist_ok=True)
    t_all = time.time()
    failed: dict = {}

    def each(stage, fn):
        print(f"== {stage} ({len(todo)} levels)", flush=True)
        for p in todo:
            if p["nn"] in failed:
                continue
            d = a.out / p["folder"]
            d.mkdir(parents=True, exist_ok=True)
            try:
                fn(p, d, stage in force)
            except Exception as e:
                failed[p["nn"]] = f"{stage}: {e}"
                print(f"  [{p['nn']:02d}] {stage} FAILED: {e}", flush=True)

    if "cgen" in stages:
        each("cgen", st_cgen)
    if "ccontent" in stages:
        comfy_free()
        each("ccontent", st_ccontent)
        kc.ollama_unload()
    if "cqwen" in stages:
        each("cqwen", st_cqwen)
    if "cpick" in stages:
        each("cpick", st_cpick)
    if "gen" in stages:
        each("gen", st_gen)
    if "fetch" in stages:
        each("fetch", st_fetch)
    if "content" in stages or "objects" in stages:
        comfy_free()                                   # Ollama gets the VRAM
        if "content" in stages:
            each("content", st_content)
        if "objects" in stages:
            each("objects", st_objects)
        kc.ollama_unload()                             # and gives it back
    if "sam" in stages:
        each("sam", st_sam)
    if "face" in stages:
        each("face", st_face)
    if "qwen" in stages:
        each("qwen", st_qwen)
    if "lines" in stages and BUILDER != "cells":
        each("lines", st_lines)
        hc.release_line_model()
    if "build" in stages:
        each("build", st_build_cells if BUILDER == "cells" else st_build)
    wall = time.time() - t_all
    if "report" in stages:
        ref = a.reference or (a.out.resolve().parent / "_reference" / "02_lineart_numbered_0pct.jpg")
        if BUILDER == "cells":
            dest = write_report_cells(picks, a.out, ref, wall if set(stages) >= {"gen", "sam", "qwen", "build"} else None)
        else:
            dest = write_report(picks, a.out, ref, wall if set(stages) >= {"objects", "sam", "lines", "build"} else None)
        print(f"report -> {dest}")
    (a.out / "_batch_run.json").write_text(json.dumps({"stages": stages, "levels": [p["nn"] for p in todo],
                                                      "failed": failed, "wall_seconds": round(wall, 1)},
                                                     indent=1), encoding="utf-8")
    print(f"done in {wall / 60:.1f} min, failed: {failed or 'none'}")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
