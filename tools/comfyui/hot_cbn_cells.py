"""Hot CBN cells builder (round 4, 2026-12-05): the September method, made strict.

The live levels that look right came from a drawn page: Qwen Image Edit 2511
redraws the picture as a colouring page, cbn_align registers it onto the
source, and the regions are the closed cells of that drawing. Round 3 of this
builder re-stroked the page (gap closures drawn as ticks, borders and details
in two pens, ink fills hollowed in the face) and a strict look review failed it
for exactly that: blob eyes, moustache dashes, ticked hair outlines, ladder
rungs. Round 4:

  1. ink      the Qwen page is scaled x2, registered onto the source
              (cbn_align), thresholded and cleaned. THE PAGE'S OWN STROKES ARE
              THE VISIBLE LINE LAYER, all in one black pen (anti-aliased edge
              only); nothing is re-stroked. Only big solid fills outside the
              face (a black bikini, a dark hair mass) are hollowed to a rim.
  2. verify   every background stroke (outside the person) is checked against
              the source: a stretch where the source is smooth on both sides
              (a sky line, a cloud on a plain wall, curtain drips, a phantom
              bag) is an invention of Qwen's and is dropped.
  3. cells    trapped-ball fill on the HIDDEN ids ink (visible strokes + short
              gap closures + frame carry + short strand links): a stroke that
              almost closes still closes a cell, but the closure is never drawn.
  4. things   SAM 3.1 instances (whole picture + zoomed face crop) give every
              cell a thing and a class. SAM never cuts a cell.
  5. merges   a border survives only on a drawn line (short openings allowed);
              one region per eye / brow, one face skin, one region per bare
              skin area; same-thing islands merged; hair into 15-40 locks along
              drawn strands; slivers narrower than ~14 px and islands under
              ~450 px (at 1664) folded into a neighbour; at most 420 regions.
  6. colour   where the flat cel-shaded source has a strong HUE edge that Qwen
              skipped (towel / umbrella stripes, checker tiles, cloud shapes on
              a big sky) the edge is drawn as a real line in the page's pen.
  7. palette  per thing (hot_cbn.palette_per_object), numbers at the point
              farthest from any border or stroke.

quick_score() rates a raw Qwen page against its picture (closed cells after the
invented-line check, biggest plain cell) so a level can pick its composition
among several seeds at generation time.

All numpy / cv2 / scipy.ndimage. Entry point: build(img, page_gray, masks, parts).
"""
from __future__ import annotations

import heapq
import time

import cv2
import numpy as np
from scipy import ndimage as ndi

import hot_cbn as hc
from cbn_align import align_page

REF = 1664.0                     # px constants below are at this short side (x2 of a 832 px generation)

C_FP, C_FACE, C_SKIN, C_HAIR, C_GARM, C_OBJ, C_FIG, C_BG = range(8)
CLASS_NAMES = ("facepart", "face", "skin", "hair", "garment", "object", "figure", "background")
FIGURE = (C_FP, C_FACE, C_SKIN, C_HAIR, C_GARM, C_FIG)

EYE_WORDS = {"eyes", "eye", "iris", "pupil", "eyebrows", "eyebrow"}            # one region per instance
LIP_WORDS = {"lips", "lip", "upper lip", "lower lip", "mouth", "teeth"}          # drawn cells kept
FP_WORDS = EYE_WORDS | LIP_WORDS
FACE_WORDS = {"face", "nose"}
SKIN_PARTS = {"arm", "arms", "leg", "legs", "hand", "hands", "fingers", "neck", "torso", "shoulder", "shoulders",
              "chest", "belly", "stomach", "thigh", "thighs", "knee", "knees", "foot", "feet", "ear", "ears",
              "back", "waist", "abdomen"}
SKIN_GENERIC = {"skin", "body", "bare skin"}
HAIR_WORDS = set(hc.HAIR_WORDS) | {"hairstyle", "long hair", "curly hair", "wavy hair", "box braids", "updo",
                                   "hair bun", "locks"}
FIG_WORDS = {"woman", "person", "girl", "lady", "model"}
SKIP_WORDS = {"head", "scene", "image", "picture", "background scene"}
BG_WORDS = set(hc.BACKDROP_WORDS) | {"background", "backdrop", "sky", "sea", "ocean", "water", "pool", "beach",
                                     "sand", "wall", "walls", "floor", "ground", "grass", "field", "meadow",
                                     "road", "highway", "street", "hills", "hill", "mountain", "mountains",
                                     "desert", "forest", "trees", "tree", "clouds", "cloud", "horizon",
                                     "sunset", "city", "skyline", "buildings", "building", "deck", "carpet",
                                     "curtain", "fence", "hedge", "hedges", "bushes", "vineyard", "vines",
                                     "rocks", "waterfall", "room", "window", "ceiling", "awning", "tiles",
                                     "pool water", "lake", "river", "garden", "path", "stage", "tent"}
JEWEL_WORDS = {"earring", "earrings", "necklace", "bracelet", "ring", "choker", "pendant", "jewelry",
               "jewellery", "watch", "anklet"}

# --- ink --------------------------------------------------------------------
INK_T = 150                      # September threshold: darker than this is line
SOFT_LO, SOFT_HI = 95.0, 205.0   # soft threshold ramp -> anti-aliased stroke alpha
VIS_GAIN = 0.5                   # visible alpha = (soft - 0.05) / this: every stroke core is full black
FRAME_PAD = 40.0                 # a blank strip up to this wide at the frame: crossing strokes are carried to the edge
SPECK_INK = 40                   # ink blobs smaller than this (px at REF) are dust
SPECK_INK_FACE = 10
HOLLOW_R = 3.5                   # a hollowed fill keeps a rim this wide
HOLLOW_DEEP = 6.5                # ... only ink this far from the paper is a fill (strokes are thinner)
HOLLOW_BIG = 400                 # deep core px that make a fill (never inside the face: pupils, brows stay)
PAGE_INK_OK = (0.02, 0.33)

# --- invented-line check (background strokes vs the source) -------------------
STEP_D = 3.0                     # colour step across +-this (px at REF) ...
STEP_T = 3.0                     # ... of at least this (Lab, L at 0.7) is a source edge
STEP_NEAR = 6.0                  # a stroke point is supported when a source edge is this close (registration slack)
PIECE = 40.0                     # strokes are judged in pieces this long
SUPPORT_MIN = 0.40               # a background piece with less support than this is dropped
BRIDGE_PIECES = 2                # a faint run this many pieces long between supported pieces is kept
PERSON_PAD = 8.0                 # strokes this close to the person are hers (never dropped)

# --- cells ------------------------------------------------------------------
BALLS = (15.0, 10.0, 6.5, 4.0, 2.0)

# --- merges (a border survives only on a drawn line) --------------------------
GAP_ALWAYS = 7.0                 # an opening this short in a border is always fine
GAP_SAME = 24.0                  # longest opening in a border inside one thing (closed in the ids map only)
GAP_DIFF = 32.0                  # ... where two different things meet
OPEN_DIFF_MAX = 64.0             # total open length between two things
INKED_SAME, INKED_DIFF = 0.80, 0.62
INKED_HAIR = 0.80                # hair to hair: a lock border is a drawn strand
POCKET_PX = 2500.0               # smaller than this, a cell is a pocket, not a thing
CREASE_RATIO = 0.26
CREASE_RATIO_PART = 0.30         # generic skin: a border shorter than this share of the smaller
                                 # cell's perimeter is a crease across a limb -> erased
ISLAND_TAP = 1000.0              # a drawn island smaller than this (px at REF) folds into the region around it
ISLAND_DE_BG = 18.0              # a backdrop island merges only when its colour is this close
AMIN = {C_FP: 200, C_FACE: 450, C_SKIN: 450, C_HAIR: 450, C_GARM: 450, C_OBJ: 450, C_FIG: 450, C_BG: 450}
WMIN = {C_FP: 7.0, C_FACE: 14.0, C_SKIN: 14.0, C_HAIR: 14.0, C_GARM: 14.0, C_OBJ: 14.0, C_FIG: 14.0, C_BG: 14.0}
HAIR_LOCKS = (15, 40)
HAIR_LOCK_PX = 9000.0            # px per lock at REF (hair area / this -> lock count, clipped)
STRAND_LINK = 110.0              # a hair strand ending in open hair is linked on (hidden) at most this far
REGIONS = (150, 450)
REGIONS_AIM_MAX = 420
COLORS_OK = (30, 90)
LARGEST_OK = 0.20

# --- colour edges Qwen skipped ----------------------------------------------
COLEDGE_MIN_PX = 5000.0          # regions this big are checked
COLEDGE_DE = 28.0                # two painted colours this far apart (L at half weight) ...
COLEDGE_DE_BG = 10.0             # ... on a big backdrop region (sky, water, wall, floor): any flat band
COLEDGE_BG_SHARE = 0.05          # "big" backdrop region
COLEDGE_CHROMA = 14.0            # a colour with less chroma than this is a neutral (white, grey, black)
COLEDGE_HUE_DEG = 30.0           # two colours: a hue angle step of at least this ...
COLEDGE_CHROMA_STEP = 20.0       # ... a colour against a neutral: a chroma step of at least this ...
COLEDGE_LIGHT = 35.0             # ... two neutrals: a lightness step this big (black / white checks); never shading
OPEN_SMALL = 8000.0              # a region this small left open to a different thing joins it
EDGE_LINE_LEN = 24.0             # an open region border longer than this ...
EDGE_LINE_STEP = 8.0             # ... on a source step of at least this ...
EDGE_LINE_SHARE = 0.6            # ... along this share of it is drawn as a line
COLEDGE_SHARP = 0.5              # a drawn colour border needs a source step of half the colours' distance ...
COLEDGE_SHARP_SHARE = 0.6        # ... along this share of its length (a gradient has no step)
COLEDGE_PIECE = 1500.0           # colour patches smaller than this (px at REF) are folded
COLEDGE_MIN_LEN = 30.0           # drawn colour edges shorter than this are dropped

# --- pen ----------------------------------------------------------------------
INK = (24, 22, 22)               # one black pen for every line (BGR)


def _k(H: int, W: int) -> float:
    return min(H, W) / REF


def _disk(r: float) -> np.ndarray:
    r = max(1, int(round(r)))
    return cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))


