"""Hot CBN — the "reveal" Color-By-Number flow for finished, shaded artwork.

Unlike Kid CBN (one flat colour per region) the END RESULT here is the source
painting itself: the player sees a clean line-art page with numbers, and every
region they colour reveals that patch of the finished picture — shading, hair
strands, highlights and all. Numbers are the region's average colour, so the
palette is large (30-90 entries) like the reference app ("Sexy Coloring").

Everything runs on this machine: Ollama (object list), ComfyUI (x2 upscale,
SAM 3.1 masks), MTEED/AnyLine weights in-process (line drawing), numpy/cv2
(everything else). No cloud model anywhere in the chain.

  1. source    a finished illustration — a pool jpg, or Z-Image in the reference
               "clean semi-realistic illustration" style (--subject). x2 upscale
               (4x-UltraSharp -> lanczos) = the art the player reveals.
  2. things    the local vision model (Ollama) lists what is in the picture,
               SAM 3.1 masks each thing (one queued prompt per concept), then
               once more on a zoomed face crop for eyes / brows / lips / teeth.
  3. lineart   MTEED (the AnyLine edge model) traces the picture's OWN edges
               (pixel aligned, no registration), a second pass at higher detail
               on the face box. Cleanup, numpy/cv2 only (no scikit-image):
               ridge centre lines (Hessian non-maximum suppression: one stroke
               per edge, no doubled flanks) -> hysteresis per zone (face
               loosest, background strictest) on a 1 px bridged ridge band ->
               Zhang-Suen thinning -> spur pruning -> speck removal (longer bar
               on the background) -> endpoint gap bridging -> polyline
               smoothing (Gaussian along every traced stroke, junctions fixed).
  4. regions   cells enclosed by the drawn lines, cut by SAM where two figure
               things share a cell (lips/eyes never leak into skin; the whole
               background is one thing - SAM is ragged on blur). A region
               adjacency graph is merged greedily: below tap size first, long
               thin strips (doubled contours), hair cells into locks, then the
               cheapest merges (similar colour, weak or no line, same thing).
               Big areas whose tone varies are cut along smooth tone borders
               (never the face) until the page has enough regions. Finally
               every region border is traced and smoothed like a drawn stroke
               and the regions are re-read from those borders: what is
               enclosed by dark lines is exactly one region with one number.
               Lines inside a region stay thin grey "detail" strokes (hair
               strands, folds; figure only), borders dark, eyes / brows / lips
               with a finer pen, the figure's silhouette boldest.
  5. palette   per object (face parts, face, hair, skin, clothes ... background
               last) k-means over region mean colours; numbers run object by
               object. 30-90 colours.
  6. write     00_source.(png|jpg) · 02_regions.png (24-bit id) · 04_numbered.png
               (light grey page, dark anti-aliased lines, numbers sized to fit) ·
               05_lineart.png (+ .svg) · palette.json · asset.json · optional
               01_segments, 03_preview, 06_reveal.mp4 (AGB contact sheet).

    python hot_cbn.py --source "<pool>/Generic/615.jpg"
    python hot_cbn.py --subject "woman in a red dress on a balcony" --aspect 9:16
    python hot_cbn_batch.py --picks picks.json --out <dir>      # many, staged
"""
from __future__ import annotations

import argparse
import heapq
import json
import os
import random
import shutil
import subprocess
import sys
import time
import uuid
from pathlib import Path

import cv2
import numpy as np

sys.path.insert(0, str(Path(__file__).resolve().parent))
from kid_cbn import (COMFY_IN, COMFY_ROOT, WORKFLOWS, POOL_ROOT, _converter, _saved_files, comfy_run,  # noqa: E402
                     discover_concepts, segment, _kmeans, _relabel, _delta_e, slugify, _setting,
                     order_masks_by_center, segments_overlay, load_masks, save_masks, BACKDROP_WORDS)
from cbn_align import align_page, pad_for_edit, unpad_page  # noqa: E402

OUT_ROOT = Path(_setting("hot_cbn.root", "HOT_CBN_ROOT",
                         str(POOL_ROOT.parent / "Hot CBN" / "_proto") if str(POOL_ROOT) != "." else ""))
# Five exact ratios, 16-multiples, ~1 MP, long side <= 1280 (x2 -> 2560). 2:3 and
# 1:1 equal Qwen Edit's Kontext canvas; the rest are padded to it (cbn_align).
SIZES = {"9:16": (720, 1280), "2:3": (832, 1248), "1:1": (1024, 1024), "3:2": (1248, 832), "16:9": (1280, 720)}
ASPECT_ALIASES = {"portrait": "2:3", "square": "1:1", "landscape": "3:2"}
# 4x-UltraSharp keeps painted/realistic texture; the anime model flattened skin.
UPSCALE_MODEL = _setting("hot_cbn.upscale_model", "HOT_CBN_UPSCALE_MODEL", "4x-UltraSharp.pth")
UPSCALE_FACTOR = 2               # asset resolution = generation x2 (long side up to 2560)
REVEAL_MAX_SIDE = 1280           # the replay video stays phone-sized

# "bold clean black ink outlines, flat cel shading, minimal gradients, simple
# uncluttered background" - the flatter/cleaner the source, the cleaner the
# line layer and the regions. Same sentence in server/config/cbn_options.json.
STYLE_PROMPT = (
    "{}, clean semi-realistic digital illustration, bold clean black ink outlines, "
    "flat cel shading, minimal gradients, crisp clean edges, glossy highlights, "
    "vivid saturated colors, detailed hair strands, simple uncluttered background, "
    "beautiful adult woman, glamorous, high detail")
LINEART_PROMPT = (
    "Convert this picture into a clean black-and-white line art coloring page. Draw EVERYTHING in "
    "the frame: the person AND the whole background, as crisp uniform black outlines on a pure white "
    "background, every object outlined as closed shapes, no shading, no hatching, no gray, no color, "
    "keep the exact composition, proportions and positions unchanged")
LINEART_NEG = "color, gray, shading, hatching, gradient, blur, photo, texture, noise"

# What SAM is always asked for (the vision model's own list comes first).
CONCEPTS_CORE = ["eyes", "eyebrows", "lips", "teeth", "face", "hair", "skin", "woman"]
CONCEPTS_HOT = ["eyes", "eyebrows", "lips", "teeth", "nose", "earring", "necklace", "bracelet",
                "ring", "hand", "fingers", "face", "hat", "sunglasses", "hair", "shoes", "bag",
                "belt", "arm", "leg", "skin", "bikini", "dress", "top", "skirt", "pants", "jacket",
                "clothing", "flower", "chair", "table", "umbrella", "cup", "car", "window", "door",
                "wall", "tree", "palm tree", "building", "water", "sea", "sand", "grass", "cloud",
                "mountain", "sky"]
DISCOVER_PROMPT_HOT = (
    "Look at the attached picture. It will become a color-by-number page where every separate "
    "area gets its own number, so list the THINGS in it that would be colored as separate areas. "
    "Return ONLY a JSON object {\"things\": [...]} with short lowercase English nouns (1-2 words "
    "each) that an image segmentation model can find: the woman's visible body parts (eyes, "
    "eyebrows, lips, face, hair, arms, legs), every garment and accessory (e.g. \"bikini top\", "
    "\"lace corset\", \"stockings\", \"necklace\", \"earring\", \"belt\"), objects she holds or "
    "sits on, and every background element (e.g. \"umbrella\", \"palm tree\", \"bookshelf\", "
    "\"window\", \"moon\", \"sea\", \"sky\", \"wall\", \"floor\"). Smallest first, largest last, "
    "one entry per kind of thing, at most 30 entries.")

# --- AnyLine / MTEED line layer ---------------------------------------------
# Traces the picture's OWN edges (does not redraw), so it is pixel aligned with
# the source: no cbn_align needed, no doubled SAM contours. Weights: TheMistoAI
# "MistoLine/Anyline/MTEED.pth" (openrail++, attribution - ANYLINE_LICENSE).
ANYLINE_REPO = "TheMistoAI/MistoLine"
ANYLINE_FILE = "MTEED.pth"
ANYLINE_SUBFOLDER = "Anyline"
ANYLINE_LICENSE = "MTEED (Anyline) weights (c) TheMistoAI - openrail++"
DETECT_SHORT = 768              # main pass: short side the detector sees (~ the pool's native 720)
FACE_DETECT_MAX = 1024          # face box pass: crop runs at asset density, short side capped here
# hysteresis (seed, grow) thresholds on the MTEED ridge strength per zone
TH_PERSON = (0.46, 0.26)
TH_FACE = (0.40, 0.21)
TH_BACK = (0.62, 0.40)
# all pixel sizes below are at 720 px short side; multiplied by s = short/720
RIDGE_SIGMA = 0.8               # pre-blur of the probability before the ridge test
CLOSE_R = 1.0                   # ridge bridge: fuses doubled parallel contours, plugs 1 px breaks
SPUR_LEN = 6.0                  # skeleton spurs shorter than this are pruned
MIN_STROKE = 12.0               # isolated strokes shorter than this vanish (speckle)
MIN_STROKE_BACK = 40.0          # ... on the background (simplified)
GAP_LINK = 6.0                  # an open stroke end reaching a line within this is joined to it
SMOOTH_SIGMA = 1.6              # polyline smoothing of every stroke (drawn look, no pixel stairs)
FACE_WORDS = ("face", "head")
PROTECTED_WORDS = {"eyes", "eye", "eyebrows", "eyebrow", "lips", "lip", "mouth", "teeth", "iris", "pupil"}
FACE_PART_CONCEPTS = ["eyes", "eyebrows", "lips", "teeth"]   # re-asked on a zoomed face crop
HAIR_WORDS = {"hair", "ponytail", "braid", "braids", "bangs", "fringe", "curls", "bun"}
# granularity per zone: (min-area multiplier, merge eagerness) - hair locks and
# a simplified background are coarser than skin, clothes and face
ZONE_PERSON, ZONE_HAIR, ZONE_BACK = 0, 1, 2
ZONE_AREA = (1.0, 3.0, 1.6)
ZONE_EAGER = (1.0, 2.5, 3.0)
PERSON_WORDS = {
    "skin", "face", "head", "hair", "body", "torso", "neck", "shoulder", "shoulders", "chest", "arm", "arms",
    "leg", "legs", "hand", "hands", "fingers", "nails", "feet", "foot", "eyes", "eyebrows", "nose",
    "lips", "mouth", "teeth", "ear", "ears", "person", "woman", "girl", "lady", "model", "horns", "tail",
    "dress", "top", "tank top", "crop top", "shirt", "blouse", "skirt", "shorts", "pants", "jeans",
    "jacket", "coat", "clothing", "bikini", "bikini top", "bikini bottom", "swimsuit", "lingerie", "bra",
    "corset", "socks", "stockings", "shoes", "boots", "heels", "gloves", "hat", "sunglasses", "glasses",
    "earring", "earrings", "necklace", "bracelet", "ring", "belt", "bag", "armband", "watch", "scarf",
    "tattoo", "choker", "crown", "tiara", "headpiece", "wings", "gown", "robe", "cape", "veil"}
PERSON_MASK_WORDS = ("woman", "person", "girl", "lady", "model")

# --- regions ----------------------------------------------------------------
AREA_MIN_FRAC = 0.00008         # smallest region (share of picture) - ~9x9 px on a 720 px wide phone
AREA_MIN_FRAC_PROT = 0.000035   # eyes / brows / lips may be smaller
WIDTH_MIN = 4.5                 # narrowest region (inscribed diameter, px at 720 short side)
WIDTH_MIN_PROT = 3.2
REGIONS_TARGET = (210, 440)     # merging stops inside this window
MERGE_COST_T = 15.0             # optional merges cheaper than this always happen
L_WEIGHT_MERGE = 0.75           # lightness counts a bit less than hue (shading)
LINE_COST = 26.0                # cost of erasing a full-strength drawn border
SEG_COST = 22.0                 # cost of merging two different SAM things
SEG_COST_PROT = 90.0            # ... when one of them is an eye / brow / lip
SPLIT_SHARE = 0.05              # regions larger than this are split by colour if they vary
SPLIT_DE = 12.0
SPLIT_MORE = (0.03, 0.02)       # finer split passes while regions < target
SPLIT_SKIN_MULT = 4.0           # bare skin splits only when 4x that big (no wavy cuts on a body)
SKIN_WORDS = {"skin", "body", "woman", "person", "girl", "lady", "model", "torso", "chest", "arm",
              "arms", "leg", "legs", "neck", "shoulder", "shoulders", "hand", "hands", "back", "belly"}
LARGEST_OK = 0.25
SLIVER_W, SLIVER_ELONG = 8.0, 9.0   # long thin strips (doubled contours) merge away
HAIR_MERGE_T, HAIR_LOCK_MAX = 45.0, 0.015   # hair cells merge into locks (cost, max share)

# --- page look --------------------------------------------------------------
PAGE_GREY = (241, 241, 241)     # unpainted region fill (BGR)
INK_BORDER = (34, 30, 30)       # region borders / silhouette
INK_DETAIL = (110, 104, 104)    # strokes inside a region (hair strands, folds)
NUM_INK = (52, 48, 48)
W_SIL, W_BORDER, W_DETAIL = 2.7, 1.45, 0.85   # stroke widths at 720 px short side
W_FINE = 1.0                    # borders of eyes / brows / lips (fine features, finer pen)
NUM_EM_MIN, NUM_EM_MAX_FRAC = 8.5, 0.070      # number em size: min px (x s), max share of width

PALETTE_RANGE = (30, 90)
GOOD_REGIONS = (150, 700)
GOOD_COLORS = (30, 90)
REVEAL_SECONDS, REVEAL_FPS = 6, 24
LINE_THRESHOLD = 150            # a generated (Qwen) page: darker than this is line

MATRIX = [
    ("2:3", "woman with long wavy honey-brown hair in a white halter bikini and a blue sarong, leaning on a wooden cafe table with a cup of coffee, tropical beach and palm trunk behind"),
    ("9:16", "woman with a sleek black bob in a red satin evening dress on a city balcony at night, neon lights behind"),
    ("16:9", "woman with curly auburn hair in a yellow sundress lying on a picnic blanket in a sunflower field"),
    ("1:1", "woman with silver hair and a black leather jacket sitting on a motorcycle in a desert at sunset"),
]


# ------------------------------------------------------------------ comfy
def zimage(subject: str, dest: Path, aspect: str, seed: int | None = None) -> Path:
    w, h = SIZES[aspect]
    wf = json.loads((WORKFLOWS / "Image Z Turbo.json").read_text(encoding="utf-8"))
    seed = seed or random.randint(1, 2 ** 31)
    p = STYLE_PROMPT.format(subject)
    g = _converter()(wf, {"prompt": p, "text": p, "width": w, "height": h, "seed": seed, "noise_seed": seed})
    for n in g.values():
        if n["class_type"].startswith("SaveImage"):
            n["inputs"]["filename_prefix"] = "hot_cbn/gen"
    t0 = time.time()
    shutil.copy(_saved_files(comfy_run(g))[-1], dest)
    print(f"  z-image {w}x{h} {time.time() - t0:.0f}s -> {dest.name}")
    return dest


def upscale(src: Path, dest: Path, factor: int = UPSCALE_FACTOR, model: str = UPSCALE_MODEL) -> Path:
    """ESRGAN x4 then lanczos down to exactly `factor` x the source - the
    picture the player colours and zooms."""
    img = cv2.imread(str(src))
    if img is None:
        raise RuntimeError(f"cannot read {src}")
    H, W = img.shape[:2]
    name = f"hotcbn_up_{uuid.uuid4().hex[:8]}.png"
    COMFY_IN.mkdir(parents=True, exist_ok=True)
    cv2.imwrite(str(COMFY_IN / name), img)
    g = {
        "1": {"class_type": "LoadImage", "inputs": {"image": name}},
        "2": {"class_type": "UpscaleModelLoader", "inputs": {"model_name": model}},
        "3": {"class_type": "ImageUpscaleWithModel", "inputs": {"upscale_model": ["2", 0], "image": ["1", 0]}},
        "4": {"class_type": "ImageScale", "inputs": {"image": ["3", 0], "upscale_method": "lanczos",
                                                     "width": W * factor, "height": H * factor, "crop": "disabled"}},
        "5": {"class_type": "SaveImage", "inputs": {"images": ["4", 0], "filename_prefix": "hot_cbn/up"}},
    }
    t0 = time.time()
    try:
        files = _saved_files(comfy_run(g))
        out = cv2.imread(str(files[-1]))
        for f in files:                       # the copy in ComfyUI/output is not needed
            f.unlink(missing_ok=True)
    finally:
        (COMFY_IN / name).unlink(missing_ok=True)
    if out is None or out.shape[:2] != (H * factor, W * factor):
        raise RuntimeError("upscale returned the wrong size")
    if dest.suffix.lower() in (".jpg", ".jpeg"):
        cv2.imwrite(str(dest), out, [cv2.IMWRITE_JPEG_QUALITY, 95])
    else:
        cv2.imwrite(str(dest), out)
    print(f"  upscale x{factor} {time.time() - t0:.0f}s -> {dest.name} {W * factor}x{H * factor}")
    return dest


def qwen_lineart(src: Path, dest: Path, seed: int | None = None) -> Path:
    """Qwen Edit line-art page for `src`, written to `dest` at the source's own
    size (padded to an exact Kontext ratio, cropped back; build() registers it
    with cbn_align). Kept selectable; AnyLine is the default."""
    wf = json.loads((WORKFLOWS / "Image Qwen Image.json").read_text(encoding="utf-8"))
    seed = seed or random.randint(1, 2 ** 31)
    g = _converter()(wf, {"positive_prompt": LINEART_PROMPT, "prompt": LINEART_PROMPT,
                          "negative_prompt": LINEART_NEG, "enable_turbo_mode": True,
                          "seed": seed, "noise_seed": seed})
    img = cv2.imread(str(src))
    if img is None:
        raise RuntimeError(f"cannot read {src}")
    padded, box = pad_for_edit(img)
    name = f"hotcbn_{uuid.uuid4().hex[:8]}.png"
    COMFY_IN.mkdir(parents=True, exist_ok=True)
    cv2.imwrite(str(COMFY_IN / name), padded)
    for n in g.values():
        if n["class_type"] == "LoadImage":
            n["inputs"]["image"] = name
        if n["class_type"].startswith("SaveImage"):
            n["inputs"]["filename_prefix"] = "hot_cbn/lineart"
    t0 = time.time()
    page = cv2.imread(str(_saved_files(comfy_run(g))[-1]), cv2.IMREAD_GRAYSCALE)
    page = unpad_page(page, box)
    cv2.imwrite(str(dest), page)
    print(f"  qwen lineart {time.time() - t0:.0f}s (canvas {box['padded'][0]}x{box['padded'][1]}) -> {dest.name}")
    return dest


# ------------------------------------------------------------ MTEED (AnyLine)
_TED: dict = {}


def _torch_ready() -> bool:
    try:
        import torch  # noqa: F401, WPS433
    except Exception:
        return False
    return True


def _hf_token() -> str:
    """HF token: environment first, then keys_dir/huggingface_token.txt (the
    directory comes from settings - the repo is public, no paths in code)."""
    for env in ("HF_TOKEN", "HUGGINGFACE_TOKEN", "HUGGING_FACE_HUB_TOKEN"):
        v = os.environ.get(env, "").strip()
        if v:
            return v
    kd = _setting("paths.keys_dir", "KEYS_DIR", "")
    if kd:
        try:
            return (Path(kd) / "huggingface_token.txt").read_text(encoding="utf-8").strip()
        except Exception:
            pass
    return ""


def anyline_device(force: str = "") -> str:
    """cuda / cpu. CBN_ANYLINE_DEVICE forces one."""
    import torch  # noqa: WPS433
    want = (force or os.environ.get("CBN_ANYLINE_DEVICE", "")).strip().lower()
    if want in ("cpu", "cuda"):
        return want if (want == "cpu" or torch.cuda.is_available()) else "cpu"
    return "cuda" if torch.cuda.is_available() else "cpu"


def _ted_model(device: str):
    """The MTEED network (TEED architecture) from the vendored controlnet_aux.
    Only the model is used - the AnylineDetector wrapper quantises the map to
    three levels and needs scikit-image; we want the continuous probability."""
    m = _TED.get(device)
    if m is not None:
        return m
    import torch  # noqa: WPS433
    vend = _setting("hot_cbn.vendor_dir", "CBN_VENDOR_DIR", str(COMFY_ROOT / "scripts" / "_vendor"))
    if vend not in sys.path:
        sys.path.insert(0, vend)
    from controlnet_aux.teed.ted import TED  # noqa: WPS433
    from huggingface_hub import hf_hub_download  # noqa: WPS433
    try:
        path = hf_hub_download(ANYLINE_REPO, ANYLINE_FILE, subfolder=ANYLINE_SUBFOLDER, local_files_only=True)
    except Exception:
        path = hf_hub_download(ANYLINE_REPO, ANYLINE_FILE, subfolder=ANYLINE_SUBFOLDER, token=_hf_token() or None)
    m = TED()
    m.load_state_dict(torch.load(path, map_location="cpu"))
    m = m.to(device).eval()
    _TED[device] = m
    return m


def release_line_model() -> None:
    """Drop the detector and give the VRAM back (before ComfyUI work)."""
    _TED.clear()
    try:
        import torch  # noqa: WPS433
        if torch.cuda.is_available():
            torch.cuda.empty_cache()
    except Exception:
        pass