# ===================================================================== ink
def prepare_ink(page_gray: np.ndarray, img_bgr: np.ndarray, face_box=None, aligned: bool = False):
    """Qwen page -> (visible alpha 0..1, visible ink bool, hidden frame ink bool, info),
    registered onto img. The visible layer is the page's own strokes in one
    black pen; nothing is added to it here."""
    H, W = img_bgr.shape[:2]
    k = _k(H, W)
    if aligned:
        page, info = page_gray, {"ok": True, "pre_aligned": True}
    else:
        up = cv2.resize(page_gray, (W, H), interpolation=cv2.INTER_CUBIC) if page_gray.shape[:2] != (H, W) else page_gray
        page, info = align_page(up, img_bgr, INK_T)
    g = cv2.GaussianBlur(page.astype(np.float32), (0, 0), 0.6 * max(k, 0.5))
    a = np.clip((SOFT_HI - g) / (SOFT_HI - SOFT_LO), 0.0, 1.0)
    a = a * a * (3.0 - 2.0 * a)                                   # smoothstep: crisp edge, soft 1 px ramp
    ink = a >= 0.5
    # dust: tiny ink blobs (a looser bar inside the face, where nostrils / lash tips are)
    n, cc, st, _ = cv2.connectedComponentsWithStats(ink.astype(np.uint8), connectivity=8)
    small = st[:, cv2.CC_STAT_AREA] < SPECK_INK * k * k
    if face_box is not None:
        y0, y1, x0, x1 = face_box
        cy = st[:, cv2.CC_STAT_TOP] + st[:, cv2.CC_STAT_HEIGHT] / 2
        cx = st[:, cv2.CC_STAT_LEFT] + st[:, cv2.CC_STAT_WIDTH] / 2
        inface = (cy >= y0) & (cy < y1) & (cx >= x0) & (cx < x1)
        small &= ~inface | (st[:, cv2.CC_STAT_AREA] < SPECK_INK_FACE * k * k)
    small[0] = False
    dust = small[cc]
    ink &= ~dust
    # hollow big solid fills (a black bikini, a dark hair mass) to a rim, so the
    # line layer never covers the picture; the face keeps its pupils and brows
    dt = cv2.distanceTransform(np.pad(ink.astype(np.uint8), 1), cv2.DIST_L2, 5)[1:-1, 1:-1]
    deep = (dt > HOLLOW_DEEP * k).astype(np.uint8)
    n2, cc2, st2, _ = cv2.connectedComponentsWithStats(deep, connectivity=8)
    big = st2[:, cv2.CC_STAT_AREA] >= HOLLOW_BIG * k * k
    if face_box is not None:
        y0, y1, x0, x1 = face_box
        cy = st2[:, cv2.CC_STAT_TOP] + st2[:, cv2.CC_STAT_HEIGHT] / 2
        cx = st2[:, cv2.CC_STAT_LEFT] + st2[:, cv2.CC_STAT_WIDTH] / 2
        big &= ~((cy >= y0) & (cy < y1) & (cx >= x0) & (cx < x1))
    big[0] = False
    seed = big[cc2].astype(np.uint8)
    inner = (dt > HOLLOW_R * k) & cv2.dilate(seed, _disk((HOLLOW_DEEP - HOLLOW_R) * k + 1)).astype(bool)
    hollowed = int(inner.sum())
    ink &= ~inner
    # visible alpha: every stroke core full black, the soft ramp only at its edge;
    # faint grey marks without a core are not lines
    core = cv2.dilate(ink.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
    av = np.clip((a - 0.05) / VIS_GAIN, 0.0, 1.0) * core
    av[inner] = 0.0
    # registration leaves a blank strip at the frame: strokes that cross into it
    # are carried on to the edge (visible), and every line reaching it closes
    # its cells at the edge in the hidden ids ink
    hidden = np.zeros((H, W), bool)
    dmax = int(round(FRAME_PAD * k))
    sw0 = max(2.0, stroke_width(ink))
    for side in ("top", "bottom", "left", "right"):
        T = {"top": lambda x: x, "bottom": lambda x: x[::-1], "left": lambda x: x.T, "right": lambda x: x.T[::-1]}[side]
        ink_s, av_s, hid_s = T(ink), T(av), T(hidden)              # views: row 0 = the frame edge
        prof = ink_s.mean(1)
        hit = np.nonzero(prof[:dmax + 1] >= 0.002)[0]
        d = int(hit[0]) if len(hit) else 0
        if d <= 0:
            continue
        src = d + 2
        row = ink_s[src].copy()
        hid_s[:src] |= row[None, :]
        # visible carry only for strokes that cross the row (short runs), never along it
        runs = np.diff(np.concatenate([[0], row.astype(np.int8), [0]]))
        st_, en_ = np.nonzero(runs == 1)[0], np.nonzero(runs == -1)[0]
        cross = np.zeros_like(row)
        for s0, e0 in zip(st_, en_):
            if e0 - s0 <= 2.5 * sw0:
                cross[s0:e0] = True
        ink_s[:src] |= cross[None, :]
        av_s[:src] = np.maximum(av_s[:src], (av_s[src] * cross)[None, :])
        info[f"frame_{side}"] = d
    ink_share = float(ink.mean())
    info = {**info, "ink_share": round(ink_share, 4), "dust_px": int(dust.sum()), "hollowed_px": hollowed,
            "ok_page": PAGE_INK_OK[0] <= ink_share <= PAGE_INK_OK[1]}
    return av.astype(np.float32), ink, hidden | ink, info


def source_step(img_bgr: np.ndarray, k: float) -> np.ndarray:
    """Colour step of the source at every pixel: the largest Lab distance
    (L at 0.7) between the two sides at +-STEP_D, over four directions."""
    lab = cv2.cvtColor(cv2.GaussianBlur(img_bgr, (0, 0), max(0.6, 1.0 * k)), cv2.COLOR_BGR2LAB).astype(np.float32)
    f = np.stack([lab[..., 0] * (100.0 / 255.0) * 0.7, lab[..., 1] - 128.0, lab[..., 2] - 128.0], -1)
    d = max(1, int(round(STEP_D * k)))
    H, W = f.shape[:2]
    pad = cv2.copyMakeBorder(f, d, d, d, d, cv2.BORDER_REPLICATE)
    step = np.zeros((H, W), np.float32)
    for dy, dx in ((0, d), (d, 0), (d, d), (d, -d)):
        p1 = pad[d + dy:d + dy + H, d + dx:d + dx + W]
        p2 = pad[d - dy:d - dy + H, d - dx:d - dx + W]
        step = np.maximum(step, np.sqrt(((p1 - p2) ** 2).sum(-1)))
    return step


def verify_lines(ink: np.ndarray, alpha: np.ndarray, img_bgr: np.ndarray, keep_zone: np.ndarray | None, k: float,
                 step: np.ndarray | None = None):
    """Drop the strokes Qwen invented: a stroke piece (PIECE px) outside the
    person whose points mostly have no source edge within STEP_NEAR px (the
    source is smooth on both sides) goes from the page. Returns (ink, alpha,
    info with the share of the page's stroke length that the source supports)."""
    H, W = ink.shape
    step = source_step(img_bgr, k) if step is None else step
    near = cv2.dilate(step, _disk(STEP_NEAR * k)) >= STEP_T
    sk = hc.thin(ink)
    chains = hc.trace_chains(sk)
    drop = np.zeros((H, W), bool)
    plen = max(6, int(round(PIECE * k)))
    tot = sup = 0
    dropped = 0
    for pts, _closed in chains:
        yy = np.clip(np.round(pts[:, 0]).astype(int), 0, H - 1)
        xx = np.clip(np.round(pts[:, 1]).astype(int), 0, W - 1)
        ok = near[yy, xx]
        tot += len(ok)
        sup += int(ok.sum())
        bg = ~keep_zone[yy, xx] if keep_zone is not None else np.ones(len(ok), bool)
        npc = max(1, int(round(len(ok) / plen)))
        bounds = np.linspace(0, len(ok), npc + 1).astype(int)
        spans = [(a0, b0) for a0, b0 in zip(bounds[:-1], bounds[1:]) if b0 > a0]
        bad = [bool(bg[a0:b0].mean() >= 0.5 and ok[a0:b0].mean() < SUPPORT_MIN) for a0, b0 in spans]
        # a short faint stretch inside a supported line (a low-contrast pool edge, a pale fold)
        # stays: dropping it would leave a dashed line. Only runs that reach a chain end
        # or run longer than BRIDGE_PIECES go.
        i = 0
        while i < len(bad):
            if not bad[i]:
                i += 1
                continue
            j = i
            while j < len(bad) and bad[j]:
                j += 1
            inner = (i > 0 or _closed) and (j < len(bad) or _closed) and len(bad) > j - i
            if not (inner and j - i <= BRIDGE_PIECES):
                for a0, b0 in spans[i:j]:
                    drop[yy[a0:b0], xx[a0:b0]] = True
                    dropped += 1
            i = j
    info = {"support": round(sup / max(tot, 1), 3), "dropped_segments": dropped}
    if not drop.any():
        return ink, alpha, {**info, "dropped_px": 0}
    # every ink pixel belongs to its nearest skeleton pixel; the ink of dropped pieces goes
    _d, lbl = cv2.distanceTransformWithLabels((~sk).astype(np.uint8), cv2.DIST_L2, 5,
                                              labelType=cv2.DIST_LABEL_PIXEL)
    nl = int(lbl.max()) + 1
    dl = np.zeros(nl, bool)
    dl[lbl[drop & sk]] = True
    gone = ink & dl[lbl]
    # a junction pixel shared with a kept stroke must not cut that stroke: keep ink near kept skeleton
    kept_sk = sk & ~drop
    gone &= ~cv2.dilate(kept_sk.astype(np.uint8), _disk(1.5)).astype(bool)
    ink2 = ink & ~gone
    # leftovers too small to be a stroke
    n, cc, st, _c = cv2.connectedComponentsWithStats(ink2.astype(np.uint8), connectivity=8)
    small = st[:, cv2.CC_STAT_AREA] < SPECK_INK * k * k
    small[0] = False
    rest = small[cc] & cv2.dilate(gone.astype(np.uint8), _disk(4 * k + 1)).astype(bool)
    ink2 &= ~rest
    gone |= rest
    soft = cv2.dilate(gone.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool) & ~cv2.dilate(
        ink2.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
    a2 = alpha.copy()
    a2[gone | soft] = 0.0
    return ink2, a2, {**info, "dropped_px": int(gone.sum())}


def quick_score(img_bgr: np.ndarray, page_gray: np.ndarray) -> dict:
    """Rate a raw Qwen page against its picture (both at generation size):
    closed cells big enough to tap after the invented-line check (whole page,
    no person mask yet), the biggest cell (a plain sky / wall / water), and how
    much of the page's stroke length the source supports."""
    t0 = time.time()
    H, W = img_bgr.shape[:2]
    k = _k(H, W)
    _a, ink, hidden, info = prepare_ink(page_gray, img_bgr, None)
    if not info["ok_page"]:
        return {"ok_page": False, "cells": 0, "largest_plain": 1.0, "support": 0.0, "ink": info}
    step = source_step(img_bgr, k)
    ink2, _a2, ver = verify_lines(ink, _a, img_bgr, None, k, step)
    ids = ink2 | (hidden & ~ink)
    cells, n = trapped_ball(ids, k)
    cnt = np.bincount(cells.ravel(), minlength=n).astype(np.float64)
    big = cnt >= 0.10 * H * W                      # a big plain cell: does the source band it (sky, water)?
    if big.any():
        lab_img = cv2.cvtColor(cv2.bilateralFilter(img_bgr, 5, 24, 5), cv2.COLOR_BGR2LAB).astype(np.float32)
        cls = np.where(big, C_BG, C_SKIN)
        _ac, ink_col, _ci = colour_edges(cells, ids, lab_img, cls, stroke_width(ink2), k, step)
        if ink_col.any():
            cells, n = trapped_ball(ids | ink_col, k)
            cnt = np.bincount(cells.ravel(), minlength=n).astype(np.float64)
    tap = cnt >= AMIN[C_BG] * k * k * 1.5
    return {"ok_page": True, "cells": int(tap.sum()), "largest_plain": round(float(cnt.max() / (H * W)), 4),
            "support": ver["support"], "dropped_segments": ver["dropped_segments"],
            "ink_share": info["ink_share"], "align": {kk: info.get(kk) for kk in ("affine", "mesh_max_px", "after_affine")},
            "seconds": round(time.time() - t0, 1)}


def stroke_width(ink: np.ndarray) -> float:
    """Typical stroke width of the page: 2 x area / perimeter of the ink."""
    cs, _h = cv2.findContours(ink.astype(np.uint8), cv2.RETR_LIST, cv2.CHAIN_APPROX_NONE)
    per = sum(len(c) for c in cs)
    return float(np.clip(2.0 * ink.sum() / max(per, 1), 2.0, 9.0))


# =================================================================== cells
def _grow(lab: np.ndarray, allowed: np.ndarray, max_iter: int = 400) -> np.ndarray:
    """Geodesic growth: unlabelled (0) pixels inside `allowed` take a labelled
    4-neighbour's id, one ring per round (ties -> the larger id)."""
    lab = lab.astype(np.float32)
    todo = allowed & (lab == 0)
    cross = cv2.getStructuringElement(cv2.MORPH_CROSS, (3, 3))
    for _ in range(max_iter):
        if not todo.any():
            break
        grown = cv2.dilate(lab, cross)
        take = todo & (grown > 0)
        if not take.any():
            break
        lab[take] = grown[take]
        todo &= ~take
    return lab.astype(np.int32)


def trapped_ball(ink: np.ndarray, k: float) -> tuple[np.ndarray, int]:
    """Cells of the drawing: 0..n-1, every pixel labelled, each cell connected."""
    H, W = ink.shape
    free = ~ink
    lab = np.zeros((H, W), np.int32)
    nxt = 1
    for r in BALLS:
        rr = max(1, int(round(r * k)))
        ker = _disk(rr)
        avail = (free & (lab == 0)).astype(np.uint8)
        core = cv2.erode(avail, ker)
        n, cc = cv2.connectedComponents(core, connectivity=8)
        if n <= 1:
            continue
        cc = cc.astype(np.int32)
        cc[cc > 0] += nxt - 1
        reach = cv2.dilate(core, ker).astype(bool) & avail.astype(bool)
        seed = np.where(core > 0, cc, 0)
        grown = _grow(seed, reach, max_iter=2 * rr + 2)
        sel = (grown > 0) & (lab == 0)
        lab[sel] = grown[sel]
        nxt += n - 1
    # pockets smaller than the smallest ball become their own cells
    left = (free & (lab == 0)).astype(np.uint8)
    n, cc = cv2.connectedComponents(left, connectivity=4)
    if n > 1:
        sel = cc > 0
        lab[sel] = cc[sel] + nxt - 1
        nxt += n - 1
    # the ink itself: grown from both sides, so borders run mid-stroke
    lab = _grow(lab, np.ones((H, W), bool), max_iter=200)
    if (lab == 0).any():                                    # nothing reached (no cells at all)
        lab[lab == 0] = 1
    _u, inv = np.unique(lab, return_inverse=True)
    return inv.reshape(H, W).astype(np.int32), int(len(_u))


# ================================================================== things
def _cls_of(name: str, mask: np.ndarray, person: np.ndarray) -> int | None:
    n = name.strip().lower()
    if n in SKIP_WORDS:
        return None
    if n in FP_WORDS:
        return C_FP
    if n in FACE_WORDS:
        return C_FACE
    if n in HAIR_WORDS:
        return C_HAIR
    if n in SKIN_PARTS or n in SKIN_GENERIC:
        return C_SKIN
    if n in FIG_WORDS:
        return C_FIG
    if n in BG_WORDS:
        return C_BG
    if n in JEWEL_WORDS:
        return C_OBJ
    inside = float((mask & person).sum()) / max(float(mask.sum()), 1.0) if person.any() else 0.0
    return C_GARM if inside >= 0.6 else C_OBJ


def _tier(name: str, cls: int) -> int:
    n = name.strip().lower()
    if cls == C_FP:
        return 0
    if n in JEWEL_WORDS or n == "nose" or n in ("ear", "ears"):
        return 1
    if cls == C_FACE or n in ("hand", "hands", "fingers"):
        return 2
    if cls in (C_GARM, C_OBJ, C_HAIR):
        return 3
    if cls == C_SKIN:
        return 4
    if cls == C_FIG:
        return 5
    return 6


def things(masks, parts, H: int, W: int):
    """Instance map (-1 none) + per-instance (name, class)."""
    masks = hc.fit_masks(hc.merge_face_parts(masks or [], parts or []), H, W)
    person = np.zeros((H, W), bool)
    for name, m, _s in masks:
        if name.strip().lower() in FIG_WORDS:
            person |= m
    if person.mean() < 0.01:
        for name, m, _s in masks:
            c = _cls_of(name, m, np.zeros((1, 1), bool))
            if c in (C_FP, C_FACE, C_SKIN, C_HAIR):
                person |= m
    items = []
    for name, m, share in masks:
        c = _cls_of(name, m, person)
        if c is None or m.sum() < 16:
            continue
        if share > 0.5 and c not in (C_BG, C_FIG):            # SAM hallucination over half the page
            continue
        items.append((_tier(name, c), float(m.sum()), name.strip().lower(), c, m))
    items.sort(key=lambda t: (t[0], t[1]))
    inst = np.full((H, W), -1, np.int32)
    names, classes = [], []
    for _t, _a, name, c, m in items:
        free = m & (inst < 0)
        if free.sum() < (12 if c == C_FP else 60):
            continue
        inst[free] = len(names)
        names.append(name)
        classes.append(c)
    return inst, names, np.array(classes + [C_BG], np.int32), person


# =================================================================== graph
TRACE = None                     # debug: list of cross-class unions (stage, cls, inst, area, ...)
TRACE_STAGE = [""]

class Cells:
    """Region adjacency graph with union-find merges."""

    def __init__(self, lab: np.ndarray, n: int, ink: np.ndarray, lab_img: np.ndarray, inst: np.ndarray,
                 inst_cls: np.ndarray, person: np.ndarray):
        H, W = lab.shape
        self.H, self.W = H, W
        self.n = n
        self.inst_cls = inst_cls
        ni = len(inst_cls) - 1                                # last entry = "none"
        flat = lab.ravel()
        self.area = np.bincount(flat, minlength=n).astype(np.float64)
        free = ~ink.ravel()
        self.npx = np.bincount(flat[free], minlength=n).astype(np.float64)
        self.lsum = np.stack([np.bincount(flat[free], weights=lab_img[..., c].ravel()[free], minlength=n)
                              for c in range(3)], 1)
        miss = self.npx < 1
        if miss.any():
            allsum = np.stack([np.bincount(flat, weights=lab_img[..., c].ravel(), minlength=n) for c in range(3)], 1)
            self.lsum[miss] = allsum[miss]
            self.npx[miss] = self.area[miss]
        ii = np.where(inst.ravel() < 0, ni, inst.ravel()).astype(np.int64)
        key = flat.astype(np.int64) * (ni + 1) + ii
        u, c = np.unique(key, return_counts=True)
        cell, ins = u // (ni + 1), u % (ni + 1)
        order = np.lexsort((-c, cell))
        first = np.ones(len(order), bool)
        first[1:] = cell[order][1:] != cell[order][:-1]
        self.inst = np.full(n, ni, np.int64)
        self.inst[cell[order][first]] = ins[order][first]
        # a cell mostly "none" but partly a real thing takes the thing when it covers >= 35 %
        real = ins != ni
        if real.any():
            o2 = np.lexsort((-c[real], cell[real]))
            cr, ir, kr = cell[real][o2], ins[real][o2], c[real][o2]
            f2 = np.ones(len(o2), bool)
            f2[1:] = cr[1:] != cr[:-1]
            cr, ir, kr = cr[f2], ir[f2], kr[f2]
            take = (self.inst[cr] == ni) & (kr >= 0.35 * self.area[cr])
            self.inst[cr[take]] = ir[take]
        self.cls = inst_cls[self.inst].astype(np.int64)
        none = self.inst == ni
        if none.any():                                        # unknown cells: figure inside the person
            fig = np.bincount(flat, weights=person.ravel().astype(np.float64), minlength=n) / np.maximum(self.area, 1)
            self.cls[none & (fig >= 0.5)] = C_FIG
            self.cls[none & (fig < 0.5)] = C_BG
        # edges: L (crack length), I (inked crack length)
        inkd = cv2.dilate(ink.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
        self.lab, self.inkd = lab, inkd
        keys, flags = [], []
        for a, b, ia, ib in ((lab[:, :-1], lab[:, 1:], inkd[:, :-1], inkd[:, 1:]),
                             (lab[:-1, :], lab[1:, :], inkd[:-1, :], inkd[1:, :])):
            m = a != b
            lo = np.minimum(a[m], b[m]).astype(np.int64)
            hi = np.maximum(a[m], b[m]).astype(np.int64)
            keys.append(lo * n + hi)
            flags.append(ia[m] | ib[m])
        key = np.concatenate(keys)
        flag = np.concatenate(flags)
        uk, inv = np.unique(key, return_inverse=True)
        L = np.bincount(inv).astype(np.float64)
        I = np.bincount(inv, weights=flag).astype(np.float64)
        self.adj: list[dict] = [dict() for _ in range(n)]
        self.edges0 = []
        for kk, l_, i_ in zip(uk.tolist(), L.tolist(), I.tolist()):
            a_, b_ = kk // n, kk % n
            self.adj[a_][b_] = [l_, i_]
            self.adj[b_][a_] = [l_, i_]
            self.edges0.append((a_, b_, l_, i_))
        frame = np.zeros((H, W), bool)
        frame[0, :] = frame[-1, :] = frame[:, 0] = frame[:, -1] = True
        self.frame = np.bincount(flat[frame.ravel()], minlength=n).astype(np.float64)
        self.width = self._widths(lab)
        self.parent = np.arange(n)
        self.alive = np.ones(n, bool)

    def _widths(self, lab: np.ndarray) -> np.ndarray:
        border = np.zeros(lab.shape, bool)
        dh = lab[:, :-1] != lab[:, 1:]
        dv = lab[:-1, :] != lab[1:, :]
        border[:, :-1] |= dh
        border[:, 1:] |= dh
        border[:-1, :] |= dv
        border[1:, :] |= dv
        dt = cv2.distanceTransform(np.pad((~border).astype(np.uint8), 1), cv2.DIST_L2, 5)[1:-1, 1:-1]
        n = int(lab.max()) + 1
        return 2.0 * np.asarray(ndi.maximum(dt, lab, index=np.arange(n)), np.float64)

    # --- union-find
    def find(self, x: int) -> int:
        p = self.parent
        while p[x] != x:
            p[x] = p[p[x]]
            x = p[x]
        return x

    def mean(self, a: int) -> np.ndarray:
        return self.lsum[a] / max(self.npx[a], 1.0)

    def de(self, a: int, b: int) -> float:
        d = self.mean(a) - self.mean(b)
        return float(np.sqrt(0.5 * d[0] ** 2 + d[1] ** 2 + d[2] ** 2) * (100.0 / 255.0) * 1.6)

    def perim(self, a: int) -> float:
        return sum(v[0] for v in self.adj[a].values()) + self.frame[a]

    def union(self, a: int, b: int) -> int:
        a, b = self.find(a), self.find(b)
        if a == b:
            return a
        if TRACE is not None and (self.cls[a] != self.cls[b] or min(self.area[a], self.area[b]) > 60000) and min(self.area[a], self.area[b]) > 3000:
            TRACE.append((TRACE_STAGE[0], int(self.cls[a]), int(self.inst[a]), float(self.area[a]),
                          int(self.cls[b]), int(self.inst[b]), float(self.area[b])))
        if self.area[b] > self.area[a]:
            a, b = b, a                                       # a keeps (the bigger one)
        self.parent[b] = a
        self.alive[b] = False
        self.area[a] += self.area[b]
        self.npx[a] += self.npx[b]
        self.lsum[a] += self.lsum[b]
        self.frame[a] += self.frame[b]
        self.width[a] = max(self.width[a], self.width[b])
        adj_a = self.adj[a]
        for nb, (l_, i_) in self.adj[b].items():
            if nb == a:
                continue
            e = adj_a.get(nb)
            if e is None:
                adj_a[nb] = [l_, i_]
                self.adj[nb][a] = adj_a[nb]
            else:
                e[0] += l_
                e[1] += i_
            del self.adj[nb][b]
        adj_a.pop(b, None)
        self.adj[b] = {}
        return a

    def labels(self, lab: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
        roots = np.array([self.find(i) for i in range(self.n)])
        _u, inv = np.unique(roots, return_inverse=True)
        return inv[lab].astype(np.int32), _u

    def live(self) -> list[int]:
        return np.nonzero(self.alive)[0].tolist()


# ================================================================== merges
def _keep_border(L: float, I: float, mx: float, distinct: bool, k: float, hair: bool = False) -> bool:
    """Is this border a drawn line? L = border length, I = its inked length, mx
    = its longest opening. Openings stay open on the page (closed only in the
    hidden ids map), so they must be short."""
    un = L - I
    r = I / max(L, 1.0)
    if un <= GAP_ALWAYS * k and r >= 0.3:
        return True                                           # a short break in a drawn line
    if hair:
        return r >= INKED_HAIR and mx <= GAP_SAME * k
    if r >= INKED_SAME and mx <= GAP_SAME * k:
        return True
    return distinct and r >= INKED_DIFF and mx <= GAP_DIFF * k and un <= OPEN_DIFF_MAX * k


def _distinct(g: Cells, a: int, b: int, k: float = 1.0) -> bool:
    """Two different things whose meeting may keep a slightly more open border
    (face / neck, figure / backdrop, skin / garment, hair / anything, prop /
    sky ...). A pocket (a sliver between two strands, a ball-sized nook) is
    never a thing of its own."""
    ca, cb = int(g.cls[a]), int(g.cls[b])
    if g.inst[a] == g.inst[b]:
        return False
    if min(g.area[a], g.area[b]) < POCKET_PX * k * k and C_FP not in (ca, cb):
        return False
    if ca == cb:
        if ca == C_OBJ:
            return True
        if ca == C_GARM:
            return g.de(a, b) > 12.0
        return False                                          # skin/skin, bg/bg, fig/fig: SAM duplicates
    loose = {C_SKIN, C_FIG}, {C_GARM, C_FIG}, {C_BG, C_FIG}, {C_HAIR, C_FIG}   # FIG = the person, unlabelled
    return {ca, cb} not in loose


def merge_fake(g: Cells, k: float, recheck: bool = False) -> int:
    """Borders that are not drawn lines go - between any two cells, whatever
    SAM says they are: the region map may only split where the page has a
    line (short openings excepted, closed in the hidden ids map)."""
    m = 0
    for _it in range(8):
        hit = 0
        for key, (tot, mx) in _open_parts(g).items():
            a, b = g.find(key // g.n), g.find(key % g.n)
            if a == b or b not in g.adj[a]:
                continue
            L, I = g.adj[a][b]
            hair = g.cls[a] == C_HAIR and g.cls[b] == C_HAIR and not recheck
            if not _keep_border(L, I, mx, _distinct(g, a, b, k), k, hair):
                g.union(a, b)
                hit += 1
        m += hit
        if not hit:
            break
    return m


def _open_parts(g: Cells) -> dict:
    """Uninked stretches of the current borders, per region pair (key a*n+b of
    the roots): (uninked length, extent of its longest stretch)."""
    roots = np.array([g.find(i) for i in range(g.n)], np.int64)
    rl = roots[g.lab]
    inkd = g.inkd
    U = np.zeros(rl.shape, bool)
    ys_l, xs_l, ka = [], [], []
    for A, B, ia, ib, dy, dx in ((rl[:, :-1], rl[:, 1:], inkd[:, :-1], inkd[:, 1:], 0, 1),
                                 (rl[:-1, :], rl[1:, :], inkd[:-1, :], inkd[1:, :], 1, 0)):
        m = (A != B) & ~ia & ~ib
        ys, xs = np.nonzero(m)
        lo = np.minimum(A[m], B[m])
        hi = np.maximum(A[m], B[m])
        U[ys, xs] = True
        ys_l.append(ys)
        xs_l.append(xs)
        ka.append(lo * g.n + hi)
    if not U.any():
        return {}
    ys = np.concatenate(ys_l)
    xs = np.concatenate(xs_l)
    keys = np.concatenate(ka)
    _nc, cc, stt, _c = cv2.connectedComponentsWithStats(U.astype(np.uint8), connectivity=8)
    ext = np.maximum(stt[:, cv2.CC_STAT_WIDTH], stt[:, cv2.CC_STAT_HEIGHT]).astype(np.float64)
    e = ext[cc[ys, xs]]
    uk, inv = np.unique(keys, return_inverse=True)
    tot = np.bincount(inv).astype(np.float64) * 0.5        # both directions counted
    mx = np.zeros(len(uk))
    np.maximum.at(mx, inv, e)
    return {int(a): (float(t), float(x)) for a, t, x in zip(uk.tolist(), tot.tolist(), mx.tolist())}


def _group_key(g: Cells, a: int, names: list[str]):
    c = g.cls[a]
    ni = len(g.inst_cls) - 1
    i = int(g.inst[a])
    if c == C_FACE:
        return ("face",)
    if c == C_FP and i < ni and names[i] in EYE_WORDS:
        return ("fp", i)
    if c == C_SKIN and i < ni and names[i] in SKIN_PARTS:
        return ("skin", i)
    return None


def _group_join(g: Cells, a: int, b: int, key) -> bool:
    """Two regions of one group (face, an eye, a skin part) become one -
    except two parts of one skin mask held apart by a long drawn line (two
    legs side by side): one limb is one region, creases go."""
    if key[0] != "skin":
        return True
    L, I = g.adj[a][b]
    return I / max(L, 1.0) < 0.5 or L < CREASE_RATIO_PART * min(g.perim(a), g.perim(b))


def merge_groups(g: Cells, names: list[str]) -> int:
    """One region per eye / brow, one face skin, one region per skin part;
    generic skin: creases across a limb are erased."""
    m = 0
    ni = len(g.inst_cls) - 1
    changed = True
    while changed:
        changed = False
        for a in g.live():
            if not g.alive[a]:
                continue
            ka = _group_key(g, a, names)
            for b in list(g.adj[a].keys()):
                if not g.alive[a] or not g.alive[b]:
                    continue
                kb = _group_key(g, b, names)
                join = ka is not None and ka == kb and _group_join(g, a, b, ka)
                if not join and g.cls[a] == C_SKIN and g.cls[b] == C_SKIN and g.inst[a] == g.inst[b] \
                        and int(g.inst[a]) < ni and names[int(g.inst[a])] in SKIN_GENERIC:
                    L = g.adj[a][b][0]
                    join = L < CREASE_RATIO * min(g.perim(a), g.perim(b))
                if join:
                    a = g.union(a, b)
                    m += 1
                    changed = True
    return m


def merge_islands(g: Cells) -> int:
    """A cell whose only neighbour is one region (and not the frame) and that
    is the same thing merges into it; backdrop islands only when the colour
    matches (a cloud in the sky stays)."""
    m = 0
    for _ in range(4):
        hit = 0
        for a in g.live():
            if not g.alive[a] or g.frame[a] > 0 or len(g.adj[a]) != 1:
                continue
            h = next(iter(g.adj[a]))
            ca, ch = g.cls[a], g.cls[h]
            same = g.inst[a] == g.inst[h]
            if ca == C_FP and not same:
                continue                                      # an eye inside the face stays
            if same and ca in (C_FACE, C_SKIN, C_HAIR, C_GARM, C_FIG, C_FP):
                ok = True
            elif ca == ch and ca in (C_FACE, C_SKIN):
                ok = True
            elif ca in (C_GARM, C_FIG) and ch in (C_GARM, C_FIG) and g.de(a, h) < 14.0:
                ok = True                                     # an unlabelled loop on a garment
            else:
                ok = (same or ca == ch) and g.de(a, h) < ISLAND_DE_BG
            if ok:
                g.union(a, h)
                hit += 1
        m += hit
        if not hit:
            break
    return m


def merge_hair(g: Cells, k: float) -> dict:
    hair = [a for a in g.live() if g.cls[a] == C_HAIR]
    if not hair:
        return {"hair_area_share": 0.0, "locks": 0, "target": 0}
    total = float(sum(g.area[a] for a in hair))
    T = int(np.clip(round(total / (HAIR_LOCK_PX * k * k)), HAIR_LOCKS[0], HAIR_LOCKS[1]))
    T = min(T, max(1, int(total / (AMIN[C_HAIR] * k * k * 2))))
    lock_min = max(AMIN[C_HAIR] * k * k, 0.12 * total / T)
    heap = [(g.area[a], a) for a in hair]
    heapq.heapify(heap)
    count = len(hair)
    stuck = set()
    while heap:
        ar, a = heapq.heappop(heap)
        if not g.alive[a] or g.area[a] != ar or a in stuck:
            continue
        if count <= T and ar >= lock_min:
            break
        if count <= T and (count <= HAIR_LOCKS[0] or count <= 0.6 * T) and ar >= AMIN[C_HAIR] * k * k:
            break                                   # few locks already: only specks fold, never a tappable lock
        best, bs = None, -1.0
        for b, (L, I) in g.adj[a].items():
            if g.cls[b] != C_HAIR:
                continue
            s = L / (1.0 + g.de(a, b) / 12.0)
            if s > bs:
                best, bs = b, s
        if best is None:
            stuck.add(a)
            continue
        r = g.union(a, best)
        count -= 1
        heapq.heappush(heap, (g.area[r], r))
    locks = sum(1 for a in g.live() if g.cls[a] == C_HAIR)
    return {"hair_area_share": round(total / (g.H * g.W), 4), "locks": locks, "target": T}


def merge_small(g: Cells, k: float) -> int:
    """Specks and slivers below the class tap size (and small drawn islands)
    -> the neighbour sharing the longest border (same thing / class first,
    similar colour)."""
    m = 0
    heap = [(g.area[a], a) for a in g.live()]
    heapq.heapify(heap)
    while heap:
        ar, a = heapq.heappop(heap)
        if not g.alive[a] or g.area[a] != ar:
            continue
        c = g.cls[a]
        if ar >= AMIN[c] * k * k and g.width[a] >= WMIN[c] * k:
            # a small drawn island (a pebble, a stud, a print dot) is a chore, not a region
            if not (c != C_FP and ar < ISLAND_TAP * k * k and len(g.adj[a]) == 1 and g.frame[a] == 0):
                continue
        best, bs = None, -1.0
        for b, (L, I) in g.adj[a].items():
            s = L * (2.0 if g.inst[b] == g.inst[a] else 1.0) * (1.5 if g.cls[b] == c else 1.0)
            s *= 1.0 / (1.0 + g.de(a, b) / 10.0)
            if c == C_FP and g.cls[b] != C_FP:
                s *= 0.3
            if s > bs:
                best, bs = b, s
        if best is None:
            continue
        r = g.union(a, best)
        m += 1
        heapq.heappush(heap, (g.area[r], r))
    return m


def merge_count(g: Cells, k: float, limit: int) -> int:
    """Too many regions: cheapest merges first (same thing, similar colour,
    weak border, small). Face parts and the face are never merged here."""
    m = 0
    n = int(g.alive.sum())
    if n <= limit:
        return 0
    protect = (C_FP, C_FACE)

    def cost(a, b):
        L, I = g.adj[a][b]
        c = g.de(a, b) * (1.0 + I / max(L, 1.0))
        c *= np.sqrt(min(g.area[a], g.area[b]) / (k * k * 2000.0))
        if g.inst[a] != g.inst[b]:
            c *= 2.5
        if g.cls[a] != g.cls[b]:
            c *= 3.0
        return c

    heap = []
    for a in g.live():
        for b in g.adj[a]:
            if a < b and g.cls[a] not in protect and g.cls[b] not in protect:
                heapq.heappush(heap, (cost(a, b), a, b, g.area[a], g.area[b]))
    while heap and n > limit:
        _c, a, b, aa, ab = heapq.heappop(heap)
        if not (g.alive[a] and g.alive[b]) or g.area[a] != aa or g.area[b] != ab or b not in g.adj[a]:
            continue
        r = g.union(a, b)
        n -= 1
        m += 1
        for nb in g.adj[r]:
            if g.cls[nb] not in protect:
                x, y = (r, nb) if r < nb else (nb, r)
                heapq.heappush(heap, (cost(x, y), x, y, g.area[x], g.area[y]))
    return m


# ================================================================ geometry
def _crack(lab: np.ndarray) -> np.ndarray:
    b = np.zeros(lab.shape, bool)
    dh = lab[:, :-1] != lab[:, 1:]
    dv = lab[:-1, :] != lab[1:, :]
    b[:, :-1] |= dh
    b[:, 1:] |= dh
    b[:-1, :] |= dv
    b[1:, :] |= dv
    return b


def fix_connectivity(lab: np.ndarray, n: int, keep_px: float = 900.0) -> tuple[np.ndarray, int]:
    """Each region one connected piece: the biggest piece keeps the id, other
    pieces of keep_px or more become regions of their own, smaller strays are
    regrown from the neighbours they touch."""
    H, W = lab.shape
    out = lab.copy()
    nxt = n
    stray = np.zeros((H, W), bool)
    for i, sl in enumerate(ndi.find_objects(lab + 1)):
        if sl is None:
            continue
        sub = lab[sl] == i
        cc, nc = ndi.label(sub)
        if nc <= 1:
            continue
        areas = np.bincount(cc.ravel())[1:]
        big = int(np.argmax(areas)) + 1
        for c in range(1, nc + 1):
            if c == big:
                continue
            m = cc == c
            if areas[c - 1] >= keep_px:
                out[sl][m] = nxt
                nxt += 1
            else:
                stray[sl] |= m
    if stray.any():
        tmp = np.where(stray, 0, out + 1)
        out = _grow(tmp, stray) - 1
        out[out < 0] = 0
    _u, inv = np.unique(out, return_inverse=True)
    return inv.reshape(H, W).astype(np.int32), int(len(_u))


def label_points(labels: np.ndarray, n: int, ink_a: np.ndarray):
    """(x, y, radius) per region: the point farthest from any border or stroke."""
    H, W = labels.shape
    ok = (~_crack(labels)) & (ink_a < 0.3)
    dt = cv2.distanceTransform(np.pad(ok.astype(np.uint8), 1), cv2.DIST_L2, 5)[1:-1, 1:-1]
    flat = labels.ravel()
    order = np.lexsort((-dt.ravel(), flat))
    first = np.ones(len(flat), bool)
    first[1:] = flat[order][1:] != flat[order][:-1]
    pts = [None] * n
    for p in order[first]:
        pts[int(flat[p])] = (int(p % W), int(p // W), float(dt.ravel()[p]))
    return pts


def islands_left(labels: np.ndarray, region_inst: np.ndarray, region_cls: np.ndarray) -> int:
    """Figure regions still enclosed by one region of the same thing (metric)."""
    n = int(labels.max()) + 1
    keys = []
    for a, b in ((labels[:, :-1], labels[:, 1:]), (labels[:-1, :], labels[1:, :])):
        m = a != b
        keys.append(np.stack([a[m], b[m]], 1))
        keys.append(np.stack([b[m], a[m]], 1))
    e = np.unique(np.concatenate(keys), axis=0)
    deg = np.bincount(e[:, 0], minlength=n)
    frame = np.zeros(n, bool)
    frame[np.unique(np.concatenate([labels[0], labels[-1], labels[:, 0], labels[:, -1]]))] = True
    host = np.full(n, -1)
    host[e[:, 0]] = e[:, 1]
    bad = 0
    for r in np.nonzero((deg == 1) & ~frame)[0]:
        h = host[r]
        if region_cls[r] in (C_FACE, C_SKIN, C_HAIR, C_GARM) and region_inst[r] == region_inst[h]:
            bad += 1
    return bad


def merge_all(cells, n0, ink, lab_img, inst, inst_cls, person, names, k):
    g = Cells(cells, n0, ink, lab_img, inst, inst_cls, person)
    st = {"cells": n0}
    st["fake_borders"] = merge_fake(g, k)
    st["grouped"] = merge_groups(g, names)
    st["islands"] = merge_islands(g)
    st["hair_first"] = merge_hair(g, k)
    st["small"] = merge_small(g, k)
    st["islands2"] = merge_islands(g)
    lab1, _roots = g.labels(cells)
    n1 = int(lab1.max()) + 1
    lab1, n1 = fix_connectivity(lab1, n1, 900.0 * k * k)
    # second pass on the merged map: exact widths, stats of merged regions
    g2 = Cells(lab1, n1, ink, lab_img, inst, inst_cls, person)
    st["groups2"] = merge_groups(g2, names)
    st["small2"] = merge_small(g2, k)
    hair = merge_hair(g2, k)
    st["count"] = merge_count(g2, k, REGIONS_AIM_MAX)
    st["islands3"] = merge_islands(g2)
    st["small3"] = merge_small(g2, k)
    labels, _r = g2.labels(lab1)
    labels, _n = fix_connectivity(labels, int(labels.max()) + 1, 900.0 * k * k)
    # merges can leave borders that run through open paper (a sliver folded into
    # one side): re-check every final border against the drawn line, until stable
    st["recheck"] = []
    for _ in range(4):
        g3 = Cells(labels, int(labels.max()) + 1, ink, lab_img, inst, inst_cls, person)
        mm = merge_fake(g3, k, recheck=True)
        mm += merge_small(g3, k)
        mm += merge_islands(g3)
        st["recheck"].append(mm)
        if not mm:
            break
        labels, _r = g3.labels(labels)
        labels, _n = fix_connectivity(labels, int(labels.max()) + 1, 900.0 * k * k)
    hair = {**hair, "locks": int(sum(1 for c in g3.cls if c == C_HAIR))} if hair.get("target") else hair
    return labels, st, hair


def add_closures(labels: np.ndarray, ink_ids: np.ndarray, k: float):
    """Every stretch of a kept region border that runs through open paper (a
    short opening in a drawn line) is closed with a straight segment in the
    HIDDEN ids ink only, so the next cell pass keeps that border. Nothing is
    drawn on the page."""
    inkd = cv2.dilate(ink_ids.astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
    unl = _crack(labels) & ~inkd
    n, cc, stt, _c = cv2.connectedComponentsWithStats(unl.astype(np.uint8), connectivity=8)
    if n <= 1:
        return ink_ids, 0
    ink2 = ink_ids.astype(np.uint8).copy()
    th = max(2, int(round(2.0 * k)))
    done = 0
    ys_all, xs_all = np.nonzero(cc)
    lab_all = cc[ys_all, xs_all]
    order = np.argsort(lab_all, kind="stable")
    ys_all, xs_all, lab_all = ys_all[order], xs_all[order], lab_all[order]
    starts = np.searchsorted(lab_all, np.arange(1, n))
    ends = np.searchsorted(lab_all, np.arange(1, n), side="right")
    for i, (s0, s1) in enumerate(zip(starts, ends), start=1):
        if s1 - s0 < 2:
            continue
        ext = max(stt[i, cv2.CC_STAT_WIDTH], stt[i, cv2.CC_STAT_HEIGHT])
        if ext > GAP_DIFF * k * 1.3:
            ink2[ys_all[s0:s1], xs_all[s0:s1]] = 1                 # follow the crack itself
            done += 1
            continue
        pts = np.stack([xs_all[s0:s1], ys_all[s0:s1]], 1).astype(np.float64)
        c = pts.mean(0)
        _u, _sv, vt = np.linalg.svd(pts - c, full_matrices=False)
        ax = vt[0]
        t = (pts - c) @ ax
        p0 = c + ax * (t.min() - 2.0 * k)
        p1 = c + ax * (t.max() + 2.0 * k)
        cv2.line(ink2, (int(round(p0[0])), int(round(p0[1]))), (int(round(p1[0])), int(round(p1[1]))), 1, th,
                 cv2.LINE_8)
        done += 1
    return ink2.astype(bool), done


EXT_STATS: list = []
_N8 = ((-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1))


def _strand_flow(a: np.ndarray, sigma: float) -> tuple[np.ndarray, np.ndarray]:
    """Unit direction field of the drawn strands (structure tensor of the ink,
    smoothed): the way the hair flows at every pixel (sign-free)."""
    gx = cv2.Sobel(a, cv2.CV_32F, 1, 0, ksize=3)
    gy = cv2.Sobel(a, cv2.CV_32F, 0, 1, ksize=3)
    jxx = cv2.GaussianBlur(gx * gx, (0, 0), sigma)
    jyy = cv2.GaussianBlur(gy * gy, (0, 0), sigma)
    jxy = cv2.GaussianBlur(gx * gy, (0, 0), sigma)
    th = 0.5 * np.arctan2(2.0 * jxy, jxx - jyy) + np.pi / 2.0      # along the strands, not across
    return np.cos(th).astype(np.float32), np.sin(th).astype(np.float32)


def extend_strands(ink: np.ndarray, alpha: np.ndarray, ink_ids: np.ndarray, hair: np.ndarray, sw: float,
                   k: float, max_len: float = STRAND_LINK) -> tuple[np.ndarray, int, np.ndarray]:
    """Hair strands that stop in open hair are linked on in the HIDDEN ids ink,
    following the hair's own flow (the direction field of the drawn strands),
    until they meet the next line within max_len - so the hair closes into
    locks along its strands, never across them. A trace that leaves the hair
    or runs too long is dropped. Returns (ids ink, links made, a label image
    of the links: build() draws the long ones that end up as lock borders)."""
    H, W = ink.shape
    links = np.zeros((H, W), np.int32)
    ys, xs = np.nonzero(hair)
    if len(ys) == 0:
        return ink_ids, 0, links
    pad = 6
    y0, y1 = max(int(ys.min()) - pad, 0), min(int(ys.max()) + pad + 1, H)
    x0, x1 = max(int(xs.min()) - pad, 0), min(int(xs.max()) + pad + 1, W)
    sub = ink_ids[y0:y1, x0:x1]
    zone = cv2.dilate(hair[y0:y1, x0:x1].astype(np.uint8), _disk(14 * k)).astype(bool)
    vx, vy = _strand_flow(alpha[y0:y1, x0:x1], 7.0 * k)
    sk = hc.thin(ink[y0:y1, x0:x1] & zone)
    ends = hc._endpoints(sk) & zone
    hh, ww = sk.shape
    back_n = max(8, int(round(14 * k)))
    t0 = max(2.0, 0.9 * sw)
    step = 1.5
    nmax = int(max_len * k / step)
    ink2 = ink_ids.astype(np.uint8).copy()
    th = max(2, int(round(2.0 * k)))
    drawn = 0
    why = {"ends": int(ends.sum()), "tick": 0, "left": 0, "long": 0}
    for ey, ex in zip(*np.nonzero(ends)):
        seen = {(ey, ex)}
        cy, cx = ey, ex
        steps = 0
        while steps < back_n:
            nxt = None
            for dy, dx in _N8:
                q = (cy + dy, cx + dx)
                if 0 <= q[0] < hh and 0 <= q[1] < ww and sk[q] and q not in seen:
                    nxt = q
                    break
            if nxt is None:
                break
            seen.add(nxt)
            cy, cx = nxt
            steps += 1
        if steps < back_n * 0.7:
            why["tick"] += 1
            continue                                          # a tick, not a strand
        d = np.array([ex - cx, ey - cy], np.float64)          # (x, y)
        nd = np.hypot(*d)
        if nd < 1e-6:
            continue
        d /= nd
        pts = [(float(ex), float(ey))]
        px_, py_ = float(ex), float(ey)
        hit = False
        for i_ in range(nmax):
            iy, ix = int(round(py_)), int(round(px_))
            if 0 <= iy < hh and 0 <= ix < ww:
                fx, fy = float(vx[iy, ix]), float(vy[iy, ix])
                if fx * d[0] + fy * d[1] < 0:
                    fx, fy = -fx, -fy
                d = 0.7 * d + 0.3 * np.array([fx, fy])
                d /= max(np.hypot(*d), 1e-6)
            px_ += d[0] * step
            py_ += d[1] * step
            iy, ix = int(round(py_)), int(round(px_))
            if not (0 <= iy < hh and 0 <= ix < ww) or not zone[iy, ix]:
                why["left"] += 1
                break
            pts.append((px_, py_))
            if (i_ + 1) * step >= t0 and sub[iy, ix]:
                hit = True
                break
        if not hit or len(pts) < 2:
            if len(pts) >= nmax:
                why["long"] += 1
            continue
        poly = np.array([[x + x0, y + y0] for x, y in pts], np.float64)
        poly = np.vstack([poly, poly[-1] + d * 1.5])
        q = np.round(poly * 8).astype(np.int32).reshape(-1, 1, 2)
        cv2.polylines(ink2, [q], False, 1, th, cv2.LINE_8, 3)
        drawn += 1
        cv2.polylines(links, [q], False, drawn, 1, cv2.LINE_8, 3)
    EXT_STATS.append({**why, "linked": drawn})
    return ink2.astype(bool), drawn, links


def _hue_step(c1: np.ndarray, c2: np.ndarray) -> bool:
    """Two painted colours (L/2, a, b) that differ by HUE, not by light and
    shade: two chromatic colours a hue angle apart, a colour against a neutral
    (red / white, blue sky / white cloud), or black against white."""
    C1, C2 = float(np.hypot(c1[1], c1[2])), float(np.hypot(c2[1], c2[2]))
    if C1 >= COLEDGE_CHROMA and C2 >= COLEDGE_CHROMA:
        d = abs(np.degrees(np.arctan2(c1[2], c1[1]) - np.arctan2(c2[2], c2[1]))) % 360.0
        return min(d, 360.0 - d) >= COLEDGE_HUE_DEG
    if C1 >= COLEDGE_CHROMA or C2 >= COLEDGE_CHROMA:
        return abs(C1 - C2) >= COLEDGE_CHROMA_STEP
    return abs(float(c1[0]) - float(c2[0])) * 2.0 >= COLEDGE_LIGHT


def colour_edges(labels: np.ndarray, ink: np.ndarray, lab_img: np.ndarray, region_cls: np.ndarray,
                 sw: float, k: float, step: np.ndarray) -> tuple[np.ndarray, np.ndarray, dict]:
    """Strong hue edges of the flat cel-shaded source that Qwen did not draw
    (red / white umbrella panels, towel stripes, black / white checks, white
    cloud shapes on a big blue sky). A prop / backdrop region that the picture
    paints in 2-4 clearly different colours - a hue or chroma step, or a black
    / white step, never light and shade of one colour - gets the colour borders
    drawn as real lines in the page's pen (smoothed polylines). Garments are
    left alone (stripes on a shirt would only make slivers). On a prop every
    colour patch must reach the prop's outline (stripes, panels): a patch
    inside it is a gloss highlight or a print and stays undrawn. Texture (many
    small patches, a border much longer than the region's own outline) is
    left alone. On a big backdrop (sky, water) flat bands of one hue count
    too (ripple bands, cloud bands), but only where the source steps sharply
    from one flat tone to the other: a smooth gradient never gets a line.
    Every drawn border must be sharp in the source (`step`, source_step()).
    Returns (stroke alpha to add, its ink, info)."""
    H, W = labels.shape
    n = int(labels.max()) + 1
    counts = np.bincount(labels.ravel(), minlength=n)
    inkd = cv2.dilate(ink.astype(np.uint8), _disk(max(1.0, sw))).astype(bool)
    feat_all = np.stack([lab_img[..., 0] * (100.0 / 255.0) * 0.5, lab_img[..., 1] - 128.0,
                         lab_img[..., 2] - 128.0], -1).astype(np.float32)
    rng = np.random.default_rng(7)
    edges = np.zeros((H, W), bool)
    info = {"regions": 0, "checked": 0}
    sl = ndi.find_objects(labels + 1)
    crit = (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 25, 0.3)
    for r in range(n):
        c = int(region_cls[r])
        if counts[r] < COLEDGE_MIN_PX * k * k or c not in (C_OBJ, C_BG):
            continue
        box = sl[r]
        if box is None:
            continue
        mm = labels[box] == r
        free = mm & ~inkd[box]
        f = feat_all[box][free]
        if len(f) < 800:
            continue
        info["checked"] += 1
        big_bg = c == C_BG and counts[r] >= COLEDGE_BG_SHARE * H * W
        de_min = COLEDGE_DE_BG if big_bg else COLEDGE_DE
        smp = f[rng.choice(len(f), min(len(f), 24000), replace=False)]
        best = None
        for kk in (2, 3, 4):
            _c, lk, cen = cv2.kmeans(smp, kk, None, crit, 3, cv2.KMEANS_PP_CENTERS)
            share = np.bincount(lk.ravel(), minlength=kk) / float(len(lk))
            ok = share.min() >= 0.06
            for i in range(kk):
                for j in range(i + 1, kk):
                    if de_min > float(np.linalg.norm(cen[i] - cen[j])) or not (big_bg or _hue_step(cen[i], cen[j])):
                        ok = False
            if not ok:
                break
            best = cen
        if best is None:
            continue
        fb = feat_all[box]
        dist = np.stack([np.linalg.norm(fb - cc_, axis=-1) for cc_ in best], 0)
        votes = np.stack([cv2.GaussianBlur(((dist.argmin(0) == i) & mm).astype(np.float32), (0, 0), 3.0 * k)
                          for i in range(len(best))], 0)
        q = np.where(mm, votes.argmax(0), -1).astype(np.int32)
        # fold patches too small to be a stripe / panel / check into their surroundings
        small_px = COLEDGE_PIECE * k * k
        for _it in range(3):
            changed = False
            for i in range(len(best)):
                nc, cc_, st_, _c2 = cv2.connectedComponentsWithStats((q == i).astype(np.uint8), connectivity=8)
                bad = np.nonzero(st_[1:, cv2.CC_STAT_AREA] < small_px)[0] + 1
                if len(bad):
                    sel = np.isin(cc_, bad)
                    q[sel] = -2
                    changed = True
            if not changed:
                break
            holes = q == -2
            grown = _grow(np.where(holes, 0, q + 1), holes | (q >= 0)) - 1
            q = np.where(mm, grown, -1)
        parts = 0
        rim = mm & ~cv2.erode(mm.astype(np.uint8), _disk(max(2.0, 1.5 * sw))).astype(bool)
        inner = 0
        for i in range(len(best)):
            nc, cc_, _st, _c2 = cv2.connectedComponentsWithStats((q == i).astype(np.uint8), connectivity=8)
            parts += nc - 1
            if nc > 1:
                touch = np.zeros(nc, bool)
                touch[np.unique(cc_[rim & (cc_ > 0)])] = True
                inner += int((~touch[1:]).sum())
        if len(np.unique(q[mm])) < 2 or parts > 90 or (inner and not big_bg):
            continue
        e = _crack(np.where(mm, q, -1)) & cv2.erode(mm.astype(np.uint8), _disk(max(1.0, 0.6 * sw))).astype(bool)
        e &= ~inkd[box]
        # sharp in the source: each border piece must sit on a real colour step
        ne, ce, ste, _c3 = cv2.connectedComponentsWithStats(e.astype(np.uint8), connectivity=8)
        if ne > 1:
            sharp = step[box] >= COLEDGE_SHARP * de_min
            tot_e = np.bincount(ce.ravel(), minlength=ne).astype(np.float64)
            hit_e = np.bincount(ce.ravel(), weights=sharp.ravel().astype(np.float64), minlength=ne)
            good = hit_e / np.maximum(tot_e, 1.0) >= COLEDGE_SHARP_SHARE
            good[0] = False
            e = good[ce]
        perim = float(_crack(mm.astype(np.int32)).sum()) / 2.0
        if e.sum() / 2.0 > 6.0 * max(perim, 1.0) or e.sum() < 2 * COLEDGE_MIN_LEN * k:
            continue                                         # texture, or nothing worth a line
        edges[box] |= e
        info["regions"] += 1
    if not edges.any():
        return np.zeros((H, W), np.float32), np.zeros((H, W), bool), info
    sk = hc.thin(edges)
    sk = hc.prune_spurs(sk, max(2, int(round(6 * k))))
    sk = hc._remove_small(sk, max(4, int(round(COLEDGE_MIN_LEN * k))))
    a = hc._stroke_alpha(sk, max(2.0, sw), 1.6 * k)
    ink_add = a >= 0.5
    info["px"] = int(ink_add.sum())
    return a, ink_add, info


def edge_lines(labels: np.ndarray, ink: np.ndarray, step: np.ndarray, sw: float, k: float,
               links: np.ndarray | None = None):
    """A region border left open over more than EDGE_LINE_LEN px (a hairline,
    a leaf rim Qwen did not close) that sits on a sharp source edge is a real
    line the page skipped: it is drawn in the same pen. Open stretches on soft
    tone stay hidden. A hidden hair-strand link longer than EDGE_LINE_LEN
    that became a lock border is drawn too, as the strand it continues.
    Returns (stroke alpha, its ink, info)."""
    H, W = labels.shape
    crack = _crack(labels)
    sk_add = np.zeros((H, W), bool)
    info_l = 0
    if links is not None and links.any():
        near = cv2.dilate(crack.astype(np.uint8), _disk(2.0 * k + 0.5)).astype(bool)
        nl = int(links.max()) + 1
        tot_l = np.bincount(links.ravel(), minlength=nl).astype(np.float64)
        hit_l = np.bincount(links.ravel(), weights=near.ravel().astype(np.float64), minlength=nl)
        use = (tot_l > EDGE_LINE_LEN * k) & (hit_l / np.maximum(tot_l, 1.0) >= 0.5)
        use[0] = False
        sk_add = use[links]
        info_l = int(use.sum())
    inkx = ink | sk_add
    un = crack & ~cv2.dilate(inkx.astype(np.uint8), _disk(1.5)).astype(bool)
    n, cc, st, _c = cv2.connectedComponentsWithStats(un.astype(np.uint8), connectivity=8)
    info = {"drawn": 0, "left_open": 0, "strand_links_drawn": info_l}
    if n <= 1 and not sk_add.any():
        return np.zeros((H, W), np.float32), np.zeros((H, W), bool), info
    ext = np.maximum(st[:, cv2.CC_STAT_WIDTH], st[:, cv2.CC_STAT_HEIGHT]).astype(np.float64)
    tot = np.bincount(cc.ravel(), minlength=n).astype(np.float64)
    hit = np.bincount(cc.ravel(), weights=(step >= EDGE_LINE_STEP).ravel().astype(np.float64), minlength=n)
    long_ = ext > EDGE_LINE_LEN * k
    long_[0] = False
    good = long_ & (hit / np.maximum(tot, 1.0) >= EDGE_LINE_SHARE)
    info["drawn"] = int(good.sum())
    info["left_open"] = int((long_ & ~good).sum())
    if not good.any() and not sk_add.any():
        return np.zeros((H, W), np.float32), np.zeros((H, W), bool), info
    a = np.zeros((H, W), np.float32)
    if good.any():
        a = hc._stroke_alpha(hc.thin(good[cc]), max(2.0, sw), 1.6 * k)
    if sk_add.any():
        a = np.maximum(a, hc._stroke_alpha(sk_add, max(2.0, 0.8 * sw), 1.6 * k))
    return a, a >= 0.5, info


def merge_open(labels: np.ndarray, ink: np.ndarray, ink_ids: np.ndarray, lab_img, inst, inst_cls, person,
               k: float) -> tuple[np.ndarray, int]:
    """Last word on visible gaps: a border that still runs open over more than
    the gap the eye bridges ((GAP_DIFF + 6) px) between two regions of the
    same kind (two locks, two bits of rock) is not a border the page draws,
    so the two regions become one. Borders between two big different things
    stay; a small piece (under OPEN_SMALL px) joins its bigger neighbour."""
    lim = (GAP_DIFF + 6) * k
    merged = 0
    for _it in range(3):
        un = _crack(labels) & ~cv2.dilate(ink.astype(np.uint8), _disk(1.5)).astype(bool)
        n, cc, st, _c = cv2.connectedComponentsWithStats(un.astype(np.uint8), connectivity=8)
        ext = np.maximum(st[:, cv2.CC_STAT_WIDTH], st[:, cv2.CC_STAT_HEIGHT])
        bad = [i for i in range(1, n) if ext[i] > lim]
        if not bad:
            break
        nl = int(labels.max()) + 1
        g = Cells(labels, nl, ink_ids, lab_img, inst, inst_cls, person)
        did = 0
        for i in bad:
            x, y, w, h = st[i, :4]
            y0, y1, x0, x1 = max(y - 2, 0), y + h + 2, max(x - 2, 0), x + w + 2
            m = cv2.dilate((cc[y0:y1, x0:x1] == i).astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
            ids, cnt = np.unique(labels[y0:y1, x0:x1][m], return_counts=True)
            if len(ids) < 2:
                continue
            o = np.argsort(-cnt)
            a_, b_ = g.find(int(ids[o[0]])), g.find(int(ids[o[1]]))
            if g.area[a_] < g.area[b_]:
                a_, b_ = b_, a_
            if a_ == b_ or g.cls[a_] in (C_FP, C_FACE) or g.cls[b_] in (C_FP, C_FACE):
                continue
            if g.cls[a_] != g.cls[b_] and g.area[b_] >= OPEN_SMALL * k * k:
                continue                                       # two big different things: leave
            g.union(a_, b_)
            did += 1
        if not did:
            break
        labels, _u = g.labels(labels)
        merged += did
    return labels, merged


# =================================================================== build
def _person_zone(person: np.ndarray, inst: np.ndarray, inst_cls: np.ndarray, k: float) -> np.ndarray:
    """Where the strokes are the woman's own (never checked against the source):
    the person mask plus every figure-class SAM thing, grown by PERSON_PAD."""
    fig = person.copy()
    figcls = np.isin(inst_cls, FIGURE)
    has = inst >= 0
    fig[has] |= figcls[inst[has]]
    return cv2.dilate(fig.astype(np.uint8), _disk(PERSON_PAD * k)).astype(bool)


def _cells_pass(ink_ids, lab_img, inst, inst_cls, person, names, k):
    """trapped ball -> merges -> hidden closures, until the closures settle."""
    st_all = []
    for _p in range(3):
        cells, n0 = trapped_ball(ink_ids, k)
        labels, st, hair = merge_all(cells, n0, ink_ids, lab_img, inst, inst_cls, person, names, k)
        ink_ids, closed = add_closures(labels, ink_ids, k)
        st["closures_hidden"] = closed
        st_all.append(st)
        if not closed:
            break
    return labels, ink_ids, st_all, hair


def build(img_bgr: np.ndarray, page_gray: np.ndarray, masks, parts=None, page_aligned: bool = False) -> dict:
    t0 = time.time()
    H, W = img_bgr.shape[:2]
    k = _k(H, W)
    area = float(H * W)
    lab_img = cv2.cvtColor(cv2.bilateralFilter(img_bgr, 5, 24, 5), cv2.COLOR_BGR2LAB).astype(np.float32)
    inst, names, inst_cls, person = things(masks, parts, H, W)
    fm = hc.fit_masks(hc.merge_face_parts(masks or [], parts or []), H, W)
    face_box = hc._face_box(fm, H, W, pad=0.15)

    # 1) ink: the page's own strokes are the visible layer
    alpha, ink, ink_ids, ink_info = prepare_ink(page_gray, img_bgr, face_box, aligned=page_aligned)
    if not ink_info["ok_page"]:
        raise RuntimeError(f"Qwen page is not a usable line drawing (ink share {ink_info['ink_share']:.1%})")
    # 2) strokes Qwen invented on the background go
    zone = _person_zone(person, inst, inst_cls, k)
    step = source_step(img_bgr, k)
    ink_v, alpha, ver = verify_lines(ink, alpha, img_bgr, zone, k, step)
    ink_ids = (ink_ids & ~ink) | ink_v                        # frame carry stays, dropped strokes leave the ids too
    dropped = ink & ~ink_v
    ink = ink_v
    sw = stroke_width(ink)
    t_ink = time.time()

    # 3-5) cells + merges, closures hidden
    labels, ink_ids, passes, hair2 = _cells_pass(ink_ids, lab_img, inst, inst_cls, person, names, k)
    t_cells = time.time()
    # hair drawn as open strands (too few closed locks): strands linked on (hidden), once more
    gh = Cells(labels, int(labels.max()) + 1, ink_ids, lab_img, inst, inst_cls, person)
    hair_px = (gh.cls == C_HAIR)[labels]
    linked = 0
    links = np.zeros((H, W), np.int32)
    if hair_px.mean() >= 0.03 and int((gh.cls == C_HAIR).sum()) < HAIR_LOCKS[0]:
        ink_ids, linked, links = extend_strands(ink, alpha, ink_ids, hair_px, sw, k)
        if linked:
            labels, ink_ids, p2, hair2 = _cells_pass(ink_ids, lab_img, inst, inst_cls, person, names, k)
            passes += p2
    # 6) colour edges Qwen skipped become real lines, once more
    alpha_q, ink_q = alpha.copy(), ink.copy()
    gc = Cells(labels, int(labels.max()) + 1, ink_ids, lab_img, inst, inst_cls, person)
    a_col, ink_col, col_info = colour_edges(labels, ink_ids, lab_img, gc.cls, sw, k, step)
    if ink_col.any():
        alpha = np.maximum(alpha, a_col)
        ink = ink | ink_col
        ink_ids = ink_ids | ink_col
        labels, ink_ids, p3, hair2 = _cells_pass(ink_ids, lab_img, inst, inst_cls, person, names, k)
        passes += p3
    # 6b) long open borders on sharp source edges become drawn lines (labels stay as they are)
    a_edge, ink_edge, edge_info = edge_lines(labels, ink, step, sw, k, links)
    if ink_edge.any():
        alpha = np.maximum(alpha, a_edge)
        ink = ink | ink_edge
        ink_col = ink_col | ink_edge
    labels, open_merged = merge_open(labels, ink, ink_ids, lab_img, inst, inst_cls, person, k)
    # a drawn colour edge that no longer bounds a region (a footprint folded into the sand) goes again
    stray_n = 0
    if ink_col.any():
        crack_f = cv2.dilate(_crack(labels).astype(np.uint8), _disk(max(2.0, sw))).astype(bool)
        nc, cc_c, _sc, _cc = cv2.connectedComponentsWithStats(ink_col.astype(np.uint8), connectivity=8)
        tot_c = np.bincount(cc_c.ravel(), minlength=nc).astype(np.float64)
        hit_c = np.bincount(cc_c.ravel(), weights=crack_f.ravel().astype(np.float64), minlength=nc)
        stray = hit_c / np.maximum(tot_c, 1.0) < 0.5
        stray[0] = False
        if stray.any():
            gone = stray[cc_c]
            zone = cv2.dilate(gone.astype(np.uint8), _disk(2.0)).astype(bool)
            alpha = np.where(zone, alpha_q, alpha)
            ink = np.where(gone, ink_q, ink)
            ink_col = ink_col & ~gone
            stray_n = int(stray.sum())
    n = int(labels.max()) + 1
    t_merge = time.time()
    st = {**passes[-1], "passes": len(passes), "strands_linked": linked, "colour_edges": col_info,
          "edge_lines": edge_info, "open_merged": open_merged, "stray_edges_removed": stray_n,
          "verify": ver}

    # region things (majority instance) and classes
    gf = Cells(labels, n, ink_ids, lab_img, inst, inst_cls, person)
    region_inst, region_cls = gf.inst.copy(), gf.cls.copy()
    counts = gf.area.astype(np.int64)
    widths = gf.width

    # 7) lines: one black pen, exactly the page's strokes (+ drawn colour edges)
    crack = _crack(labels)
    inkd_v = cv2.dilate(ink.astype(np.uint8), _disk(1.5)).astype(bool)
    unlined = crack & ~inkd_v
    border_len = float(crack.sum())
    unlined_share = float(unlined.sum()) / max(border_len, 1.0)
    # longest unlined stretch of any border (visible gap in a region outline)
    nu, _ccu, stu, _c = cv2.connectedComponentsWithStats(unlined.astype(np.uint8), connectivity=8)
    longest_gap = float(np.maximum(stu[1:, cv2.CC_STAT_WIDTH], stu[1:, cv2.CC_STAT_HEIGHT]).max()) if nu > 1 else 0.0
    a_line = np.clip(alpha, 0.0, 1.0).astype(np.float32)

    def render(base: np.ndarray) -> np.ndarray:
        a3 = a_line[..., None]
        out = base.astype(np.float32) * (1.0 - a3) + np.array(INK, np.float32)[None, None, :] * a3
        return np.clip(out + 0.5, 0, 255).astype(np.uint8)

    # 8) palette + numbers
    seg_order = sorted(set(range(len(names))), key=lambda i: (int(inst_cls[i]), names[i]))
    seg_names = []
    name_idx = {}
    for i in seg_order:
        nm = names[i]
        if nm not in name_idx:
            name_idx[nm] = len(seg_names)
            seg_names.append(nm)
    for nm in ("figure", "background"):
        name_idx[nm] = len(seg_names)
        seg_names.append(nm)
    ni = len(inst_cls) - 1
    region_seg = np.array([name_idx[names[int(i)]] if int(i) < ni else
                           name_idx["figure" if region_cls[r] == C_FIG else "background"]
                           for r, i in enumerate(region_inst)], np.int64)
    seg = np.full((H, W), name_idx["background"], np.int32)
    has = inst >= 0
    seg[has] = np.array([name_idx[nm] for nm in names], np.int32)[inst[has]]
    line_mask = a_line > 0.5
    target = int(np.clip(round(n / 4.2), COLORS_OK[0] + 2, COLORS_OK[1] - 6))
    pal_lab, region_color, order_info = hc.palette_per_object(labels, n, lab_img, line_mask, region_seg,
                                                              seg_names, counts, target)
    pal_bgr = cv2.cvtColor(np.clip(pal_lab, 0, 255).reshape(1, -1, 3).astype(np.uint8),
                           cv2.COLOR_LAB2BGR).reshape(-1, 3)
    palette = [f"#{b[2]:02x}{b[1]:02x}{b[0]:02x}" for b in pal_bgr]
    points = label_points(labels, n, a_line)
    s720 = min(H, W) / 720.0
    em_min = np.array([hc.NUM_EM_MIN * s720 * (0.62 if region_cls[r] == C_FP else 1.0) for r in range(n)])

    # 9) metrics + automatic check
    def cnt(c):
        return int((region_cls == c).sum())
    eye_n = sum(1 for r in range(n) if region_cls[r] == C_FP and int(region_inst[r]) < ni
                and names[int(region_inst[r])] in ("eyes", "eye", "iris", "pupil"))
    brow_n = sum(1 for r in range(n) if region_cls[r] == C_FP and int(region_inst[r]) < ni
                 and names[int(region_inst[r])] in ("eyebrows", "eyebrow"))
    lip_n = sum(1 for r in range(n) if region_cls[r] == C_FP and int(region_inst[r]) < ni
                and names[int(region_inst[r])] in LIP_WORDS)
    split_skin = 0
    gkeys = [_group_key(gf, r, names) for r in range(n)]
    for a in range(n):
        for b in gf.adj[a]:
            if a < b and gkeys[a] is not None and gkeys[a] == gkeys[b] and _group_join(gf, a, b, gkeys[a]):
                split_skin += 1
    below = [r for r in range(n) if counts[r] < AMIN[int(region_cls[r])] * k * k * 0.999
             or widths[r] < WMIN[int(region_cls[r])] * k * 0.999]
    hair_locks = cnt(C_HAIR)
    face_box0 = hc._face_box(fm, H, W, pad=0.0)
    face_share = 0.0
    if face_box0:
        y0, y1, x0, x1 = face_box0
        face_share = (y1 - y0) * (x1 - x0) / area
    isl = islands_left(labels, region_inst, region_cls)
    bg_r = np.isin(region_cls, (C_BG,))
    largest_bg = float(counts[bg_r].max()) / area if bg_r.any() else 0.0
    metrics = {
        "regions": int(n), "colors": len(palette),
        "smallest_region_px": int(counts.min()), "median_region_px": int(np.median(counts)),
        "largest_region_share": round(float(counts.max()) / area, 3),
        "largest_background_share": round(largest_bg, 3),
        "narrowest_region_px": round(float(widths.min()), 1),
        "regions_below_class_min": len(below),
        "figure_regions": int(np.isin(region_cls, FIGURE).sum()), "background_regions": cnt(C_BG),
        "object_regions": cnt(C_OBJ),
        "hair_locks": hair_locks, "hair": hair2,
        "face_skin_regions": cnt(C_FACE), "face_parts": {"eyes": eye_n, "eyebrows": brow_n, "lips": lip_n},
        "face_box_share": round(face_share, 4),
        "skin_regions": cnt(C_SKIN), "split_skin_pairs": split_skin, "same_thing_islands": isl,
        "border_unlined_share": round(unlined_share, 4), "longest_border_gap_px": round(longest_gap, 1),
        "stroke_width_px": round(sw, 2),
        "merges": st, "things": sorted(set(names)), "ink": ink_info,
        "seconds": {"ink": round(t_ink - t0, 1), "cells": round(t_cells - t_ink, 1),
                    "merge": round(t_merge - t_cells, 1), "total": round(time.time() - t0, 1)},
    }
    metrics.update(verdict(metrics, k))
    return {"labels": labels, "region_color": region_color, "palette": palette, "palette_lab": pal_lab,
            "points": points, "counts": counts, "seg": seg, "seg_names": seg_names, "region_seg": region_seg,
            "line": line_mask, "render": render, "em_min": em_min, "metrics": metrics,
            "region_cls": region_cls, "alpha_line": a_line,
            "debug": {"dropped": dropped, "colour_edges": ink_col, "hidden": ink_ids & ~ink}}


def verdict(m: dict, k: float = 1.0) -> dict:
    """The automatic check (the look review's rules as numbers)."""
    f = []
    if not REGIONS[0] <= m["regions"] <= REGIONS[1]:
        f.append(f"regions {m['regions']} outside {REGIONS[0]}-{REGIONS[1]}")
    if not COLORS_OK[0] <= m["colors"] <= COLORS_OK[1]:
        f.append(f"colours {m['colors']} outside {COLORS_OK[0]}-{COLORS_OK[1]}")
    if m["largest_region_share"] >= LARGEST_OK:
        f.append(f"largest region {m['largest_region_share']:.0%} >= {LARGEST_OK:.0%}")
    if m["regions_below_class_min"]:
        f.append(f"{m['regions_below_class_min']} regions below their tap size")
    if m["split_skin_pairs"]:
        f.append(f"{m['split_skin_pairs']} skin / face areas split in two")
    if m["same_thing_islands"]:
        f.append(f"{m['same_thing_islands']} islands inside a region of the same thing")
    if m["face_skin_regions"] > 2:
        f.append(f"face skin in {m['face_skin_regions']} regions")
    if m["face_box_share"] >= 0.008:
        fp = m["face_parts"]
        if fp["eyes"] < 1:
            f.append("no eye region")
        if fp["lips"] < 1:
            f.append("no lip region")
    h = m.get("hair") or {}
    if h.get("hair_area_share", 0) >= 0.04 and not HAIR_LOCKS[0] <= m["hair_locks"] <= HAIR_LOCKS[1]:
        f.append(f"hair in {m['hair_locks']} locks (want {HAIR_LOCKS[0]}-{HAIR_LOCKS[1]})")
    if m["border_unlined_share"] > 0.06:
        f.append(f"{m['border_unlined_share']:.1%} of the borders are not on a drawn line")
    if m.get("longest_border_gap_px", 0) > (GAP_DIFF + 6) * k:
        f.append(f"a region border runs {m['longest_border_gap_px']:.0f} px without a drawn line")
    return {"verdict": "pass" if not f else "fail", "fails": f}


def debug_regions(labels: np.ndarray, res: dict, dest, scale: float = 0.5) -> None:
    """Random colour per region with the dark border pen on top (review aid)."""
    n = int(labels.max()) + 1
    rng = np.random.default_rng(5)
    col = rng.integers(60, 255, (n, 3), dtype=np.uint8)
    img = col[labels]
    img = res["render"](img)
    if scale != 1.0:
        img = cv2.resize(img, None, fx=scale, fy=scale, interpolation=cv2.INTER_AREA)
    cv2.imwrite(str(dest), img, [cv2.IMWRITE_JPEG_QUALITY, 88])


def debug_lines(img_bgr: np.ndarray, res: dict, dest, scale: float = 0.5) -> None:
    """Review aid: the line layer over a faded picture; red = Qwen strokes
    dropped as invented, blue = colour edges drawn, green = hidden closures
    (ids map only, never drawn)."""
    H, W = img_bgr.shape[:2]
    white = np.full((H, W, 3), 255, np.uint8)
    ov = res["render"](cv2.addWeighted(img_bgr, 0.35, white, 0.65, 0))
    dbg = res.get("debug") or {}
    k3 = np.ones((3, 3), np.uint8)
    if dbg.get("dropped") is not None:
        ov[cv2.dilate(dbg["dropped"].astype(np.uint8), k3) > 0] = (0, 0, 255)
    if dbg.get("colour_edges") is not None:
        ov[dbg["colour_edges"]] = (255, 80, 0)
    if dbg.get("hidden") is not None:
        ov[cv2.dilate(dbg["hidden"].astype(np.uint8), k3) > 0] = (0, 190, 0)
    if scale != 1.0:
        ov = cv2.resize(ov, None, fx=scale, fy=scale, interpolation=cv2.INTER_AREA)
    cv2.imwrite(str(dest), ov, [cv2.IMWRITE_JPEG_QUALITY, 88])