def line_probability(img_bgr: np.ndarray, masks=None, device: str = "") -> tuple[np.ndarray, dict]:
    """MTEED probability map at the picture's size + a detail pass on the face
    box (from the SAM face mask), merged by max with a feathered edge."""
    import torch  # noqa: WPS433
    H, W = img_bgr.shape[:2]
    dev = anyline_device(device)
    model = _ted_model(dev)
    t0 = time.time()
    prob = _mteed(img_bgr, model, DETECT_SHORT)
    info = {"device": dev, "detect_short": DETECT_SHORT, "face_box": None}
    box = _face_box(fit_masks(masks or [], H, W), H, W, pad=0.35)
    if box:
        y0, y1, x0, x1 = box
        crop = img_bgr[y0:y1, x0:x1]
        short = int(min(FACE_DETECT_MAX, min(y1 - y0, x1 - x0)))
        if short >= 96:
            pf = _mteed(crop, model, short)
            fy, fx = max(4, (y1 - y0) // 10), max(4, (x1 - x0) // 10)
            feather = np.ones(pf.shape, np.float32)
            ramp_y = np.clip(np.minimum(np.arange(y1 - y0), np.arange(y1 - y0)[::-1]) / float(fy), 0, 1)
            ramp_x = np.clip(np.minimum(np.arange(x1 - x0), np.arange(x1 - x0)[::-1]) / float(fx), 0, 1)
            feather *= ramp_y[:, None] * ramp_x[None, :]
            prob[y0:y1, x0:x1] = np.maximum(prob[y0:y1, x0:x1], pf * feather)
            info["face_box"] = [int(x0), int(y0), int(x1), int(y1)]
            info["face_short"] = short
    if dev == "cuda":
        torch.cuda.synchronize()
    info["seconds"] = round(time.time() - t0, 2)
    return prob.astype(np.float32), info


def _mteed(img_bgr: np.ndarray, model, short_side: int) -> np.ndarray:
    """mean of the side outputs -> sigmoid (as AnyLine/TEED do), resized back."""
    import torch  # noqa: WPS433
    H, W = img_bgr.shape[:2]
    k = short_side / float(min(H, W))
    w, h = max(64, int(round(W * k / 64.0)) * 64), max(64, int(round(H * k / 64.0)) * 64)
    x = cv2.resize(img_bgr, (w, h), interpolation=cv2.INTER_AREA if k < 1 else cv2.INTER_CUBIC)
    dev = next(model.parameters()).device
    with torch.no_grad():
        t = torch.from_numpy(cv2.cvtColor(x, cv2.COLOR_BGR2RGB).copy()).float().to(dev).permute(2, 0, 1)[None]
        outs = model(t)
        acc = None
        for e in outs:
            e = e.float()
            if tuple(e.shape[-2:]) != (h, w):
                e = torch.nn.functional.interpolate(e, size=(h, w), mode="bilinear", align_corners=False)
            acc = e if acc is None else acc + e
        p = torch.sigmoid(acc[0, 0] / float(len(outs))).cpu().numpy()
    return cv2.resize(p, (W, H), interpolation=cv2.INTER_CUBIC).clip(0, 1).astype(np.float32)


# --------------------------------------------------- skeleton tools (numpy/cv2)
def _ring_code(b: np.ndarray) -> np.ndarray:
    """8-neighbour code per pixel, bit0..7 = N, NE, E, SE, S, SW, W, NW."""
    P = np.pad(b.astype(np.uint8), 1)
    return (P[:-2, 1:-1] | (P[:-2, 2:] << 1) | (P[1:-1, 2:] << 2) | (P[2:, 2:] << 3)
            | (P[2:, 1:-1] << 4) | (P[2:, :-2] << 5) | (P[1:-1, :-2] << 6) | (P[:-2, :-2] << 7))


def _build_luts():
    zs1 = np.zeros(256, bool)
    zs2 = np.zeros(256, bool)
    trans = np.zeros(256, np.uint8)
    count = np.zeros(256, np.uint8)
    for c in range(256):
        p = [(c >> i) & 1 for i in range(8)]
        B = sum(p)
        A = sum(1 for i in range(8) if p[i] == 0 and p[(i + 1) % 8] == 1)
        n, ne, e, se, s, sw, w, nw = p
        trans[c], count[c] = A, B
        if 2 <= B <= 6 and A == 1:
            zs1[c] = (n * e * s == 0) and (e * s * w == 0)
            zs2[c] = (n * e * w == 0) and (n * s * w == 0)
    return zs1, zs2, trans, count


_ZS1, _ZS2, _TRANS, _COUNT = _build_luts()


def thin(mask: np.ndarray) -> np.ndarray:
    """Zhang-Suen thinning (8-connected, 1 px) with lookup tables."""
    b = mask.astype(np.uint8).copy()
    ys, xs = np.where(b)
    if len(ys) == 0:
        return b.astype(bool)
    y0, y1, x0, x1 = max(ys.min() - 1, 0), ys.max() + 2, max(xs.min() - 1, 0), xs.max() + 2
    w = b[y0:y1, x0:x1]
    while True:
        changed = False
        for lut in (_ZS1, _ZS2):
            code = _ring_code(w)
            kill = (w == 1) & lut[code]
            if kill.any():
                w[kill] = 0
                changed = True
        if not changed:
            break
    b[y0:y1, x0:x1] = w
    return b.astype(bool)


# corner pixels of a 4-connected staircase: exactly two neighbours, one
# horizontal and one vertical (N+E, E+S, S+W, W+N); dropping one keeps the
# line 8-connected and every cell it encloses closed
_STAIR = np.zeros(256, bool)
for _c in (0b00000101, 0b00010100, 0b01010000, 0b01000001):
    _STAIR[_c] = True


def unstair(sk: np.ndarray) -> np.ndarray:
    """4-connected line (a label crack) -> minimal 8-connected line, safely:
    staircase corners are removed in two checkerboard passes, so two
    neighbouring corners never go together (Zhang-Suen can open a closed
    outline in that case)."""
    b = sk.astype(bool).copy()
    par = (np.add.outer(np.arange(b.shape[0]), np.arange(b.shape[1])) & 1).astype(bool)
    for _ in range(8):
        changed = False
        for side in (False, True):
            kill = b & (par == side) & _STAIR[_ring_code(b)]
            if kill.any():
                b &= ~kill
                changed = True
        if not changed:
            break
    return b


def _endpoints(sk: np.ndarray) -> np.ndarray:
    code = _ring_code(sk)
    return sk & (_TRANS[code] <= 1)


def prune_spurs(sk: np.ndarray, length: int) -> np.ndarray:
    """Morphological pruning: peel `length` px off every free end, then grow
    the surviving ends back along the original skeleton. Branches shorter than
    `length` (spurs) disappear, long strokes keep their full length, isolated
    bits shorter than ~2*length vanish."""
    if length <= 0 or not sk.any():
        return sk
    x1 = sk.copy()
    for _ in range(length):
        e = _endpoints(x1)
        if not e.any():
            break
        x1 &= ~e
    ends = _endpoints(x1)
    grow = ends.copy()
    k = np.ones((3, 3), np.uint8)
    for _ in range(length):
        nxt = cv2.dilate(grow.astype(np.uint8), k).astype(bool) & sk
        if (nxt == grow).all():
            break
        grow = nxt
    return x1 | grow


def _remove_small(mask: np.ndarray, min_px: int, conn: int = 8) -> np.ndarray:
    n, lab, stats, _c = cv2.connectedComponentsWithStats(mask.astype(np.uint8), connectivity=conn)
    if n <= 1:
        return mask.astype(bool)
    keep = stats[:, cv2.CC_STAT_AREA] >= min_px
    keep[0] = False
    return keep[lab]


def link_gaps(sk: np.ndarray, radius: int) -> tuple[np.ndarray, int]:
    """Join open stroke ends to the line they are heading for (within
    `radius`, inside a 70 degree cone), so outlines close into cells. The
    stroke's own tail is excluded by a short walk back along the skeleton."""
    H, W = sk.shape
    ends = np.argwhere(_endpoints(sk))
    if len(ends) == 0 or radius <= 1:
        return sk, 0
    out = sk.copy()
    sk8 = sk.astype(np.uint8)
    nbr = [(-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)]
    walk = max(6, radius)
    linked = 0
    for y, x in ends:
        # walk back along the stroke: those pixels are "self"
        own = {(y, x)}
        frontier = [(y, x)]
        for _ in range(2 * walk):
            nf = []
            for cy, cx in frontier:
                for dy, dx in nbr:
                    ny, nx = cy + dy, cx + dx
                    if 0 <= ny < H and 0 <= nx < W and sk8[ny, nx] and (ny, nx) not in own:
                        own.add((ny, nx))
                        nf.append((ny, nx))
            if not nf:
                break
            frontier = nf
        tail = [p for p in own if abs(p[0] - y) + abs(p[1] - x) <= walk]
        ty = np.mean([p[0] for p in tail]) if tail else y
        tx = np.mean([p[1] for p in tail]) if tail else x
        dy0, dx0 = y - ty, x - tx
        nrm = (dy0 * dy0 + dx0 * dx0) ** 0.5
        if nrm < 1.0:
            continue
        dy0, dx0 = dy0 / nrm, dx0 / nrm
        ya, yb, xa, xb = max(y - radius, 0), min(y + radius + 1, H), max(x - radius, 0), min(x + radius + 1, W)
        cand = np.argwhere(sk8[ya:yb, xa:xb])
        if len(cand) == 0:
            continue
        cand = cand + [ya, xa]
        vy, vx = cand[:, 0] - y, cand[:, 1] - x
        d = np.sqrt(vy * vy + vx * vx)
        ok = (d > 1.5) & (d <= radius)
        cos = np.where(d > 0, (vy * dy0 + vx * dx0) / np.maximum(d, 1e-6), -1)
        ok &= cos >= 0.34
        if not ok.any():
            continue
        idx = np.where(ok)[0]
        idx = [i for i in idx if (int(cand[i, 0]), int(cand[i, 1])) not in own]
        if not idx:
            continue
        best = min(idx, key=lambda i: d[i] * (1.6 - cos[i]))
        cv2.line(out.view(np.uint8), (int(x), int(y)), (int(cand[best, 1]), int(cand[best, 0])), 1, 1)
        linked += 1
    return out.astype(bool), linked


def ridge_lines(prob: np.ndarray, s: float) -> tuple[np.ndarray, np.ndarray]:
    """Centre lines of the MTEED ridges: Hessian non-maximum suppression across
    the stroke, so a wide soft edge and a thin crisp one both give ONE pixel
    path along their crest (no doubled contours from the two flanks)."""
    ps = cv2.GaussianBlur(prob, (0, 0), RIDGE_SIGMA * s)
    dxx = cv2.Sobel(ps, cv2.CV_32F, 2, 0, ksize=3)
    dyy = cv2.Sobel(ps, cv2.CV_32F, 0, 2, ksize=3)
    dxy = cv2.Sobel(ps, cv2.CV_32F, 1, 1, ksize=3)
    l1 = (dxx + dyy - np.sqrt((dxx - dyy) ** 2 + 4 * dxy ** 2)) / 2.0   # curvature across the ridge
    vx, vy = dxy, l1 - dxx
    nrm = np.sqrt(vx * vx + vy * vy)
    flat = nrm < 1e-6
    vx = np.where(flat, 1.0, vx / np.maximum(nrm, 1e-6)).astype(np.float32)
    vy = np.where(flat, 0.0, vy / np.maximum(nrm, 1e-6)).astype(np.float32)
    yy, xx = np.indices(ps.shape, dtype=np.float32)
    p_plus = cv2.remap(ps, xx + vx, yy + vy, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    p_minus = cv2.remap(ps, xx - vx, yy - vy, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
    return (l1 < 0) & (ps >= p_plus) & (ps >= p_minus), ps


_WALK = ((-1, 0), (0, 1), (1, 0), (0, -1), (-1, 1), (1, 1), (1, -1), (-1, -1))   # 4-neighbours first


def trace_chains(sk: np.ndarray) -> list[tuple[np.ndarray, bool]]:
    """1 px skeleton -> polylines: (N x 2 array of (y, x), closed). Chains run
    between nodes (stroke ends and junctions, which every chain touching them
    shares as its end point); closed loops without a node come back closed."""
    sk = sk.astype(bool)
    code = _ring_code(sk)
    deg = np.where(sk, _COUNT[code], 0)
    on = set(zip(*[a.tolist() for a in np.nonzero(sk)]))
    nodes = set(zip(*[a.tolist() for a in np.nonzero(sk & (deg != 2))]))
    seen: set = set()
    chains: list[tuple[np.ndarray, bool]] = []

    def walk(start, first):
        path = [start, first]
        seen.add(first)
        prev, cur = start, first
        while True:
            nxt, hit = None, None
            for dy, dx in _WALK:
                q = (cur[0] + dy, cur[1] + dx)
                if q == prev or q not in on:
                    continue
                if q in nodes:
                    if (q != start or len(path) > 3) and hit is None:
                        hit = q
                    continue
                if q not in seen and nxt is None:
                    nxt = q
            if hit is not None:
                path.append(hit)
                return path
            if nxt is None:
                return path
            seen.add(nxt)
            path.append(nxt)
            prev, cur = cur, nxt

    node_pairs = set()
    for n0 in nodes:
        for dy, dx in _WALK:
            q = (n0[0] + dy, n0[1] + dx)
            if q not in on:
                continue
            if q in nodes:
                key = (min(n0, q), max(n0, q))
                if key not in node_pairs:
                    node_pairs.add(key)
                    chains.append((np.array(key, np.float32), False))
                continue
            if q in seen:
                continue
            path = walk(n0, q)
            chains.append((np.array(path, np.float32), False))
    for p in list(on - nodes - seen):          # node-free closed loops
        if p in seen:
            continue
        seen.add(p)
        path = [p]
        prev, cur = None, p
        while True:
            nxt = None
            for dy, dx in _WALK:
                q = (cur[0] + dy, cur[1] + dx)
                if q in on and q not in seen and q != prev:
                    nxt = q
                    break
            if nxt is None:
                break
            seen.add(nxt)
            path.append(nxt)
            prev, cur = cur, nxt
        closed = len(path) > 3 and max(abs(path[-1][0] - p[0]), abs(path[-1][1] - p[1])) <= 1
        chains.append((np.array(path, np.float32), closed))
    return _pin_contacts(chains)


def _pin_contacts(chains):
    """A stroke end that touches the middle of another stroke (or of itself)
    pins that point: the touched chain is cut there, so smoothing keeps the
    contact and no cell outline opens."""
    owner = {}
    for ci, (pts, closed) in enumerate(chains):
        lo, hi = (0, len(pts)) if closed else (1, len(pts) - 1)
        for k in range(lo, hi):
            owner[(int(pts[k, 0]), int(pts[k, 1]))] = (ci, k)
    pins: dict = {}
    for ci, (pts, closed) in enumerate(chains):
        if closed:
            continue
        for end, (y, x) in ((0, pts[0]), (len(pts) - 1, pts[-1])):
            y, x = int(y), int(x)
            for dy, dx in _WALK:
                o = owner.get((y + dy, x + dx))
                if o is None:
                    continue
                if o[0] == ci and abs(o[1] - end) <= 3:
                    continue                       # its own neighbours along the stroke
                pins.setdefault(o[0], set()).add(o[1])
    if not pins:
        return chains
    out = []
    for ci, (pts, closed) in enumerate(chains):
        ks = sorted(pins.get(ci, ()))
        if not ks:
            out.append((pts, closed))
            continue
        if closed:                                 # open the loop at its first pin
            k0 = ks[0]
            pts = np.concatenate([pts[k0:], pts[:k0 + 1]], 0)
            ks = sorted((k - k0) % (len(pts) - 1) for k in ks)
        cuts = [0] + [k for k in ks if 0 < k < len(pts) - 1] + [len(pts) - 1]
        for a, b in zip(cuts[:-1], cuts[1:]):
            out.append((pts[a:b + 1], False))
    return out


def smooth_chain(pts: np.ndarray, closed: bool, sigma: float) -> np.ndarray:
    """Gaussian smoothing of a polyline; open chains keep their end points
    (junctions stay joined), the pull fades in over ~2 sigma from each end."""
    n = len(pts)
    if sigma <= 0.3 or n < 4:
        return pts.astype(np.float32)
    r = int(min(3 * sigma, max(1, n // 2)))
    k = np.exp(-0.5 * (np.arange(-r, r + 1) / sigma) ** 2)
    k /= k.sum()
    if closed:
        pad = np.concatenate([pts[-r:], pts, pts[:r]], 0)
    else:
        pad = np.concatenate([np.repeat(pts[:1], r, 0), pts, np.repeat(pts[-1:], r, 0)], 0)
    sm = np.stack([np.convolve(pad[:, c], k, mode="valid") for c in range(2)], 1)
    if not closed:
        i = np.arange(n, dtype=np.float32)
        w = np.clip(np.minimum(i, n - 1 - i) / max(2.0 * sigma, 1.0), 0, 1)[:, None]
        sm = pts + (sm - pts) * w
    return sm.astype(np.float32)


def raster_chains(chains, shape, thickness: int = 1) -> np.ndarray:
    """Polylines back to an 8-connected 1 px raster (closes every cell the
    original skeleton closed: chain ends sit on the shared node pixels)."""
    out = np.zeros(shape, np.uint8)
    polys = [np.round(c[:, ::-1]).astype(np.int32).reshape(-1, 1, 2) for c, _cl in chains if len(c) >= 2]
    closed = [cl for c, cl in chains if len(c) >= 2]
    for pts, cl in zip(polys, closed):
        cv2.polylines(out, [pts], cl, 1, thickness, cv2.LINE_8)
    for c, _cl in chains:
        if len(c) == 1:
            y, x = int(round(c[0, 0])), int(round(c[0, 1]))
            out[y, x] = 1
    return out.astype(bool)


def smooth_skeleton(sk: np.ndarray, sigma: float) -> np.ndarray:
    """Re-draw a skeleton from its smoothed polylines: same topology, no
    pixel staircase or ridge jitter."""
    if not sk.any():
        return sk.astype(bool)
    ch = [(smooth_chain(c, cl, sigma), cl) for c, cl in trace_chains(sk)]
    return unstair(raster_chains(ch, sk.shape))


def _zone_map(shape, person, face_box) -> np.ndarray:
    z = np.full(shape, 2, np.uint8)                       # 2 background, 1 person, 0 face
    if person is not None and person.any():
        z[cv2.dilate(person.astype(np.uint8), np.ones((5, 5), np.uint8)).astype(bool)] = 1
    if face_box:
        x0, y0, x1, y1 = face_box
        z[y0:y1, x0:x1] = 0
    return z


def clean_lines(prob: np.ndarray, person: np.ndarray | None, face_box, s: float) -> tuple[np.ndarray, dict]:
    """MTEED probability -> 1 px drawing. Ridge centre lines (Hessian NMS) ->
    hysteresis per zone (face loosest, background strictest) on a 1 px
    bridged ridge band (fuses doubled flanks, plugs breaks) -> Zhang-Suen
    thinning -> spur pruning -> speck removal (longer on the background) ->
    endpoint gap bridging -> polyline smoothing."""
    H, W = prob.shape
    zone = _zone_map((H, W), person, face_box)
    ths = np.array([TH_FACE, TH_PERSON, TH_BACK], np.float32)
    hi, lo = ths[zone, 0], ths[zone, 1]
    ridge, ps = ridge_lines(prob, s)
    weak = ridge & (ps >= lo)
    strong = ridge & (ps >= hi)
    r = max(1, int(round(CLOSE_R * s)))
    k = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))
    band = cv2.dilate(weak.astype(np.uint8), k).astype(bool) & (ps >= lo * 0.85)
    n, lab = cv2.connectedComponents(band.astype(np.uint8), connectivity=8)
    keep = np.zeros(n, bool)
    keep[np.unique(lab[strong & band])] = True
    keep[0] = False
    band = keep[lab]
    sk = thin(band)
    sk = prune_spurs(sk, int(round(SPUR_LEN * s)))
    sk = _remove_small_zoned(sk, zone, s)
    sk, linked = link_gaps(sk, int(round(GAP_LINK * s)))
    sk = thin(sk)
    sk = smooth_skeleton(sk, SMOOTH_SIGMA * s)
    sk = _remove_small_zoned(sk, zone, s)
    sk[:1, :] = sk[-1:, :] = False                   # a frame along the edge is never a drawn line
    sk[:, :1] = sk[:, -1:] = False
    return sk, {"band_pct": round(float(band.mean()) * 100, 2), "skeleton_px": int(sk.sum()),
                "gaps_linked": int(linked), "ends": int(_endpoints(sk).sum())}


def _remove_small_zoned(sk: np.ndarray, zone: np.ndarray, s: float) -> np.ndarray:
    """Strokes shorter than MIN_STROKE vanish; on the background the bar is
    MIN_STROKE_BACK (texture, bokeh and noise are not drawn)."""
    n, lab, stats, _c = cv2.connectedComponentsWithStats(sk.astype(np.uint8), connectivity=8)
    if n <= 1:
        return sk.astype(bool)
    flat = lab[sk]
    zmin = np.full(n, 9, np.int64)
    np.minimum.at(zmin, flat, zone[sk].astype(np.int64))       # a stroke touching the person is the person's
    need = np.where(zmin >= 2, MIN_STROKE_BACK * s, MIN_STROKE * s)
    keep = stats[:, cv2.CC_STAT_AREA] >= need
    keep[0] = False
    return keep[lab]


def anyline_lineart(src_path, out_path, masks=None, device: str = "") -> Path:
    """AnyLine line page for AGB's stage C: white page, black lines, pixel
    aligned with the source. Writes <out> plus _line_prob.png (the raw MTEED
    probability, 0..255) beside it - build() uses it to weigh line strength.
    masks: kid_cbn mask list or a masks.npz path (face box + person zone).
    Runs in-process when torch is importable, else in ComfyUI's venv."""
    src_path, out_path = Path(src_path), Path(out_path)
    if not _torch_ready():
        return _anyline_via_venv(src_path, out_path, masks, device)
    if isinstance(masks, (str, Path)):
        masks = load_masks(masks) if Path(masks).is_file() else None
    img = cv2.imread(str(src_path))
    if img is None:
        raise RuntimeError(f"cannot read {src_path}")
    H, W = img.shape[:2]
    masks = fit_masks(masks or [], H, W)
    prob, info = line_probability(img, masks, device)
    person = person_mask(masks, H, W)
    sk, cinfo = clean_lines(prob, person if person.any() else None, info.get("face_box"), min(H, W) / 720.0)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    cv2.imwrite(str(out_path.parent / "_line_prob.png"), (prob * 255).astype(np.uint8))
    page = np.full((H, W), 255, np.uint8)
    page[cv2.dilate(sk.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)] = 0
    cv2.imwrite(str(out_path), page)
    print(f"  anyline {info['device']} {W}x{H} {info['seconds']}s face={'yes' if info['face_box'] else 'no'} "
          f"skeleton={cinfo['skeleton_px']}px -> {out_path.name}")
    return out_path


def _anyline_via_venv(src: Path, dest: Path, masks, device: str = "") -> Path:
    """torch lives in ComfyUI's venv - AGB's server python calls it there."""
    py = _setting("side_services.comfyui.python", "COMFY_PYTHON", "")
    if not py or not Path(py).is_file():
        raise RuntimeError("ComfyUI venv python not found (side_services.comfyui.python)")
    args = [py, str(Path(__file__).resolve()), "--anyline", "--out", str(dest)]
    tmp = None
    if isinstance(masks, (str, Path)):
        if Path(masks).is_file():
            args += ["--masks", str(masks)]
    elif masks:
        tmp = dest.parent / f"_anyline_masks_{uuid.uuid4().hex[:8]}.npz"
        dest.parent.mkdir(parents=True, exist_ok=True)
        save_masks(tmp, masks)
        args += ["--masks", str(tmp)]
    if device:
        args += ["--device", device]
    args += ["--source", str(src)]
    try:
        p = subprocess.run(args, capture_output=True, text=True, encoding="utf-8", errors="replace",
                           creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
    finally:
        if tmp is not None:
            tmp.unlink(missing_ok=True)
    if p.stdout:
        print(p.stdout.strip())
    if p.returncode != 0 or not dest.is_file():
        raise RuntimeError("anyline (venv) failed: " + (p.stderr or p.stdout or "")[-400:])
    return dest


# ------------------------------------------------------------------ masks
def fit_masks(masks, H: int, W: int):
    """SAM runs on the generation-size picture; the asset is built at x2. Scale
    the masks up (linear + threshold, so edges stay smooth) when sizes differ."""
    out = []
    for name, m, share in masks:
        if m.shape != (H, W):
            m = cv2.resize(m.astype(np.uint8) * 255, (W, H), interpolation=cv2.INTER_LINEAR) > 127
        out.append((name, m, share))
    return out


def _named_mask(masks, words, H: int, W: int) -> np.ndarray:
    out = np.zeros((H, W), bool)
    for name, m, _s in masks:
        if str(name).strip().lower() in words:
            out |= m
    return out


def _face_box(masks, H: int, W: int, pad: float = 0.25):
    """Box of the face/head mask (else the eyes+lips union), grown by `pad`.
    Returns (y0, y1, x0, x1) or None."""
    for words in (FACE_WORDS, ("eyes", "lips", "eyebrows", "nose", "mouth")):
        m = _named_mask(masks, set(words), H, W)
        if m.sum() < 64:
            continue
        n, lab, stats, _c = cv2.connectedComponentsWithStats(m.astype(np.uint8), 8)
        if n <= 1:
            continue
        big = 1 + int(np.argmax(stats[1:, cv2.CC_STAT_AREA]))     # the main face only
        x, y, w, h = stats[big, :4]
        dy, dx = int(h * pad), int(w * pad)
        return (max(y - dy, 0), min(y + h + dy, H), max(x - dx, 0), min(x + w + dx, W))
    return None


def person_mask(masks, H: int, W: int) -> np.ndarray:
    """The figure: SAM's woman/person mask, else the union of body parts and
    garments. Used for the bold silhouette and the stricter background zone."""
    m = _named_mask(masks, set(PERSON_MASK_WORDS), H, W)
    if m.mean() < 0.01:
        m = _named_mask(masks, PERSON_WORDS, H, W)
    if m.any():
        m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8)).astype(bool)
    return m


def face_part_masks(img_bgr: np.ndarray, masks, work: Path, threshold: float = 0.35,
                    concepts: list[str] | None = None) -> list:
    """SAM once more on a zoomed face crop for the small face parts (eyes,
    brows, lips, teeth): on a whole picture a face is often ~100 px wide and
    SAM misses the lips and brows. Masks come back at the picture's size."""
    H, W = img_bgr.shape[:2]
    fm = fit_masks(masks or [], H, W)
    box = _face_box(fm, H, W, pad=0.30)
    if not box:
        return []
    y0, y1, x0, x1 = box
    if min(y1 - y0, x1 - x0) < 24:
        return []
    crop = img_bgr[y0:y1, x0:x1]
    k = 768.0 / min(crop.shape[:2])
    crop = cv2.resize(crop, None, fx=k, fy=k, interpolation=cv2.INTER_CUBIC if k > 1 else cv2.INTER_AREA)
    work.mkdir(parents=True, exist_ok=True)
    tmp = work / f"_face_crop_{uuid.uuid4().hex[:6]}.png"
    cv2.imwrite(str(tmp), crop)
    try:
        hits = segment(tmp, list(concepts or FACE_PART_CONCEPTS), threshold=threshold)
    finally:
        tmp.unlink(missing_ok=True)
    face = _named_mask(fm, set(FACE_WORDS), H, W)
    zone = cv2.dilate(face.astype(np.uint8), np.ones((15, 15), np.uint8)).astype(bool) if face.any() else None
    out = []
    for name, m, _s in hits:
        mm = cv2.resize(m.astype(np.uint8) * 255, (x1 - x0, y1 - y0), interpolation=cv2.INTER_LINEAR) > 127
        full = np.zeros((H, W), bool)
        full[y0:y1, x0:x1] = mm
        if zone is not None:
            full &= zone
        if full.sum() >= 16:
            out.append((name, full, float(full.mean())))
    return out


def merge_face_parts(masks, parts):
    """Face-crop masks replace the whole-picture masks of the same parts."""
    found = {n for n, _m, _s in parts}
    return [t for t in masks if t[0] not in found] + list(parts)


def hot_claim_order(masks):
    """Which SAM thing owns a contested pixel: face parts and small
    accessories first, then face/hands, garments and objects (small first),
    skin, the whole person, backdrops last. Masks over half the picture that
    are not backdrops are SAM hallucinations and are dropped."""
    def tier(name: str) -> int:
        n = name.strip().lower()
        if n in PROTECTED_WORDS or n in ("nose", "ear", "ears"):
            return 0
        if n in ("earring", "earrings", "necklace", "ring", "bracelet", "choker", "pendant", "jewelry"):
            return 1
        if n in ("face", "head", "hand", "hands", "fingers"):
            return 2
        if n in PERSON_MASK_WORDS:
            return 5
        if n in ("skin", "body", "arm", "arms", "leg", "legs", "torso", "neck", "shoulder", "shoulders", "chest"):
            return 4
        if n in BACKDROP_WORDS or n in ("background", "backdrop", "scene", "room", "street", "city", "beach"):
            return 6
        return 3
    keep = [t for t in masks if not (t[2] > 0.5 and tier(t[0]) < 5)]
    return sorted(keep, key=lambda t: (tier(t[0]), float(t[1].sum())))


def masks_to_seg_hot(masks, H: int, W: int, min_px: int):
    seg = np.full((H, W), -1, dtype=np.int32)
    names: list[str] = []
    for concept, mask, _s in hot_claim_order(masks):
        m = mask & (seg == -1)
        m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8)).astype(bool)
        if m.sum() < (min_px // 5 if concept in PROTECTED_WORDS else min_px):
            continue
        if concept in names:                      # same word twice (two SAM hits): one thing
            seg[m] = names.index(concept)
            continue
        seg[m] = len(names)
        names.append(concept)
    seg[seg == -1] = len(names)
    names.append("rest")
    return seg, names


# ---------------------------------------------------------------- regions
def _collapse_background(seg: np.ndarray, seg_names: list[str], person: np.ndarray):
    """Everything behind the figure becomes ONE SAM thing ("background", last
    in the numbering): SAM outlines on soft, blurred backdrops are ragged, so
    there only the drawn lines and smooth colour splits make regions."""
    n = len(seg_names)
    inside = np.bincount(seg[person].ravel(), minlength=n) / np.maximum(np.bincount(seg.ravel(), minlength=n), 1)
    back = {i for i, nm in enumerate(seg_names)
            if nm not in PERSON_WORDS and nm not in HAIR_WORDS and inside[i] < 0.5}
    if not back or (len(back) == 1 and seg_names[next(iter(back))] == "background"):
        return seg, seg_names
    remap = np.zeros(n, np.int32)
    names: list[str] = []
    for i, nm in enumerate(seg_names):
        if i not in back:
            remap[i] = len(names)
            names.append(nm)
    for i in back:
        remap[i] = len(names)
    names.append("background")
    return remap[seg], names


def _region_stats(labels: np.ndarray, n: int, lab_img: np.ndarray, valid: np.ndarray):
    flat = labels.ravel()
    v = valid.ravel().astype(np.float64)
    area = np.bincount(flat, minlength=n).astype(np.float64)
    cnt = np.bincount(flat, weights=v, minlength=n)
    sums = np.stack([np.bincount(flat, weights=lab_img[..., c].ravel() * v, minlength=n) for c in range(3)], 1)
    return area, cnt, sums


def _majority(labels: np.ndarray, n: int, other: np.ndarray, m: int) -> np.ndarray:
    code = labels.astype(np.int64).ravel() * m + other.astype(np.int64).ravel()
    cnt = np.bincount(code, minlength=n * m).reshape(n, m)
    return cnt.argmax(1)


def _pairs_across_line(lab: np.ndarray, sk: np.ndarray, prob: np.ndarray):
    """Region pairs facing each other across a 1 px skeleton line (4 opposite
    neighbour pairs per line pixel) -> (a, b, strength)."""
    H, W = lab.shape
    P = np.pad(lab, 1, constant_values=-1)
    ys, xs = np.nonzero(sk)
    yy, xx = ys + 1, xs + 1
    out_a, out_b, out_s = [], [], []
    pv = prob[ys, xs]
    for (dy, dx) in ((0, 1), (1, 0), (1, 1), (1, -1)):
        a = P[yy - dy, xx - dx]
        b = P[yy + dy, xx + dx]
        ok = (a >= 0) & (b >= 0) & (a != b)
        out_a.append(a[ok])
        out_b.append(b[ok])
        out_s.append(pv[ok])
    return np.concatenate(out_a), np.concatenate(out_b), np.concatenate(out_s)


def _pairs_direct(lab: np.ndarray):
    a1, b1 = lab[:, :-1].ravel(), lab[:, 1:].ravel()
    a2, b2 = lab[:-1, :].ravel(), lab[1:, :].ravel()
    a = np.concatenate([a1, a2])
    b = np.concatenate([b1, b2])
    ok = (a >= 0) & (b >= 0) & (a != b)
    return a[ok], b[ok]


class _Graph:
    """Region adjacency graph with greedy, cost-ordered merging (union-find +
    lazy heap). Node stats: area, colour sums, SAM thing, width estimate,
    perimeter. Edge stats: shared border length, summed line strength."""

    def __init__(self, n, area, cnt, sums, seg, seg_prot, width, perim, edges):
        self.n = n
        self.area = area.astype(np.float64).copy()
        self.cnt = cnt.astype(np.float64).copy()
        self.sums = sums.astype(np.float64).copy()
        self.seg = seg.astype(np.int64).copy()
        self.prot = seg_prot
        self.width = width.astype(np.float64).copy()
        self.perim = perim.astype(np.float64).copy()
        self.parent = np.arange(n)
        self.alive = np.ones(n, bool)
        self.ver = np.zeros(n, np.int64)
        self.adj: list[dict] = [dict() for _ in range(n)]
        for (a, b), (shared, strength) in edges.items():
            self.adj[a][b] = [shared, strength]
            self.adj[b][a] = [shared, strength]
        self.count = n

    def mean(self, a):
        return self.sums[a] / max(self.cnt[a], 1.0)

    def colour_de(self, a, b):
        d = self.mean(a) - self.mean(b)
        d[0] *= L_WEIGHT_MERGE
        return float(np.sqrt((d * d).sum()))

    def cost(self, a, b):
        shared, strength = self.adj[a][b]
        line = strength / max(shared, 1.0)                     # 0 = no drawn line between them
        c = self.colour_de(a, b) + LINE_COST * line
        if self.seg[a] != self.seg[b]:
            c += SEG_COST_PROT if (self.prot[self.seg[a]] or self.prot[self.seg[b]]) else SEG_COST
        return c

    def merge(self, a, b):
        """b into a."""
        shared_ab = self.adj[a][b][0]
        keep_seg = self.seg[a] if self.area[a] >= self.area[b] else self.seg[b]
        self.area[a] += self.area[b]
        self.cnt[a] += self.cnt[b]
        self.sums[a] += self.sums[b]
        self.perim[a] = max(self.perim[a] + self.perim[b] - 2 * shared_ab, 1.0)
        self.width[a] = max(self.width[a], self.width[b], 2.0 * self.area[a] / self.perim[a])
        self.seg[a] = keep_seg
        del self.adj[a][b]
        del self.adj[b][a]
        for c, (sh, st) in self.adj[b].items():
            e = self.adj[a].get(c)
            if e is None:
                self.adj[a][c] = [sh, st]
                self.adj[c][a] = self.adj[a][c]
            else:
                e[0] += sh
                e[1] += st
                self.adj[c][a] = e
            del self.adj[c][b]
        self.adj[b] = {}
        self.alive[b] = False
        self.parent[b] = a
        self.ver[a] += 1
        self.ver[b] += 1
        self.count -= 1

    def find(self, x):
        root = x
        while self.parent[root] != root:
            root = self.parent[root]
        while self.parent[x] != root:
            self.parent[x], x = root, self.parent[x]
        return root

    def best_neighbour(self, a):
        best, bc = None, None
        for b in self.adj[a]:
            c = self.cost(a, b) - 0.002 * self.adj[a][b][0]
            if bc is None or c < bc:
                best, bc = b, c
        return best

    def merge_violators(self, amin, wmin):
        """Regions too small (area) or too thin to tap merge into their
        cheapest neighbour, smallest first."""
        heap = [(self.area[i], i, self.ver[i]) for i in range(self.n)
                if self.alive[i] and (self.area[i] < amin[self.seg[i]] or self.width[i] < wmin[self.seg[i]])]
        heapq.heapify(heap)
        while heap:
            _ar, a, v = heapq.heappop(heap)
            if not self.alive[a] or v != self.ver[a]:
                continue
            if not (self.area[a] < amin[self.seg[a]] or self.width[a] < wmin[self.seg[a]]):
                continue
            b = self.best_neighbour(a)
            if b is None:
                continue
            big, small = (a, b) if self.area[a] >= self.area[b] else (b, a)
            self.merge(big, small)
            if self.area[big] < amin[self.seg[big]] or self.width[big] < wmin[self.seg[big]]:
                heapq.heappush(heap, (self.area[big], big, self.ver[big]))

    def merge_slivers(self, wmax: float, elong: float):
        """Long thin strips between two near-parallel lines (a soft edge or a
        contour traced twice) join their cheapest neighbour - no doubled
        outlines, no tedious ribbons to fill. Eyes / brows / lips stay."""
        def bad(i):
            if self.prot[self.seg[i]]:
                return False
            a, p = self.area[i], max(self.perim[i], 1.0)
            return 2.0 * a / p < wmax and p * p / (4.0 * np.pi * max(a, 1.0)) > elong
        heap = [(2.0 * self.area[i] / self.perim[i], i, self.ver[i]) for i in range(self.n)
                if self.alive[i] and bad(i)]
        heapq.heapify(heap)
        while heap:
            _w, a, v = heapq.heappop(heap)
            if not self.alive[a] or v != self.ver[a] or not bad(a):
                continue
            b = self.best_neighbour(a)
            if b is None:
                continue
            big, small = (a, b) if self.area[a] >= self.area[b] else (b, a)
            self.merge(big, small)
            if bad(big):
                heapq.heappush(heap, (2.0 * self.area[big] / self.perim[big], big, self.ver[big]))

    def merge_zone(self, in_zone: np.ndarray, thresh: float, max_area: float):
        """Coarsen one zone (hair -> locks): cheapest merges between two
        regions of the zone first, up to `thresh`, never past `max_area`;
        the strands between them stay as thin detail lines."""
        heap = []
        for a in range(self.n):
            if self.alive[a] and in_zone[self.seg[a]]:
                for b in self.adj[a]:
                    if a < b and in_zone[self.seg[b]]:
                        heap.append((self.cost(a, b), a, b, self.ver[a], self.ver[b]))
        heapq.heapify(heap)
        while heap:
            c, a, b, va, vb = heapq.heappop(heap)
            if c > thresh:
                break
            if not (self.alive[a] and self.alive[b]) or va != self.ver[a] or vb != self.ver[b]:
                continue
            if self.area[a] + self.area[b] > max_area:
                continue
            big, small = (a, b) if self.area[a] >= self.area[b] else (b, a)
            self.merge(big, small)
            for c2 in self.adj[big]:
                if in_zone[self.seg[c2]]:
                    heapq.heappush(heap, (self.cost(big, c2), big, c2, self.ver[big], self.ver[c2]))

    def merge_cheapest(self, thresh, n_min, n_max, area_ref):
        """Cheapest merges first: always below `thresh` (while above n_min),
        and whatever it takes to get under n_max."""
        eager = getattr(self, "eager", None)

        def prio(a, b):
            sm = a if self.area[a] <= self.area[b] else b
            p = self.cost(a, b) * (self.area[sm] / area_ref) ** 0.25
            return p / eager[self.seg[sm]] if eager is not None else p
        heap = []
        for a in range(self.n):
            if self.alive[a]:
                for b in self.adj[a]:
                    if a < b:
                        heap.append((prio(a, b), a, b, self.ver[a], self.ver[b]))
        heapq.heapify(heap)
        while heap and self.count > n_min:
            p, a, b, va, vb = heapq.heappop(heap)
            if not (self.alive[a] and self.alive[b]) or va != self.ver[a] or vb != self.ver[b]:
                continue
            if p > thresh and self.count <= n_max:
                break
            big, small = (a, b) if self.area[a] >= self.area[b] else (b, a)
            self.merge(big, small)
            for c in self.adj[big]:
                heapq.heappush(heap, (prio(big, c), big, c, self.ver[big], self.ver[c]))

    def labels(self) -> np.ndarray:
        return np.array([self.find(i) for i in range(self.n)])


def _split_by_colour(labels: np.ndarray, lab_img: np.ndarray, area_min: int, max_share: float,
                     de_min: float, s: float = 1.0, seg: np.ndarray | None = None,
                     share_mult: np.ndarray | None = None) -> tuple[np.ndarray, int]:
    """Very large regions whose colour really varies (sky gradient, a big
    dress in light and shadow) are cut along their colour clusters."""
    H, W = labels.shape
    total = H * W
    nxt = int(labels.max()) + 1
    splits = 0
    for _round in range(3):
        counts = np.bincount(labels.ravel())
        big = [r for r in np.where(counts > max_share * total)[0]]
        if not big:
            break
        did = False
        for r in big:
            m = labels == r
            if seg is not None and share_mult is not None and                     counts[r] <= max_share * share_mult[int(np.bincount(seg[m]).argmax())] * total:
                continue                       # face / hair never, skin only when huge
            ys, xs = np.nonzero(m)
            feat = lab_img[ys, xs].astype(np.float32)
            feat[:, 0] *= L_WEIGHT_MERGE
            sub = feat[:: max(1, len(feat) // 60000)]
            best = None
            for k in (2, 3):
                lbl, cen = _kmeans(sub, k)
                dmin = min(_delta_e(cen[i], cen[j]) for i in range(k) for j in range(i))
                if dmin < de_min:
                    break
                best = cen
            if best is None:
                continue
            d = np.linalg.norm(feat[:, None, :] - best[None, :, :], axis=2)
            part = np.full((H, W), -1, np.int32)
            part[ys, xs] = d.argmin(1)
            y0, y1, x0, x1 = ys.min(), ys.max() + 1, xs.min(), xs.max() + 1
            pw = part[y0:y1, x0:x1]
            mw = m[y0:y1, x0:x1]
            # smooth, simple cluster shapes: blurred one-hot -> argmax (no pixel noise)
            stack = np.stack([cv2.GaussianBlur((pw == c).astype(np.float32), (0, 0), 5.0 * s)
                              for c in range(len(best))], 0)
            pw = np.where(mw, stack.argmax(0), -1).astype(np.int32)
            # connected pieces; small ones go back to the biggest neighbour piece
            pieces = np.full(pw.shape, -1, np.int32)
            pid = 0
            for c in range(len(best)):
                n, cc = cv2.connectedComponents((pw == c).astype(np.uint8), connectivity=4)
                for i in range(1, n):
                    pieces[cc == i] = pid
                    pid += 1
            if pid <= 1:
                continue
            areas = np.bincount(pieces[pieces >= 0], minlength=pid)
            small = areas < max(area_min, 0.04 * len(ys))      # a few big tone areas, no islands
            if small.all() or (~small).sum() < 2:
                continue
            bigp = ~small[np.maximum(pieces, 0)] & (pieces >= 0)
            _d, idx = cv2.distanceTransformWithLabels((~bigp).astype(np.uint8), cv2.DIST_L2, 3,
                                                      labelType=cv2.DIST_LABEL_PIXEL)
            flat = np.full(idx.max() + 1, -1, np.int32)
            flat[idx[bigp]] = pieces[bigp]
            pieces = np.where(mw, np.where(bigp, pieces, flat[idx]), -1)
            uniq = [u for u in np.unique(pieces) if u >= 0]
            if len(uniq) < 2:
                continue
            first = True
            sub_lab = labels[y0:y1, x0:x1]
            for u in uniq:
                if first:
                    first = False
                    continue
                sub_lab[pieces == u] = nxt
                nxt += 1
                splits += 1
            did = True
        if not did:
            break
    return _relabel(labels)[1], splits


def build(img_bgr: np.ndarray, line_gray, masks, min_px_override: int | None = None,
          aligned: bool = False, line_prob: np.ndarray | None = None, skeleton: np.ndarray | None = None,
          target: tuple[int, int] | None = None) -> dict:
    """Picture + line layer + SAM masks -> regions, palette, label points.

    skeleton  : 1 px line skeleton (clean_lines output) - preferred.
    line_gray : else a drawn page (AnyLine page / Qwen page) - thinned here.
                aligned=False means a generated page that cbn_align registers.
    line_prob : MTEED probability (0..1) - how strong each drawn line is. A
                strong line is expensive to erase when two regions merge.
    None of the above -> outlines come from the SAM segments (emergency)."""
    t_start = time.time()
    H, W = img_bgr.shape[:2]
    area = H * W
    s = min(H, W) / 720.0
    masks = fit_masks(masks, H, W)
    lab_img = cv2.cvtColor(cv2.bilateralFilter(img_bgr, 5, 24, 5), cv2.COLOR_BGR2LAB).astype(np.float32)
    seg, seg_names = masks_to_seg_hot(masks, H, W, int(area * 0.0002))
    person = person_mask(masks, H, W)
    seg, seg_names = _collapse_background(seg, seg_names, person)
    prot = np.array([n in PROTECTED_WORDS for n in seg_names] + [False])
    is_person_seg = np.array([(n in PERSON_WORDS) for n in seg_names] + [False])

    # 1) the drawn skeleton
    align_info = None
    line_src = "skeleton"
    if skeleton is not None:
        sk = skeleton.astype(bool)
        if sk.shape != (H, W):
            sk = thin(cv2.resize(sk.astype(np.uint8), (W, H), interpolation=cv2.INTER_NEAREST) > 0)
        line_src = "anyline"
    elif line_gray is not None:
        line_src = "anyline" if aligned else "qwen"
        if aligned:
            if line_gray.shape[:2] != (H, W):
                line_gray = cv2.resize(line_gray, (W, H), interpolation=cv2.INTER_AREA
                                       if line_gray.shape[1] > W else cv2.INTER_CUBIC)
            align_info = {"ok": True, "skipped": "anyline"}
        else:
            line_gray, align_info = align_page(line_gray, img_bgr, LINE_THRESHOLD)
        ln = line_gray < LINE_THRESHOLD
        if not (0.005 <= ln.mean() <= 0.35):
            ln = _seg_outline(seg)
            line_src = "sam"
        sk = thin(ln)
    else:
        sk = thin(_seg_outline(seg))
        line_src = "sam"
    if line_prob is None:
        line_prob = np.full((H, W), 0.6, np.float32)
    elif line_prob.shape != (H, W):
        line_prob = cv2.resize(line_prob, (W, H), interpolation=cv2.INTER_LINEAR)
    if line_prob.dtype == np.uint8:
        line_prob = line_prob.astype(np.float32) / 255.0

    # the picture frame closes every stroke that runs into the edge (a 1 px
    # corridor along the edge would join all the cells touching it)
    frame = np.zeros((H, W), bool)
    frame[0, :] = frame[-1, :] = frame[:, 0] = frame[:, -1] = True
    sk = sk | frame

    # 2) cells of the drawing, cut by SAM things (a thing border near a drawn
    #    line snaps onto the line, so no ghost strips)
    _n, cells = cv2.connectedComponents((~sk).astype(np.uint8), connectivity=4)
    seg_s = _snap_seg_to_line(seg, sk, cells, max(2, int(round(2.0 * s))))
    nseg = len(seg_names)
    code = cells.astype(np.int64) * (nseg + 1) + seg_s
    code[sk] = -1
    _u, inv = np.unique(code, return_inverse=True)
    piece_id = inv.reshape(H, W).astype(np.int32)
    piece_id[sk] = -1
    # connected pieces only (a SAM thing can cut a cell into several islands)
    pieces, n0 = _label_pieces(piece_id)
    t_cells = time.time()

    # 3) graph + merging
    valid = ~sk
    lab_safe = np.where(pieces >= 0, pieces, 0)
    area_px, cnt, sums = _region_stats(lab_safe, n0, lab_img, valid & (pieces >= 0))
    seg_of = _majority(lab_safe, n0, seg_s, nseg + 1)
    dt = cv2.distanceTransform((pieces >= 0).astype(np.uint8) & _not_border(pieces), cv2.DIST_L2, 3)
    width = np.zeros(n0)
    np.maximum.at(width, lab_safe.ravel(), dt.ravel() * 2.0)
    ea, eb, es = _pairs_across_line(pieces, sk, line_prob)
    da, db = _pairs_direct(pieces)
    edges = _collect_edges(ea, eb, es, da, db, n0)
    perim = np.zeros(n0)
    for (a, b), (sh, _st) in edges.items():
        perim[a] += sh
        perim[b] += sh
    edge_px = np.concatenate([lab_safe[0, :], lab_safe[-1, :], lab_safe[:, 0], lab_safe[:, -1]])
    perim += np.bincount(edge_px, minlength=n0)
    perim = np.maximum(perim, 1.0)
    width = np.maximum(width, 1.0)
    g = _Graph(n0, area_px, cnt, sums, seg_of, prot, width, perim, edges)

    # zones: hair locks and the background are coarser than face, skin, clothes
    seg_zone = np.full(nseg + 1, ZONE_PERSON, np.int64)
    in_person = np.bincount(seg[person].ravel(), minlength=nseg + 1) / np.maximum(
        np.bincount(seg.ravel(), minlength=nseg + 1), 1)
    for i, nm in enumerate(seg_names):
        if nm in HAIR_WORDS:
            seg_zone[i] = ZONE_HAIR
        elif nm not in PERSON_WORDS and in_person[i] < 0.5:
            seg_zone[i] = ZONE_BACK
    g.eager = np.array(ZONE_EAGER, np.float64)[seg_zone]
    base_min = max(60, int(area * AREA_MIN_FRAC))
    amin = np.where(prot, max(24, int(area * AREA_MIN_FRAC_PROT)),
                    (base_min * np.array(ZONE_AREA)[seg_zone]).astype(np.int64))
    wmin = np.where(prot, WIDTH_MIN_PROT * s, WIDTH_MIN * s)
    if min_px_override:
        amin = np.maximum(amin, min_px_override)
    g.merge_violators(amin, wmin)
    g.merge_slivers(SLIVER_W * s, SLIVER_ELONG)
    g.merge_zone(seg_zone == ZONE_HAIR, HAIR_MERGE_T, HAIR_LOCK_MAX * area)
    n_after_tap = g.count
    lo_n, hi_n = target or REGIONS_TARGET
    g.merge_cheapest(MERGE_COST_T, lo_n, hi_n, area_ref=float(area) * 0.002)
    g.merge_violators(amin, wmin)
    root = g.labels()
    _u, dense = np.unique(root, return_inverse=True)
    reg = np.where(pieces >= 0, dense[lab_safe], -1).astype(np.int32)
    t_merge = time.time()

    # 4) every pixel gets a region: line pixels join the nearest region
    full = _fill_lines(reg)
    # big areas whose tone really varies (lit / shaded skin, a dress, the sky)
    # are cut along smooth tone borders - more of them while the page is
    # still short of regions
    share_mult = np.array([np.inf if (nm in FACE_WORDS or nm in PROTECTED_WORDS or nm in HAIR_WORDS)
                           else SPLIT_SKIN_MULT if nm in SKIN_WORDS else 1.0 for nm in seg_names] + [1.0])
    full, n_split = _split_by_colour(full, lab_img, int(amin.min() * 4), SPLIT_SHARE, SPLIT_DE, s, seg, share_mult)
    for share in SPLIT_MORE:
        if int(full.max()) + 1 >= lo_n:
            break
        full, more = _split_by_colour(full, lab_img, int(amin.min() * 4), share, SPLIT_DE, s, seg, share_mult)
        n_split += more
    seg_min = np.maximum(amin * 0.6, amin.min()).astype(np.int64)
    full = _absorb_tiny(full, lab_img, seg_min, wmin, seg, nseg + 1)

    # 5) the drawing decides. Every region border (on the MTEED line, or a SAM
    #    cut / colour split) is traced and smoothed like a drawn stroke; then
    #    the regions are re-read from those borders, so what the player sees
    #    enclosed by dark lines is exactly one region with one number.
    bl = unstair(_crack(full) & ~frame)
    bl = smooth_skeleton(bl, SMOOTH_SIGMA * s) & ~frame
    _nc, comp = cv2.connectedComponents((~(bl | frame)).astype(np.uint8), connectivity=4)
    comp = comp.astype(np.int32) - 1
    full = _fill_lines(comp)
    full = _absorb_tiny(full, lab_img, seg_min, wmin, seg, nseg + 1)
    n = int(full.max()) + 1
    nb_diff = _multi_label(full, 1)
    sk_border = bl & nb_diff                       # a border left between one region is no border
    region_seg = _majority(full, n, seg, nseg + 1)
    reg_person = is_person_seg[region_seg] | (_majority(full, n, person.astype(np.int32), 2) == 1)
    # strokes inside a region: hair strands, folds, eyelids - on the figure only
    # (the background stays simplified)
    rb = max(2, int(round(1.5 * s)))
    near_b = cv2.dilate(sk_border.astype(np.uint8), np.ones((2 * rb + 1, 2 * rb + 1), np.uint8)).astype(bool)
    sk = sk & ~frame
    sk_detail = sk & ~near_b & reg_person[full]
    sk_detail = _remove_small(sk_detail, int(round(MIN_STROKE * s)))
    extra = sk_border & ~cv2.dilate(sk.astype(np.uint8), np.ones((5, 5), np.uint8)).astype(bool)
    sil = _silhouette(full, reg_person, sk_border)
    prot_px = prot[region_seg][full]
    fine = sk_border & cv2.dilate(prot_px.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool) & ~sil
    counts = np.bincount(full.ravel(), minlength=n).astype(np.int64)

    # 6) palette per object
    pal_lab, region_color, order_info = palette_per_object(full, n, lab_img, sk_border | sk_detail,
                                                           region_seg, seg_names, counts)
    pal_bgr = cv2.cvtColor(np.clip(pal_lab, 0, 255).reshape(1, -1, 3).astype(np.uint8),
                           cv2.COLOR_LAB2BGR).reshape(-1, 3)
    palette = [f"#{b[2]:02x}{b[1]:02x}{b[0]:02x}" for b in pal_bgr]

    # 7) label points: deepest interior point (pole of inaccessibility)
    points = _label_points(full, n)
    widths = np.array([p[2] * 2 for p in points])
    face_parts = {k: int(sum(1 for r in range(n) if seg_names[region_seg[r]] in ws) if region_seg.size else 0)
                  for k, ws in (("eyes", {"eyes", "eye", "iris", "pupil"}), ("eyebrows", {"eyebrows", "eyebrow"}),
                                ("lips", {"lips", "lip", "mouth"}))}
    face_box = _face_box(masks, H, W, pad=0.0)
    face_share = 0.0
    if face_box:
        y0, y1, x0, x1 = face_box
        face_share = round((y1 - y0) * (x1 - x0) / float(area), 4)
    metrics = {
        "regions": int(n), "colors": len(palette),
        "smallest_region_px": int(counts.min()), "median_region_px": int(np.median(counts)),
        "largest_region_share": round(float(counts.max()) / area, 3),
        "narrowest_region_px": round(float(widths.min()), 1),
        "tap_min_px": int(amin.min()), "tap_min_width": round(float(wmin.min()), 1),
        "regions_after_tap_merge": int(n_after_tap), "pieces_initial": int(n0), "colour_splits": int(n_split),
        "segments": seg_names, "face_parts": face_parts, "face_box_share": face_share,
        "line_source": line_src, "align": align_info,
        "line_px": {"border": int(sk_border.sum()), "detail": int(sk_detail.sum()),
                    "silhouette": int(sil.sum()), "border_off_line": int(extra.sum())},
        "seconds": {"cells": round(t_cells - t_start, 1), "merge": round(t_merge - t_cells, 1),
                    "total": round(time.time() - t_start, 1)},
    }
    metrics.update(verdict(metrics))
    return {"labels": full, "region_color": region_color, "palette": palette, "palette_lab": pal_lab,
            "points": points, "counts": counts, "seg": seg, "seg_names": seg_names, "region_seg": region_seg,
            "line": cv2.dilate((sk_border | sk_detail).astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool),
            "sk_border": sk_border, "sk_detail": sk_detail, "sk_sil": sil, "sk_fine": fine, "metrics": metrics}


def verdict(m: dict) -> dict:
    """PASS/FAIL against the quality bar; every failed check is named."""
    fails = []
    if not GOOD_REGIONS[0] <= m["regions"] <= GOOD_REGIONS[1]:
        fails.append(f"regions {m['regions']} outside {GOOD_REGIONS[0]}-{GOOD_REGIONS[1]}")
    if not GOOD_COLORS[0] <= m["colors"] <= GOOD_COLORS[1]:
        fails.append(f"colours {m['colors']} outside {GOOD_COLORS[0]}-{GOOD_COLORS[1]}")
    if m["largest_region_share"] >= LARGEST_OK:
        fails.append(f"largest region {m['largest_region_share']:.0%} >= {LARGEST_OK:.0%}")
    if m["smallest_region_px"] < m["tap_min_px"] * 0.999:
        fails.append(f"region of {m['smallest_region_px']} px below tap size {m['tap_min_px']}")
    if m["narrowest_region_px"] < m["tap_min_width"] * 0.999:
        fails.append(f"region {m['narrowest_region_px']} px wide below {m['tap_min_width']}")
    fp = m.get("face_parts") or {}
    if m.get("face_box_share", 0) >= 0.012:            # a face big enough to need its parts
        for k in ("eyes", "lips"):
            if fp.get(k, 0) < 1:
                fails.append(f"no {k} region on a {m['face_box_share']:.1%} face")
    return {"verdict": "pass" if not fails else "fail", "fails": fails}


def _label_pieces(piece_id: np.ndarray) -> tuple[np.ndarray, int]:
    """Connected components of every value of an id image (-1 = background),
    4-connected, in one pass: an id change counts as a wall."""
    H, W = piece_id.shape
    out = np.full((H, W), -1, np.int32)
    n_ids = int(piece_id.max()) + 1
    if n_ids <= 0:
        return out, 0
    valid = piece_id >= 0
    flat = piece_id[valid]
    ys, xs = np.nonzero(valid)
    # bounding boxes per id
    y0 = np.full(n_ids, H, np.int64)
    y1 = np.zeros(n_ids, np.int64)
    x0 = np.full(n_ids, W, np.int64)
    x1 = np.zeros(n_ids, np.int64)
    np.minimum.at(y0, flat, ys)
    np.maximum.at(y1, flat, ys)
    np.minimum.at(x0, flat, xs)
    np.maximum.at(x1, flat, xs)
    nxt = 0
    for i in range(n_ids):
        if y1[i] < y0[i]:
            continue
        sub = piece_id[y0[i]:y1[i] + 1, x0[i]:x1[i] + 1] == i
        n, cc = cv2.connectedComponents(sub.astype(np.uint8), connectivity=4)
        o = out[y0[i]:y1[i] + 1, x0[i]:x1[i] + 1]
        o[sub] = cc[sub] - 1 + nxt
        nxt += n - 1
    return out, nxt


def _not_border(pieces: np.ndarray) -> np.ndarray:
    """1 where the pixel's right/down neighbour is the same piece (for the
    distance transform that measures how wide a piece is)."""
    e = np.ones(pieces.shape, np.uint8)
    e[:, :-1][pieces[:, :-1] != pieces[:, 1:]] = 0
    e[:-1, :][pieces[:-1, :] != pieces[1:, :]] = 0
    e[:, 1:][pieces[:, 1:] != pieces[:, :-1]] = 0
    e[1:, :][pieces[1:, :] != pieces[:-1, :]] = 0
    return e


def _collect_edges(ea, eb, es, da, db, n):
    lo1, hi1 = np.minimum(ea, eb).astype(np.int64), np.maximum(ea, eb).astype(np.int64)
    lo2, hi2 = np.minimum(da, db).astype(np.int64), np.maximum(da, db).astype(np.int64)
    keys = np.concatenate([lo1 * n + hi1, lo2 * n + hi2])
    strength = np.concatenate([es.astype(np.float64), np.zeros(len(lo2))])
    # across-line pairs are counted from 4 directions; halve so a 1 px line
    # step ~ 1 unit of shared border like a direct neighbour step
    weight = np.concatenate([np.full(len(lo1), 0.5), np.ones(len(lo2))])
    if len(keys) == 0:
        return {}
    uk, inv = np.unique(keys, return_inverse=True)
    sh = np.bincount(inv, weights=weight)
    st = np.bincount(inv, weights=strength * weight)
    out = {}
    for k, a_sh, a_st in zip(uk.tolist(), sh.tolist(), st.tolist()):
        if a_sh < 1.0:
            continue                       # touching only at a line junction corner
        out[(k // n, k % n)] = (a_sh, a_st)
    return out


def _fill_lines(reg: np.ndarray) -> np.ndarray:
    hole = reg < 0
    if not hole.any():
        return reg
    _d, idx = cv2.distanceTransformWithLabels(hole.astype(np.uint8), cv2.DIST_L2, 3,
                                              labelType=cv2.DIST_LABEL_PIXEL)
    flat = np.zeros(idx.max() + 1, np.int32)
    flat[idx[~hole]] = reg[~hole]
    return np.where(hole, flat[idx], reg).astype(np.int32)


_CROSS = cv2.getStructuringElement(cv2.MORPH_CROSS, (3, 3))


def _absorb_tiny(labels: np.ndarray, lab_img: np.ndarray, min_px, min_w, seg: np.ndarray | None = None,
                 nseg: int = 0) -> np.ndarray:
    """Safety net after filling/splitting/re-reading: islands below tap size
    (area or width; per SAM thing when min_px/min_w are arrays indexed by
    `seg`) join the neighbour with the longest shared border and most
    similar colour."""
    _n, lab = _relabel(labels)
    per_seg = seg is not None and np.ndim(min_px) > 0
    for _ in range(12):
        n = lab.max() + 1
        counts = np.bincount(lab.ravel(), minlength=n)
        dt = cv2.distanceTransform(_not_border(lab), cv2.DIST_L2, 3)
        wid = np.zeros(n)
        np.maximum.at(wid, lab.ravel(), dt.ravel() * 2.0)
        if per_seg:
            rs = _majority(lab, n, seg, nseg)
            mp, mw = np.asarray(min_px)[rs], np.asarray(min_w)[rs]
        else:
            mp, mw = float(np.min(min_px)), float(np.min(min_w))
        bad = np.where((counts < mp) | (wid < mw * 0.999))[0]
        if len(bad) == 0:
            break
        means = np.stack([np.bincount(lab.ravel(), weights=lab_img[..., c].ravel(), minlength=n)
                          / np.maximum(counts, 1) for c in range(3)], 1)
        H, W = lab.shape
        for i in bad[np.argsort(counts[bad])]:
            ys, xs = np.nonzero(lab == i)
            if len(ys) == 0:
                continue
            y0, y1 = max(ys.min() - 1, 0), min(ys.max() + 2, H)
            x0, x1 = max(xs.min() - 1, 0), min(xs.max() + 2, W)
            win = lab[y0:y1, x0:x1]
            me = win == i
            # 4-neighbours only: a region touching just at a corner would get
            # an island it is not connected to (relabel splits it off again)
            ring = cv2.dilate(me.astype(np.uint8), _CROSS).astype(bool) & ~me
            nb = win[ring]
            nb = nb[nb != i]
            if len(nb) == 0:
                continue
            cand, cnt = np.unique(nb, return_counts=True)
            ok_c = ~np.isin(cand, bad)                 # rather join a region that is already fine
            score = (cnt / cnt.max() - 0.02 * np.array([_delta_e(means[i], means[c]) for c in cand])
                     + 0.6 * ok_c)
            win[me] = cand[int(np.argmax(score))]
        lab = _relabel(lab)[1]
    return lab


def _crack(labels: np.ndarray) -> np.ndarray:
    e = np.zeros(labels.shape, bool)
    e[:, 1:] |= labels[:, 1:] != labels[:, :-1]
    e[1:, :] |= labels[1:, :] != labels[:-1, :]
    return e


def _multi_label(labels: np.ndarray, r: int) -> np.ndarray:
    """True where the (2r+1)^2 window holds more than one label."""
    k = np.ones((2 * r + 1, 2 * r + 1), np.uint8)
    lab32 = labels.astype(np.float32)
    mx = cv2.dilate(lab32, k)
    mn = cv2.erode(lab32, k)
    return mx != mn


def _silhouette(labels: np.ndarray, reg_person: np.ndarray, border_px: np.ndarray) -> np.ndarray:
    """Border pixels between a person region and a background region - the
    figure's outline, drawn boldest like the reference page."""
    pm = reg_person[labels]
    k = np.ones((3, 3), np.uint8)
    near_p = cv2.dilate(pm.astype(np.uint8), k).astype(bool)
    near_b = cv2.dilate((~pm).astype(np.uint8), k).astype(bool)
    return border_px & near_p & near_b


def _snap_seg_to_line(seg: np.ndarray, line: np.ndarray, cells: np.ndarray, px: int) -> np.ndarray:
    """SAM borders within `px` of a drawn line move onto the line (filled from
    the same cell), so the line - not SAM's wobbly edge - is the border."""
    dt = cv2.distanceTransform((~line).astype(np.uint8), cv2.DIST_L2, 3)
    band = dt <= px
    bad = _crack(seg) & band & ~line
    if not bad.any():
        return seg
    fill = cv2.dilate(bad.astype(np.uint8), np.ones((2 * px + 1, 2 * px + 1), np.uint8)).astype(bool) & band & ~line
    if not fill.any():
        return seg
    unknown = fill | line
    _d, idx = cv2.distanceTransformWithLabels(unknown.astype(np.uint8), cv2.DIST_L2, 3,
                                              labelType=cv2.DIST_LABEL_PIXEL)
    src = ~unknown
    seg_flat = np.zeros(idx.max() + 1, np.int32)
    cell_flat = np.zeros(idx.max() + 1, np.int32)
    seg_flat[idx[src]] = seg[src]
    cell_flat[idx[src]] = cells[src]
    take = fill & (cell_flat[idx] == cells)
    return np.where(take, seg_flat[idx], seg)


def _seg_outline(seg: np.ndarray, thick: int = 3) -> np.ndarray:
    """Emergency outline from the SAM segment borders (no drawn page)."""
    sm = cv2.medianBlur(seg.astype(np.uint16), 5).astype(np.int32)
    out = cv2.dilate(_crack(sm).astype(np.uint8), np.ones((thick, thick), np.uint8)).astype(bool)
    f = thick + 2
    out[:f, :] = out[-f:, :] = False
    out[:, :f] = out[:, -f:] = False
    return out


def sam_outline(seg: np.ndarray, thick: int = 3) -> np.ndarray:
    return _seg_outline(seg, thick)


def _label_points(labels: np.ndarray, n: int):
    """(x, y, radius) per region: the interior point farthest from the border."""
    H, W = labels.shape
    dt = cv2.distanceTransform(np.pad(_not_border(labels), 1), cv2.DIST_L2, 5)[1:-1, 1:-1]
    flat = labels.ravel()
    order = np.lexsort((-dt.ravel(), flat))
    first = np.ones(len(flat), bool)
    first[1:] = flat[order][1:] != flat[order][:-1]
    best = order[first]
    pts = [None] * n
    for p in best:
        r = int(flat[p])
        pts[r] = (int(p % W), int(p // W), float(dt.ravel()[p]))
    return pts


def palette_per_object(labels, n, lab_img, line, region_seg, seg_names, counts, target: int | None = None):
    """Numbers run object by object (face parts, face, hair, skin, clothes ...
    background last); inside an object, k-means over the region mean colours
    (area weighted), near-duplicates fused, dark -> light. 30-90 colours."""
    keep = (~line).ravel().astype(np.float64)
    flat = labels.ravel()
    kept = np.bincount(flat, weights=keep, minlength=n)
    means = np.stack([np.bincount(flat, weights=lab_img[..., c].ravel() * keep, minlength=n)
                      / np.maximum(kept, 1) for c in range(3)], 1)
    # lines-only regions (none expected) fall back to all pixels
    allm = np.stack([np.bincount(flat, weights=lab_img[..., c].ravel(), minlength=n)
                     / np.maximum(counts, 1) for c in range(3)], 1)
    means = np.where(kept[:, None] > 0, means, allm)
    nseg = len(seg_names)
    tier_order = [i for i in range(nseg)]
    objs = [s for s in tier_order if (region_seg == s).any()]
    if target is None:
        target = int(np.clip(round(n / 4.2), PALETTE_RANGE[0] + 2, PALETTE_RANGE[1] - 6))
    # colour budget per object ~ regions^0.7 x colour spread
    weight = []
    for o in objs:
        regs = np.where(region_seg == o)[0]
        spread = float(np.sqrt(((means[regs] - means[regs].mean(0)) ** 2).sum(1).mean())) if len(regs) > 1 else 0.0
        weight.append((len(regs) ** 0.7) * (0.5 + min(spread, 40.0) / 20.0))
    weight = np.array(weight, np.float64)
    budget = np.maximum(1, np.round(weight / max(weight.sum(), 1e-6) * target)).astype(int)
    centres, owner = [], []
    color_of = np.zeros(n, np.int32)
    for o, kb in zip(objs, budget):
        regs = np.where(region_seg == o)[0]
        pts = means[regs].astype(np.float32)
        k = int(min(kb, len(regs)))
        if k > 1:
            rep = np.clip(np.round(np.sqrt(counts[regs] / counts[regs].max()) * 6), 1, 6).astype(int)
            _l, cen = _kmeans(np.repeat(pts, rep, axis=0), k, attempts=3)
        else:
            cen = pts.mean(0, keepdims=True)
        kept_c = []
        for c in sorted(cen.tolist(), key=lambda c: c[0]):
            c = np.array(c, np.float32)
            if all(_delta_e(c, kc) >= 4.0 for kc in kept_c):
                kept_c.append(c)
        d = np.linalg.norm(pts[:, None, :] - np.array(kept_c)[None, :, :], axis=2)
        pick = d.argmin(1)
        used = sorted(set(pick.tolist()))
        remap = {u: i for i, u in enumerate(used)}
        base = len(centres)
        # final centre = mean of the regions that use it
        for u in used:
            sel = regs[pick == u]
            w = counts[sel].astype(np.float64)
            centres.append((means[sel] * w[:, None]).sum(0) / w.sum())
            owner.append(o)
        color_of[regs] = base + np.array([remap[p] for p in pick])
    cen = np.array(centres, np.float64)
    owner = np.array(owner)
    # too many: fuse the closest pair (same object first)
    while len(cen) > PALETTE_RANGE[1]:
        d = np.linalg.norm(cen[:, None, :] - cen[None, :, :], axis=2)
        np.fill_diagonal(d, np.inf)
        same = owner[:, None] == owner[None, :]
        d = np.where(same, d, d * 1.5)
        i, j = np.unravel_index(np.argmin(d), d.shape)
        a, b = min(i, j), max(i, j)
        cen[a] = (cen[a] + cen[b]) / 2
        color_of[color_of == b] = a
        color_of[color_of > b] -= 1
        cen = np.delete(cen, b, axis=0)
        owner = np.delete(owner, b)
    return cen.astype(np.float32), color_of, {"objects": [seg_names[o] for o in objs]}


# ----------------------------------------------------------------- output
def _font(px: int):
    """A TrueType face for the numbers (falls back to PIL's default)."""
    from PIL import ImageFont  # noqa: WPS433
    for f in (_setting("hot_cbn.font", "HOT_CBN_FONT", ""), "arial.ttf", "Arial.ttf", "segoeui.ttf",
              "DejaVuSans.ttf", "/System/Library/Fonts/Supplemental/Arial.ttf",
              "/System/Library/Fonts/Helvetica.ttc", "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"):
        if not f:
            continue
        try:
            return ImageFont.truetype(f, px)
        except Exception:
            continue
    return ImageFont.load_default()


def _stroke_alpha(sk: np.ndarray, width: float, sigma: float = 0.0, ss: int = 2) -> np.ndarray:
    """Anti-aliased strokes along a 1 px skeleton (0..1): traced into
    polylines, smoothed (sub-pixel, no pixel stairs), drawn with round joints
    at `ss` x supersampling and area-downsampled - reads like an inked line."""
    H, W = sk.shape
    if not sk.any():
        return np.zeros((H, W), np.float32)
    canvas = np.zeros((H * ss, W * ss), np.uint8)
    th = max(1, int(round(width * ss)))
    shift = 3
    one = float(1 << shift)
    polys, closed_flags = [], []
    for pts, closed in trace_chains(sk):
        if len(pts) == 1:
            y, x = pts[0]
            cv2.circle(canvas, (int(round(((x + 0.5) * ss - 0.5) * one)), int(round(((y + 0.5) * ss - 0.5) * one))),
                       int(round(th / 2.0 * one)), 255, -1, cv2.LINE_AA, shift)
            continue
        pts = smooth_chain(pts, closed, sigma)
        xy = np.round(((pts[:, ::-1] + 0.5) * ss - 0.5) * one).astype(np.int32).reshape(-1, 1, 2)
        polys.append(xy)
        closed_flags.append(closed)
    for xy, cl in zip(polys, closed_flags):
        cv2.polylines(canvas, [xy], cl, 255, th, cv2.LINE_AA, shift)
    return cv2.resize(canvas, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32) / 255.0


def render_lines(res: dict, H: int, W: int, base: np.ndarray) -> np.ndarray:
    if res.get("render") is not None:              # a builder with its own pens (hot_cbn_regions)
        return res["render"](base)
    s = min(H, W) / 720.0
    out = base.astype(np.float32)
    fine = res.get("sk_fine")
    if fine is None:
        fine = np.zeros((H, W), bool)
    layers = ((res["sk_detail"], W_DETAIL * s, INK_DETAIL),
              (res["sk_border"] & ~res["sk_sil"] & ~fine, W_BORDER * s, INK_BORDER),
              (fine, W_FINE * s, INK_BORDER),
              (res["sk_sil"], W_SIL * s, INK_BORDER))
    for sk, w, ink in layers:
        a = res.setdefault("_alpha", {}).get(round(w, 3))
        if a is None:
            a = _stroke_alpha(sk, w, 0.8 * s)
            res["_alpha"][round(w, 3)] = a
        a = a[..., None]
        out = out * (1 - a) + np.array(ink, np.float32)[None, None, :] * a
    return np.clip(out, 0, 255).astype(np.uint8)


def draw_numbers(page_bgr: np.ndarray, res: dict) -> np.ndarray:
    """Numbers sized to fit: the biggest em size whose text box fits the
    region's inscribed circle, between a readable minimum and a cap."""
    from PIL import Image, ImageDraw  # noqa: WPS433
    H, W = page_bgr.shape[:2]
    s = min(H, W) / 720.0
    em_min, em_max = int(round(NUM_EM_MIN * s)), int(round(NUM_EM_MAX_FRAC * W))
    im = Image.fromarray(cv2.cvtColor(page_bgr, cv2.COLOR_BGR2RGB))
    dr = ImageDraw.Draw(im)
    fonts: dict = {}
    sizes = []
    em_per = res.get("em_min")                      # per-region minimum (face parts smaller)
    for r, (x, y, rad) in enumerate(res["points"]):
        txt = str(int(res["region_color"][r]) + 1)
        e0 = int(round(em_per[r])) if em_per is not None else em_min
        lo, hi, best = e0, em_max, e0
        while lo <= hi:                                      # binary search the em size
            mid = (lo + hi) // 2
            f = fonts.get(mid) or fonts.setdefault(mid, _font(mid))
            x0, y0, x1, y1 = dr.textbbox((0, 0), txt, font=f)
            tw, th = x1 - x0, y1 - y0
            if (tw * tw + th * th) ** 0.5 / 2.0 <= rad * 0.86:
                best, lo = mid, mid + 1
            else:
                hi = mid - 1
        f = fonts.get(best) or fonts.setdefault(best, _font(best))
        x0, y0, x1, y1 = dr.textbbox((0, 0), txt, font=f)
        dr.text((x - (x1 + x0) / 2.0, y - (y1 + y0) / 2.0), txt, font=f, fill=NUM_INK[::-1])
        sizes.append(best)
    res["metrics"]["number_em_px"] = {"min": int(min(sizes)) if sizes else 0,
                                      "max": int(max(sizes)) if sizes else 0}
    return cv2.cvtColor(np.asarray(im), cv2.COLOR_RGB2BGR)


def write_asset(img_bgr: np.ndarray, res: dict, out: Path, meta: dict, reveal: bool = True,
                source_name: str = "00_source.png", extras: bool = True) -> dict:
    out.mkdir(parents=True, exist_ok=True)
    H, W = img_bgr.shape[:2]
    labels, rc, pal = res["labels"], res["region_color"], res["palette"]
    n = int(labels.max()) + 1
    if source_name.endswith(".jpg"):
        if not (out / source_name).exists():
            cv2.imwrite(str(out / source_name), img_bgr, [cv2.IMWRITE_JPEG_QUALITY, 95])
    else:
        cv2.imwrite(str(out / source_name), img_bgr)

    white = np.full((H, W, 3), 255, np.uint8)
    page = render_lines(res, H, W, white)
    cv2.imwrite(str(out / "05_lineart.png"), page)
    grey = np.empty((H, W, 3), np.uint8)
    grey[:] = PAGE_GREY
    numbered = draw_numbers(render_lines(res, H, W, grey), res)
    cv2.imwrite(str(out / "04_numbered.png"), numbered)

    idmap = np.zeros((H, W, 3), np.uint8)
    idmap[..., 2] = (labels >> 16) & 255
    idmap[..., 1] = (labels >> 8) & 255
    idmap[..., 0] = labels & 255
    cv2.imwrite(str(out / "02_regions.png"), idmap)

    pal_rgb = [[int(p[1:3], 16), int(p[3:5], 16), int(p[5:7], 16)] for p in pal]
    counts = res["counts"]
    ys, xs = np.indices((H, W))
    cy = np.bincount(labels.ravel(), weights=ys.ravel(), minlength=n) / np.maximum(counts, 1)
    cx = np.bincount(labels.ravel(), weights=xs.ravel(), minlength=n) / np.maximum(counts, 1)
    seg_names, region_seg = res["seg_names"], res["region_seg"]
    palette_doc = {
        "width": W, "height": H, "id_encoding": "id = R*65536 + G*256 + B (02_regions.png)",
        "colors": [{"index": i + 1, "rgb": c, "hex": pal[i]} for i, c in enumerate(pal_rgb)],
        "regions": [{"id": r, "color": int(rc[r]) + 1, "rgb": pal_rgb[int(rc[r])], "area": int(counts[r]),
                     "centroid": [round(float(cx[r]), 1), round(float(cy[r]), 1)],
                     "label_at": [res["points"][r][0], res["points"][r][1]],
                     "label_radius": round(res["points"][r][2], 1), "thing": seg_names[int(region_seg[r])]}
                    for r in range(n)]}
    (out / "palette.json").write_text(json.dumps(palette_doc, indent=1), encoding="utf-8")
    (out / "05_lineart.svg").write_text(lineart_svg(res["line"]), encoding="utf-8")

    files = [source_name, "02_regions.png", "04_numbered.png", "05_lineart.png", "05_lineart.svg",
             "palette.json", "asset.json"]
    if extras:
        finished = img_bgr.copy()
        finished = render_lines(res, H, W, finished)
        cv2.imwrite(str(out / "03_preview.png"), finished)
        over = segments_overlay(img_bgr, res["seg"], res["seg_names"], seed=3, scale=0.5 * min(H, W) / 720.0)
        cv2.imwrite(str(out / "01_segments.png"), over)
        files += ["01_segments.png", "03_preview.png"]
    data = {**meta, "width": W, "height": H,
            "palette": [{"id": i + 1, "hex": p} for i, p in enumerate(pal)],
            "regions": [{"id": r, "color": int(rc[r]) + 1, "area": int(counts[r]),
                         "label_at": [res["points"][r][0], res["points"][r][1]], "labeled": True}
                        for r in range(n)],
            "metrics": res["metrics"], "files": files}
    if reveal:
        reveal_video(img_bgr, res, page, out / "06_reveal.mp4")
        data["files"].append("06_reveal.mp4")
    (out / "asset.json").write_text(json.dumps(data, indent=1), encoding="utf-8")
    return data


def lineart_svg(line: np.ndarray, eps: float = 0.6) -> str:
    """The line mask as vector fills (outer contours minus holes, even-odd)."""
    H, W = line.shape
    cs, _h = cv2.findContours(line.astype(np.uint8), cv2.RETR_CCOMP, cv2.CHAIN_APPROX_SIMPLE)
    d = []
    for c in cs:
        c = cv2.approxPolyDP(c, eps, True).reshape(-1, 2)
        if len(c) < 3:
            continue
        d.append("M" + " L".join(f"{x} {y}" for x, y in c) + "Z")
    return (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {W} {H}" width="{W}" height="{H}">'
            f'<path fill="#000" fill-rule="evenodd" d="{" ".join(d)}"/></svg>')


def reveal_video(img_bgr: np.ndarray, res: dict, page: np.ndarray, dest: Path) -> None:
    """Line art -> regions fill in palette order -> finished picture."""
    ff = shutil.which("ffmpeg")
    if not ff:
        print("  ffmpeg missing - no reveal video")
        return
    labels, rc, line = res["labels"], res["region_color"], res["line"]
    H0, W0 = img_bgr.shape[:2]
    if max(H0, W0) > REVEAL_MAX_SIDE:
        f = REVEAL_MAX_SIDE / max(H0, W0)
        W, H = int(round(W0 * f)) // 2 * 2, int(round(H0 * f)) // 2 * 2
        img_bgr = cv2.resize(img_bgr, (W, H), interpolation=cv2.INTER_AREA)
        page = cv2.resize(page, (W, H), interpolation=cv2.INTER_AREA)
        labels = cv2.resize(labels.astype(np.int32), (W, H), interpolation=cv2.INTER_NEAREST)
    H, W = img_bgr.shape[:2]
    total = REVEAL_SECONDS * REVEAL_FPS
    hold_in, hold_out = int(0.6 * REVEAL_FPS), int(1.2 * REVEAL_FPS)
    fill_frames = total - hold_in - hold_out
    order = sorted(range(labels.max() + 1), key=lambda r: (int(rc[r]), -int(res["counts"][r])))
    filled = np.zeros((H, W), bool)
    tmp = dest.with_suffix(".tmp.mp4")
    proc = subprocess.Popen(
        [ff, "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "bgr24", "-s", f"{W}x{H}",
         "-r", str(REVEAL_FPS), "-i", "-", "-c:v", "libx264", "-pix_fmt", "yuv420p", "-crf", "20",
         "-vf", "scale=trunc(iw/2)*2:trunc(ih/2)*2", str(tmp)], stdin=subprocess.PIPE)
    per_frame = max(1, int(np.ceil(len(order) / fill_frames)))
    pos = 0
    for f in range(total):
        if hold_in <= f < hold_in + fill_frames:
            for r in order[pos:pos + per_frame]:
                filled |= labels == r
            pos += per_frame
        frame = img_bgr if f >= hold_in + fill_frames + hold_out // 2 else np.where(filled[..., None], img_bgr, page)
        proc.stdin.write(np.ascontiguousarray(frame, dtype=np.uint8).tobytes())
    proc.stdin.close()
    proc.wait()
    if tmp.exists():
        tmp.replace(dest)
        print(f"  reveal video -> {dest.name}")


# ------------------------------------------------------------------- main
def line_layer(img_bgr: np.ndarray, masks, device: str = "") -> tuple[np.ndarray, np.ndarray, dict]:
    """(skeleton, probability, info) for one picture - the AnyLine stage."""
    H, W = img_bgr.shape[:2]
    masks = fit_masks(masks or [], H, W)
    prob, info = line_probability(img_bgr, masks, device)
    person = person_mask(masks, H, W)
    fb = info.get("face_box")
    sk, cinfo = clean_lines(prob, person if person.any() else None, fb, min(H, W) / 720.0)
    info.update(cinfo)
    return sk, prob, info


def run_one(source: Path | None, subject: str, aspect: str, seed: int | None = None,
            lineart: str = "anyline") -> dict:
    aspect = ASPECT_ALIASES.get(aspect, aspect)
    slug = slugify(source.stem if source else subject)
    slug = ("src_" if source else f"{aspect.replace(':', 'x')}_") + slug
    out = OUT_ROOT / slug
    out.mkdir(parents=True, exist_ok=True)
    print(f"\n=== {slug}")
    gen = out / "_gen.png"                    # generation size: SAM runs on this
    if source:
        img = cv2.imread(str(source))
        if img is None:
            raise RuntimeError(f"cannot read {source}")
        cv2.imwrite(str(gen), img)
    elif not gen.exists():
        zimage(subject, gen, aspect, seed)
    src = out / "00_source.png"               # asset size (x2): what the player colours
    if not src.exists():
        upscale(gen, src)
    img = cv2.imread(str(src))
    found = discover_concepts(gen, prompt=DISCOVER_PROMPT_HOT)
    print(f"  vision model found {len(found)}: {', '.join(found[:18])}{' ...' if len(found) > 18 else ''}")
    concepts = list(dict.fromkeys(CONCEPTS_CORE + found + ["sky", "wall", "floor"]))
    masks = segment(gen, concepts)
    masks = merge_face_parts(masks, face_part_masks(img, masks, out))
    t0 = time.time()
    if lineart == "anyline":
        sk, prob, _info = line_layer(img, masks)
        res = build(img, None, masks, skeleton=sk, line_prob=prob)
    elif lineart == "qwen":
        la_path = out / "_qwen_lineart.png"
        if not la_path.exists():
            qwen_lineart(gen, la_path)
        res = build(img, cv2.imread(str(la_path), cv2.IMREAD_GRAYSCALE), masks)
    else:
        res = build(img, None, masks)
    data = write_asset(img, res, out, {"subject": subject, "source": str(source) if source else "",
                                       "aspect": aspect, "flow": "hot_cbn"})
    m = res["metrics"]
    print(f"  build {time.time() - t0:.0f}s -> {m['regions']} regions, {m['colors']} colors, "
          f"min {m['smallest_region_px']} px, largest {m['largest_region_share']:.0%} -> {m['verdict'].upper()}   ({out})")
    return data


def main() -> int:
    for s in (sys.stdout, sys.stderr):
        try:
            s.reconfigure(encoding="utf-8", errors="replace")
        except Exception:
            pass
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--source", type=Path)
    ap.add_argument("--subject", default="")
    ap.add_argument("--aspect", choices=list(SIZES) + list(ASPECT_ALIASES), default="2:3")
    ap.add_argument("--seed", type=int)
    ap.add_argument("--matrix", action="store_true")
    ap.add_argument("--anyline", action="store_true", help="only write the AnyLine line page (AGB stage C)")
    ap.add_argument("--out", type=Path, help="--anyline output")
    ap.add_argument("--masks", type=Path, help="masks.npz for --anyline (optional)")
    ap.add_argument("--device", default="", choices=["", "cpu", "cuda"])
    ap.add_argument("--lineart", choices=["anyline", "qwen", "sam"], default="anyline")
    a = ap.parse_args()
    if a.anyline:
        if not a.source or not a.out:
            ap.error("--anyline needs --source and --out")
        anyline_lineart(a.source, a.out, a.masks, a.device)
        return 0
    OUT_ROOT.mkdir(parents=True, exist_ok=True)
    jobs = [(None, s, asp) for asp, s in MATRIX] if a.matrix else [(a.source, a.subject, a.aspect)]
    results = []
    for source, subject, aspect in jobs:
        try:
            results.append(run_one(source, subject, aspect, a.seed, a.lineart))
        except Exception as e:
            print(f"  FAILED: {e}")
            results.append({"subject": subject, "source": str(source or ""), "error": str(e)[:300]})
    (OUT_ROOT / "_last_run.json").write_text(json.dumps(results, indent=1), encoding="utf-8")
    return 0


if __name__ == "__main__":
    sys.exit(main())
