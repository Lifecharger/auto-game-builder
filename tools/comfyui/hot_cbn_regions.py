"""Hot CBN region builder v2 (2026-12-05): structure first, lines second.

Round 1 built regions from the cells of a traced edge drawing (MTEED) and got
"traced" pages: hair as crack mosaics, faces cut by shadow lines, eyes in
shards, backgrounds as wandering blobs, lace as mosaics. v2 inverts it:

  1. things    SAM masks (whole picture + zoomed face crop) are snapped to the
               picture's edges (guided filter) and claimed in a fixed order:
               face parts > jewellery > face > hair > hands > garments > skin >
               objects > the person > backdrops. Every pixel belongs to one
               thing; each thing has a class (face part, face, hair, skin,
               garment, object, background).
  2. regions   per class, never by edge tracing:
               - face parts: one region per eye, per brow, upper lip, lower
                 lip (split on the mouth line when SAM gives one lip mask),
                 teeth folded into a lip when tiny. Missing brows are found
                 as the dark arc above each eye.
               - face: ONE region (nose included). Nose / eye / lip details
                 are thin open strokes, never borders.
               - hair: locks. The hair's own flow field (structure tensor) is
                 used to smear the lightness ALONG the strands (line integral
                 convolution), so tone classes become long bands; 3-9 locks
                 split on the dark partings.
               - skin: one region per body part, big lit/shaded areas split in
                 two along a smooth tone border.
               - garments / objects / backdrops: mask-aware heavy blur (lace,
                 embroidery, bokeh and sequins vanish) -> k-means in Lab ->
                 smooth label boundaries. Backdrops are capped (~45 regions).
               All classes: minimum area and width per class (tap size at
               phone zoom; numbers never touch lines), thin bands merged
               (no doubled contours), every region one connected piece.
  3. smoothing every region border is smoothed with a per-class Gaussian
               label vote (no jaggies, no 1 px necks), then traced as strokes.
  4. lines     borders only, steady pen weights: figure silhouette boldest,
               object outlines bold, figure inner borders medium, backdrop
               borders thin, face parts fine. Thin grey detail strokes from
               the MTEED skeleton: hair strokes only when long and following
               the flow, face strokes only around eyes / nose / lips, nothing
               short anywhere.
  5. palette   per thing, ~n/2.6 colours (30-90), numbers sized to fit inside
               the line.

All numpy / cv2. Input arrays come from hot_cbn_batch (stage cache).
"""
from __future__ import annotations

import time

import cv2
import numpy as np

import hot_cbn as hc
from kid_cbn import _delta_e

REF = 1440.0                                   # every px constant is at this short side

C_FP, C_FACE, C_HAIR, C_SKIN, C_GARM, C_OBJ, C_BG = range(7)
CLASS_NAMES = ("facepart", "face", "hair", "skin", "garment", "object", "background")
FIGURE = (C_FP, C_FACE, C_HAIR, C_SKIN, C_GARM)

AMIN = {C_FP: 90, C_FACE: 3000, C_HAIR: 3200, C_SKIN: 2600, C_GARM: 1800, C_OBJ: 1300, C_BG: 7000}
WMIN = {C_FP: 5, C_FACE: 30, C_HAIR: 30, C_SKIN: 26, C_GARM: 24, C_OBJ: 11, C_BG: 34}
SIGMA = {C_FP: 1.3, C_FACE: 3.0, C_HAIR: 6.0, C_SKIN: 5.0, C_GARM: 4.0, C_OBJ: 3.0, C_BG: 9.0}
BLUR = {C_SKIN: 18.0, C_GARM: 9.0, C_OBJ: 7.0, C_BG: 18.0}        # mask-aware colour blur
BLUR_SOFT_BG = 52.0                                               # a blurred / bokeh backdrop
A_UNIT = {C_GARM: 10000, C_OBJ: 12000, C_BG: 40000}               # px per k-means class
KMAX = {C_GARM: 9, C_OBJ: 5, C_BG: 6}
SOFT_SHARP = 0.003           # backdrop sharpness (mean |Laplacian|) below this = blurred / bokeh
TEX_PROB = 0.25              # mean MTEED edge prob inside a thing above this = lace / sequins / print
BLUR_TEX = 26.0              # texture zone: blurred this hard, at most TEX_KMAX panels
TEX_KMAX = 3
SHEER_WORDS = {"stockings", "stocking", "tights", "pantyhose", "fishnet", "fishnets", "lace", "mesh", "veil", "sheer",
               "sequins", "sequin", "embroidery", "net", "tulle", "chiffon", "lace corset", "lace top", "lace dress"}
ZONE_MAX = 0.07              # a backdrop / prop zone bigger than this share of the page is cut into gradient panels
FOLD_MIN = 60000.0           # a plain fabric zone this big is cut along its folds
THING_MAX = 34               # one garment / prop never ends as more regions than this
FOLD_UNIT = 30000.0          # px per fold panel
NARROW_W = 115.0             # a part narrower than this (stocking leg, arm, strap) keeps one tone
SEAM_DE = {C_SKIN: 16.0, C_GARM: 12.0, C_BG: 6.0}
SEAM_PROB = 0.22             # a border between two things of one class with less MTEED edge than this is fake
DETAIL_MIN = {C_FP: 10, C_FACE: 14, C_HAIR: 60, C_SKIN: 90, C_GARM: 60, C_OBJ: 50, C_BG: 120}
BAND_W, BAND_ELONG = 34.0, 14.0               # thin long strips (parallel doubles) merge away

REGIONS_OK = (100, 700)      # reference page: ~45 numbers visible at 0% + >=83 colours -> ~100-160 regions
REGIONS_AIM = (125, 360)
COLORS_OK = (30, 90)
BG_MAX = 46
LARGEST_OK = 0.25

# pen (px at 1440): silhouette, object outline, figure inner border, backdrop
# border, face-part border, grey detail stroke
PEN = {"sil": 8.0, "obj": 5.6, "inner": 4.2, "bg": 3.0, "fine": 2.6, "detail": 1.8}
INK = (34, 30, 30)
INK_DETAIL = (96, 90, 90)
PAGE_GREY = hc.PAGE_GREY
NUM_EM = {"min": 15.0, "min_fp": 10.0}

FACEPART_WORDS = {"eyes", "eye", "eyebrows", "eyebrow", "lips", "lip", "upper lip", "lower lip", "mouth", "teeth"}
FACE_WORDS = {"face"}
SKIP_WORDS = {"head", "scene", "garment", "fabric"}   # SAM masks that span several things (head = face + hair + crown)
HAIR_WORDS = set(hc.HAIR_WORDS) | {"hairstyle", "long hair", "curly hair", "wavy hair"}
SKIN_WORDS = set(hc.SKIN_WORDS) | {"ear", "ears", "feet", "foot", "fingers", "thigh", "thighs", "knee", "knees",
                                   "shoulder", "neck", "hand", "hands"}
HAND_WORDS = {"hand", "hands", "fingers"}
JEWEL_WORDS = {"earring", "earrings", "necklace", "bracelet", "ring", "choker", "pendant", "jewelry", "jewellery",
               "crown", "tiara", "headpiece", "watch", "brooch", "hair clip"}
PERSON_MASK_WORDS = set(hc.PERSON_MASK_WORDS)
SURFACE_WORDS = {"background", "backdrop", "sky", "ground", "floor", "wall", "walls", "grass", "field", "sand",
                 "water", "sea", "ocean", "road", "street", "ceiling", "beach", "scene", "room", "city",
                 "night sky", "clouds", "cloud", "forest", "trees", "mountains", "mountain", "fog", "mist",
                 "smoke", "shadows", "darkness", "landscape", "horizon", "waves", "lagoon", "pavement",
                 "sidewalk", "carpet", "rug", "curtain", "curtains"}
NOT_THINGS = {"skin", "woman", "person", "girl", "lady", "model", "body"}


TRACE: list = []                 # per-thing split decisions of the last build (debug / asset.json)


def _k(H: int, W: int) -> float:
    return min(H, W) / REF


# ---------------------------------------------------------------- helpers
def _guided(I: np.ndarray, p: np.ndarray, r: int, eps: float) -> np.ndarray:
    k = (2 * r + 1, 2 * r + 1)
    mI = cv2.boxFilter(I, -1, k)
    mp = cv2.boxFilter(p, -1, k)
    a = (cv2.boxFilter(I * p, -1, k) - mI * mp) / (cv2.boxFilter(I * I, -1, k) - mI * mI + eps)
    b = mp - a * mI
    return cv2.boxFilter(a, -1, k) * I + cv2.boxFilter(b, -1, k)


def _bbox(m: np.ndarray, pad: int, H: int, W: int):
    ys = np.flatnonzero(m.any(1))
    xs = np.flatnonzero(m.any(0))
    if len(ys) == 0:
        return None
    return max(ys[0] - pad, 0), min(ys[-1] + 1 + pad, H), max(xs[0] - pad, 0), min(xs[-1] + 1 + pad, W)


def _refine(mask: np.ndarray, guide: np.ndarray, k: float) -> np.ndarray:
    """A SAM mask (made at the picture's native size, x2 blocky after the
    upscale) snapped onto the picture's own edges with a guided filter."""
    H, W = guide.shape
    if mask.shape != (H, W):
        soft = cv2.resize(mask.astype(np.float32), (W, H), interpolation=cv2.INTER_LINEAR)
    else:
        soft = mask.astype(np.float32)
    r = max(2, int(round(7 * k)))
    bb = _bbox(soft > 0.05, 4 * r, H, W)
    if bb is None:
        return np.zeros((H, W), bool)
    y0, y1, x0, x1 = bb
    q = _guided(guide[y0:y1, x0:x1], cv2.GaussianBlur(soft[y0:y1, x0:x1], (0, 0), 1.2 * k), r, 2e-3)
    out = np.zeros((H, W), bool)
    out[y0:y1, x0:x1] = q > 0.5
    return out


def _masked_blur(img: np.ndarray, m: np.ndarray, sigma: float) -> np.ndarray:
    """Normalised convolution: blur that only mixes pixels of the mask (no
    colour bleeding in from the neighbour across the border)."""
    mf = m.astype(np.float32)
    den = cv2.GaussianBlur(mf, (0, 0), sigma)
    if img.ndim == 3:
        num = cv2.GaussianBlur(img * mf[..., None], (0, 0), sigma)
        return num / np.maximum(den, 1e-4)[..., None]
    return cv2.GaussianBlur(img * mf, (0, 0), sigma) / np.maximum(den, 1e-4)


def _vote_smooth(lab: np.ndarray, sigmas: np.ndarray, valid: np.ndarray | None = None) -> np.ndarray:
    """Gaussian label vote: every label's indicator is blurred (its own sigma)
    and each pixel takes the strongest. Removes jaggies and 1-2 px necks; a
    small sigma keeps small shapes (face parts) crisp."""
    H, W = lab.shape
    n = int(lab.max()) + 1
    best = np.full((H, W), -1.0, np.float32)
    out = lab.copy()
    flat = lab.ravel()
    order = np.argsort(flat, kind="stable")
    cuts = np.searchsorted(flat[order], np.arange(n + 1))
    for r in range(n):
        idx = order[cuts[r]:cuts[r + 1]]
        if len(idx) == 0:
            continue
        sg = float(sigmas[r])
        pad = int(3 * sg) + 2
        yy, xx = idx // W, idx % W
        y0, y1 = max(yy.min() - pad, 0), min(yy.max() + 1 + pad, H)
        x0, x1 = max(xx.min() - pad, 0), min(xx.max() + 1 + pad, W)
        patch = (lab[y0:y1, x0:x1] == r).astype(np.float32)
        g = cv2.GaussianBlur(patch, (0, 0), sg) if sg > 0.3 else patch
        b = best[y0:y1, x0:x1]
        upd = g > b
        if valid is not None:
            upd &= valid[y0:y1, x0:x1]
        b[upd] = g[upd]
        out[y0:y1, x0:x1][upd] = r
    return out


def _components(lab: np.ndarray) -> tuple[np.ndarray, np.ndarray]:
    """Split every label into 4-connected pieces. Returns (pieces, parent
    label of each piece)."""
    pieces, n = hc._label_pieces(lab.astype(np.int32))
    parent = np.zeros(n, np.int64)
    parent[pieces.ravel()] = lab.ravel()
    return pieces, parent


def _adjacency(lab: np.ndarray, n: int, prob: np.ndarray | None = None):
    """Region pairs that touch (4-neighbours): (a, b, shared px[, summed
    edge probability along the shared border])."""
    a = lab[:, :-1].ravel()
    b = lab[:, 1:].ravel()
    m = a != b
    a2 = lab[:-1, :].ravel()
    b2 = lab[1:, :].ravel()
    m2 = a2 != b2
    A = np.concatenate([a[m], a2[m2]]).astype(np.int64)
    B = np.concatenate([b[m], b2[m2]]).astype(np.int64)
    lo, hi = np.minimum(A, B), np.maximum(A, B)
    if len(lo) == 0:
        z = np.zeros(0, np.int64)
        return (z, z, z) if prob is None else (z, z, z, np.zeros(0))
    uk, inv, cnt = np.unique(lo * n + hi, return_inverse=True, return_counts=True)
    if prob is None:
        return uk // n, uk % n, cnt
    pa = np.maximum(prob[:, :-1], prob[:, 1:]).ravel()[m]
    pb = np.maximum(prob[:-1, :], prob[1:, :]).ravel()[m2]
    ps = np.bincount(inv, weights=np.concatenate([pa, pb]).astype(np.float64), minlength=len(uk))
    return uk // n, uk % n, cnt, ps


def _widths(lab: np.ndarray, n: int) -> np.ndarray:
    dt = cv2.distanceTransform(np.pad(hc._not_border(lab), 1), cv2.DIST_L2, 5)[1:-1, 1:-1]
    w = np.zeros(n)
    np.maximum.at(w, lab.ravel(), dt.ravel())
    return w * 2.0


def _kmeans_px(feat: np.ndarray, K: int, seed: int = 7) -> tuple[np.ndarray, np.ndarray]:
    """k-means on N x d pixels (subsampled for speed), every pixel assigned."""
    N = len(feat)
    if K <= 1 or N < K * 20:
        return np.zeros(N, np.int32), feat.mean(0, keepdims=True)
    rng = np.random.default_rng(seed)
    sub = feat[rng.choice(N, min(N, 40000), replace=False)] if N > 40000 else feat
    crit = (cv2.TERM_CRITERIA_EPS + cv2.TERM_CRITERIA_MAX_ITER, 30, 0.2)
    cv2.setRNGSeed(seed)
    _c, _l, cen = cv2.kmeans(sub.astype(np.float32), K, None, crit, 2, cv2.KMEANS_PP_CENTERS)
    d = ((feat[:, None, :] - cen[None, :, :]) ** 2).sum(2)
    return d.argmin(1).astype(np.int32), cen


def _merge_close_centres(lbl: np.ndarray, cen: np.ndarray, de: float) -> np.ndarray:
    """Fuse k-means classes closer than `de` (Lab) - a flat area stays one."""
    K = len(cen)
    root = np.arange(K)
    for i in range(K):
        for j in range(i + 1, K):
            if np.linalg.norm(cen[i] - cen[j]) < de:
                ri, rj = root[i], root[j]
                root[root == rj] = ri
    _u, inv = np.unique(root, return_inverse=True)
    return inv[lbl].astype(np.int32)


# ---------------------------------------------------------------- things
def _word(n: str) -> str:
    return str(n).strip().lower()


def _thing_class(name: str, mask: np.ndarray, person: np.ndarray, share: float) -> int | None:
    n = _word(name)
    if n in FACEPART_WORDS or n in SKIP_WORDS:
        return None                                   # face parts come from the face crop
    if n in FACE_WORDS:
        return C_FACE
    if n in HAIR_WORDS:
        return C_HAIR
    if n in SKIN_WORDS or n in ("skin", "body"):
        return C_SKIN
    if n in PERSON_MASK_WORDS:
        return C_GARM
    if n in JEWEL_WORDS or n in hc.PERSON_WORDS:
        return C_GARM
    inside = float((mask & person).sum()) / max(float(mask.sum()), 1.0)
    if n in SURFACE_WORDS or share > 0.15:
        return C_BG if inside < 0.6 else C_GARM
    return C_GARM if inside >= 0.6 else C_OBJ


def _tier(name: str, cls: int) -> int:
    n = _word(name)
    if n in JEWEL_WORDS:
        return 1
    if cls == C_FACE:
        return 2
    if cls == C_HAIR:
        return 3
    if n in HAND_WORDS:
        return 4
    if cls == C_GARM and n not in PERSON_MASK_WORDS:
        return 5
    if cls == C_SKIN:
        return 6
    if cls == C_OBJ:
        return 7
    if n in PERSON_MASK_WORDS:
        return 8
    return 9


def _face_fill(face: np.ndarray, lab0: np.ndarray, k: float):
    """SAM's face mask often stops short on the shadow side, and the hair
    then owns a strip of cheek. Inside the face's convex hull, pixels of the
    face's own skin hue (lighter or darker) are face too."""
    if face.sum() < 2000 * k * k:
        return None
    n, cc, st, _c = cv2.connectedComponentsWithStats(face.astype(np.uint8), connectivity=4)
    big = 1 + int(np.argmax(st[1:, cv2.CC_STAT_AREA]))
    main = (cc == big).astype(np.uint8)
    cnts, _h = cv2.findContours(main, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_NONE)
    if not cnts:
        return None
    hull = np.zeros_like(main)
    cv2.fillPoly(hull, [cv2.convexHull(max(cnts, key=cv2.contourArea))], 1)
    cand = hull.astype(bool) & ~face
    if not cand.any():
        return None
    ab = lab0[..., 1:][main.astype(bool)]
    med_ab = np.median(ab, 0)
    med_l = float(np.median(lab0[..., 0][main.astype(bool)]))
    d_ab = np.sqrt(((lab0[..., 1:] - med_ab) ** 2).sum(-1))
    near = cv2.dilate(main, cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (int(60 * k) | 1,) * 2)).astype(bool)
    ok = cand & near & (d_ab < 8.0) & (np.abs(lab0[..., 0] - med_l) < 26.0)   # gold / hair of skin hue stays out
    r = int(4 * k) | 1
    ok = cv2.morphologyEx(ok.astype(np.uint8), cv2.MORPH_OPEN,
                          cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))).astype(bool)
    return ok if ok.sum() >= 200 * k * k else None


def face_parts(parts, lab0: np.ndarray, face: np.ndarray, k: float):
    """Face-crop SAM masks -> fixed face structure: [(name, mask)] with one
    mask per eye, per brow, upper lip, lower lip (+ teeth when big enough),
    and the nose mask (detail zone only, never a region)."""
    H, W = face.shape
    got = {}
    for name, m, _s in parts:
        n = _word(name)
        if m.shape != (H, W):
            m = cv2.resize(m.astype(np.uint8), (W, H), interpolation=cv2.INTER_NEAREST) > 0
        got[n] = got.get(n, np.zeros((H, W), bool)) | m

    def smooth(m, s=1.2):
        return cv2.GaussianBlur(m.astype(np.float32), (0, 0), s * k) > 0.5

    def comps(m, keep, min_px):
        n, lab, st, _c = cv2.connectedComponentsWithStats(m.astype(np.uint8), connectivity=8)
        idx = [i for i in range(1, n) if st[i, cv2.CC_STAT_AREA] >= min_px]
        idx = sorted(idx, key=lambda i: -st[i, cv2.CC_STAT_AREA])[:keep]
        if idx:
            big = st[idx[0], cv2.CC_STAT_AREA]
            idx = [i for i in idx if st[i, cv2.CC_STAT_AREA] >= 0.2 * big]
        return [lab == i for i in sorted(idx, key=lambda i: st[i, cv2.CC_STAT_LEFT])]

    out = []
    zone = cv2.dilate(face.astype(np.uint8), np.ones((int(30 * k) | 1,) * 2, np.uint8)).astype(bool) \
        if face.any() else np.ones((H, W), bool)
    eyes = comps(smooth(got.get("eyes", np.zeros((H, W), bool)) & zone), 2, int(60 * k * k))
    for i, m in enumerate(eyes):
        out.append(("eye", m))
    brows = comps(smooth(got.get("eyebrows", np.zeros((H, W), bool)) & zone), 2, int(60 * k * k))
    if len(brows) < len(eyes):
        brows = _brow_fallback(eyes, brows, lab0, face, k)
    for m in brows:
        out.append(("eyebrow", m))
    up, lo = _lips(got, lab0, zone, k)
    teeth = smooth(got.get("teeth", np.zeros((H, W), bool)) & zone, 0.8)
    if up is not None and teeth.any():
        t = teeth & ~up & ~(lo if lo is not None else np.zeros_like(teeth))
        if t.sum() >= 160 * k * k:
            out.append(("teeth", t))
        else:
            up = up | t
    if up is not None:
        out.append(("upper lip", up))
    if lo is not None:
        out.append(("lower lip", lo))
    nose = got.get("nose")
    return out, (nose & zone if nose is not None else None)


def _lips(got: dict, lab0: np.ndarray, zone: np.ndarray, k: float):
    H, W = zone.shape
    empty = np.zeros((H, W), bool)
    U = got.get("upper lip", empty) & zone
    Lo = got.get("lower lip", empty) & zone
    Li = got.get("lips", empty) & zone
    Mo = got.get("mouth", empty) & zone
    if U.sum() > 40 and Lo.sum() > 40:
        inter = (U & Lo).sum() / max(min(U.sum(), Lo.sum()), 1)
        cu = np.nonzero(U)[0].mean()
        cl = np.nonzero(Lo)[0].mean()
        if inter < 0.35 and cl > cu:
            up = U & ~Lo
            lo = Lo.copy()
            return _clean_part(up, k), _clean_part(lo, k)
    union = U | Lo | Li
    if Mo.any() and Mo.sum() < 3 * max(union.sum(), 1):
        union |= Mo
    if union.sum() < 60 * k * k:
        return None, None
    return _split_mouth(union, lab0[..., 0], k)


def _clean_part(m: np.ndarray, k: float):
    m = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 1.0 * k) > 0.5
    n, lab, st, _c = cv2.connectedComponentsWithStats(m.astype(np.uint8), connectivity=8)
    if n <= 1:
        return None
    i = 1 + int(np.argmax(st[1:, cv2.CC_STAT_AREA]))
    return lab == i


def _split_mouth(M: np.ndarray, L: np.ndarray, k: float):
    """One lips mask -> upper / lower along the mouth line (the darkest row
    of each column inside the lips, smoothed along x)."""
    M = _clean_part(M, k)
    if M is None:
        return None, None
    ys, xs = np.nonzero(M)
    x0, x1 = xs.min(), xs.max()
    Ls = cv2.GaussianBlur(L, (0, 0), 1.5 * k)
    cx, cy = [], []
    for x in range(x0, x1 + 1):
        col = np.nonzero(M[:, x])[0]
        if len(col) < 4:
            continue
        a, b = col.min(), col.max()
        lo, hi = a + int(0.2 * (b - a)), b - int(0.2 * (b - a))
        if hi <= lo:
            continue
        cx.append(x)
        cy.append(lo + int(np.argmin(Ls[lo:hi + 1, x])))
    if len(cx) < 6:
        return M, None
    cy = np.array(cy, np.float32)
    if len(cy) > 9:
        cy = cv2.medianBlur(cy.reshape(-1, 1), 5).ravel()
        sg = 3.0 * k
        r = int(3 * sg) + 1
        g = np.exp(-0.5 * (np.arange(-r, r + 1) / sg) ** 2)
        g /= g.sum()
        cy = np.convolve(np.pad(cy, r, mode="edge"), g, mode="valid")
    line = np.interp(np.arange(M.shape[1]), np.array(cx), cy)
    yy = np.arange(M.shape[0])[:, None]
    up = M & (yy < line[None, :])
    lo = M & (yy >= line[None, :])
    if up.sum() < 0.18 * M.sum() or lo.sum() < 0.18 * M.sum():
        return M, None
    return _clean_part(up, k), _clean_part(lo, k)


def _brow_fallback(eyes, brows, lab0, face, k):
    """No SAM brow over an eye: the dark arc above it (darker than the face
    skin), elongated, inside the face."""
    H, W = face.shape
    L = lab0[..., 0]
    skin_L = float(np.median(L[face])) if face.any() else float(np.median(L))
    have = [np.nonzero(b) for b in brows]
    out = list(brows)
    for e in eyes:
        ys, xs = np.nonzero(e)
        ey0, ey1, ex0, ex1 = ys.min(), ys.max(), xs.min(), xs.max()
        eh, ew = max(ey1 - ey0, 4), max(ex1 - ex0, 8)
        cx = (ex0 + ex1) / 2.0
        if any(abs(b[1].mean() - cx) < ew * 0.8 and b[0].mean() < ey0 for b in have):
            continue
        wy0, wy1 = max(int(ey0 - 2.6 * eh), 0), max(int(ey0 - 0.25 * eh), 1)
        wx0, wx1 = max(int(ex0 - 0.3 * ew), 0), min(int(ex1 + 0.3 * ew), W)
        if wy1 <= wy0 + 2:
            continue
        win = L[wy0:wy1, wx0:wx1]
        dark = (win < skin_L - 14) & cv2.dilate(face.astype(np.uint8), np.ones((9, 9), np.uint8))[wy0:wy1, wx0:wx1].astype(bool)
        dark = cv2.morphologyEx(dark.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
        dark = cv2.morphologyEx(dark, cv2.MORPH_CLOSE, np.ones((5, 5), np.uint8))
        n, lab, st, _c = cv2.connectedComponentsWithStats(dark, connectivity=8)
        best, bscore = None, 0
        for i in range(1, n):
            w, h, a = st[i, cv2.CC_STAT_WIDTH], st[i, cv2.CC_STAT_HEIGHT], st[i, cv2.CC_STAT_AREA]
            if w < 0.45 * ew or a < 40 * k * k or h > 1.4 * eh + 6:
                continue
            score = a * min(w / max(h, 1), 6)
            if score > bscore:
                best, bscore = i, score
        if best is not None:
            m = np.zeros((H, W), bool)
            m[wy0:wy1, wx0:wx1] = lab == best
            out.append(m)
    return out


# ------------------------------------------------------------------- hair
def flow_field(L: np.ndarray, k: float):
    """Hair direction from the structure tensor: strands run across the
    dominant gradient. Returns unit (fx, fy) and coherence 0..1."""
    g = cv2.GaussianBlur(L, (0, 0), 1.5 * k)
    gx = cv2.Sobel(g, cv2.CV_32F, 1, 0, ksize=3)
    gy = cv2.Sobel(g, cv2.CV_32F, 0, 1, ksize=3)
    s = 9.0 * k
    jxx = cv2.GaussianBlur(gx * gx, (0, 0), s)
    jyy = cv2.GaussianBlur(gy * gy, (0, 0), s)
    jxy = cv2.GaussianBlur(gx * gy, (0, 0), s)
    theta = 0.5 * np.arctan2(2 * jxy, jxx - jyy)
    coh = np.sqrt((jxx - jyy) ** 2 + 4 * jxy ** 2) / (jxx + jyy + 1e-6)
    return (-np.sin(theta)).astype(np.float32), np.cos(theta).astype(np.float32), coh.astype(np.float32)


def streak(L: np.ndarray, m: np.ndarray, fx: np.ndarray, fy: np.ndarray, length: float, step: float) -> np.ndarray:
    """Line integral convolution: lightness averaged along the flow (both
    ways) while the walk stays inside the mask."""
    H, W = L.shape
    yy, xx = np.indices((H, W), dtype=np.float32)
    mf = m.astype(np.float32)
    Lm = L * mf
    acc = Lm.copy()
    wsum = mf.copy()
    n = max(2, int(length / step))
    for sgn in (1.0, -1.0):
        px, py = xx.copy(), yy.copy()
        dx, dy = fx * sgn, fy * sgn
        alive = np.ones((H, W), np.float32)
        for _ in range(n):
            px += step * dx
            py += step * dy
            mm = cv2.remap(mf, px, py, cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT, borderValue=0)
            alive *= (mm > 0.5)
            acc += cv2.remap(Lm, px, py, cv2.INTER_LINEAR, borderMode=cv2.BORDER_CONSTANT, borderValue=0) * alive
            wsum += mm * alive
            ndx = cv2.remap(fx, px, py, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
            ndy = cv2.remap(fy, px, py, cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)
            flip = (ndx * dx + ndy * dy) < 0
            dx = np.where(flip, -ndx, ndx)
            dy = np.where(flip, -ndy, ndy)
    return acc / np.maximum(wsum, 1e-3)


def hair_locks(m: np.ndarray, L: np.ndarray, k: float, dens: float, unit: float = 4200.0, tmin: int = 3,
               tmax: int = 8, min_base: float = 4200.0, min_area: float = 9000.0, smooth: float = 5.0):
    """Hair mask -> lock labels (0..n-1, -1 outside) + the flow field.
    Lightness smeared along the strands, then 3-4 tone classes become long
    bands; small bands join the neighbour of nearest tone until 3-9 locks
    (more for big hair) are left - split on the dark partings."""
    H, W = m.shape
    pad = int(50 * k)
    bb = _bbox(m, pad, H, W)
    lab = np.full((H, W), -1, np.int32)
    if bb is None:
        return lab, None
    y0, y1, x0, x1 = bb
    mm = m[y0:y1, x0:x1]
    Ls = L[y0:y1, x0:x1]
    fx, fy, coh = flow_field(Ls, k)
    S = streak(Ls, mm, fx, fy, 42 * k, 2.0 * k)
    S = _masked_blur(S, mm, 1.5 * k)
    loc = _masked_blur(S, mm, 30 * k)
    D = S - loc
    area = int(mm.sum())
    target = int(np.clip(round(np.sqrt(area / (unit * k * k)) * dens), tmin, tmax))
    if area < min_area * k * k:
        target = 1
    feat = np.stack([S[mm], 1.6 * D[mm]], 1).astype(np.float32)
    K = 4 if area > 60000 * k * k else 3
    lbl, cen = _kmeans_px(feat, K if target > 1 else 1)
    cl = np.full(mm.shape, -1, np.int32)
    cl[mm] = lbl
    # class map vote-smoothed inside the hair
    cl_s = cl.copy()
    cl_s[~mm] = K
    cl_s = _vote_smooth(cl_s, np.full(K + 1, smooth * k, np.float32), valid=mm)
    cl_s[~mm] = -1
    # connected bands
    tmp = np.where(mm, cl_s, K).astype(np.int32)
    pieces, parent = _components(tmp)
    pieces = np.where(mm, pieces, -1)
    # merge: small first, into the neighbour of the closest mean streak tone
    keep_ids = np.unique(pieces[pieces >= 0])
    n = int(pieces.max()) + 1
    flatp = pieces[mm]
    cnt = np.bincount(flatp, minlength=n).astype(np.float64)
    tone = np.bincount(flatp, weights=S[mm].astype(np.float64), minlength=n) / np.maximum(cnt, 1)
    root = np.arange(n)

    def find(a):
        while root[a] != a:
            root[a] = root[root[a]]
            a = root[a]
        return a

    pa, pb, pc = _adjacency(np.where(mm, pieces, n).astype(np.int64), n + 1)
    adj: dict = {}
    for a, b, c in zip(pa.tolist(), pb.tolist(), pc.tolist()):
        if a >= n or b >= n:
            continue
        adj.setdefault(a, {})[b] = c
        adj.setdefault(b, {})[a] = c
    alive = set(int(i) for i in keep_ids)
    lock_min = max(min_base * k * k, area / (target * 4.0))
    while True:
        live = sorted(alive, key=lambda i: cnt[i])
        if not live:
            break
        small = live[0]
        if cnt[small] >= lock_min and len(live) <= target:
            break
        nb = adj.get(small, {})
        if not nb:
            alive.discard(small)            # an island with no hair neighbour: left to the global merge
            continue
        best = min(nb, key=lambda q: abs(tone[q] - tone[small]) - 0.02 * nb[q])
        # merge small -> best
        root[small] = best
        tot = cnt[small] + cnt[best]
        tone[best] = (tone[best] * cnt[best] + tone[small] * cnt[small]) / tot
        cnt[best] = tot
        for q, c in nb.items():
            if q == best:
                continue
            adj.setdefault(best, {})[q] = adj.get(best, {}).get(q, 0) + c
            adj.setdefault(q, {})[best] = adj.get(q, {}).get(best, 0) + c
            adj[q].pop(small, None)
        adj.get(best, {}).pop(small, None)
        adj.pop(small, None)
        alive.discard(small)
    for i in range(n):
        root[i] = find(i)
    sub = np.where(mm, root[np.maximum(pieces, 0)], -1)
    _u, inv = np.unique(sub[mm], return_inverse=True)
    out_sub = np.full(mm.shape, -1, np.int32)
    out_sub[mm] = inv
    lab[y0:y1, x0:x1] = out_sub
    flow = {"box": (y0, y1, x0, x1), "fx": fx, "fy": fy, "coh": coh}
    return lab, flow


def fold_bands(m: np.ndarray, L: np.ndarray, k: float, dens: float) -> np.ndarray:
    """Fabric zone -> smooth fold panels: lightness streaked far along the
    fabric flow, blurred, then cut on 1-D tone levels (level sets of a smooth
    field give calm, drawn-looking borders - no drips). Flat fabric keeps
    one panel. Returns local labels (-1 outside)."""
    H, W = m.shape
    out = np.full((H, W), -1, np.int32)
    bb = _bbox(m, int(40 * k), H, W)
    if bb is None:
        return out
    y0, y1, x0, x1 = bb
    mm = m[y0:y1, x0:x1]
    Ls = L[y0:y1, x0:x1]
    fx, fy, _coh = flow_field(Ls, k)
    S = streak(Ls, mm, fx, fy, 70 * k, 2.5 * k)
    S = _masked_blur(S, mm, 12 * k)
    area = int(mm.sum())
    n = int(np.clip(round(np.sqrt(area / (FOLD_UNIT * k * k)) * dens), 2, 8))
    v = S[mm].reshape(-1, 1).astype(np.float32)
    lbl, cen = _kmeans_px(v, n)
    if len(cen) > 1:
        lbl = _merge_close_centres(lbl, cen, 3.5)
    K2 = int(lbl.max()) + 1
    if K2 < 2:
        out[y0:y1, x0:x1][mm] = 0
        return out
    cl = np.full(mm.shape, K2, np.int32)
    cl[mm] = lbl
    cl = _vote_smooth(cl, np.r_[np.full(K2, 9.0 * k), [0.5]].astype(np.float32), valid=mm)
    cl[~mm] = -1
    o = out[y0:y1, x0:x1]
    o[mm] = np.clip(cl[mm], 0, K2 - 1)
    return out


def garment_folds(loc: np.ndarray, m: np.ndarray, Llift: np.ndarray, k: float, dens: float) -> np.ndarray:
    """A big plain fabric zone (a black dress, a skirt) -> long panels
    along its folds: the hair-lock banding (lightness streaked along the
    fabric flow, cut on the dark creases) with fabric-sized panels."""
    out = np.full(loc.shape, -1, np.int32)
    nxt = 0
    for z in range(int(loc[m].max()) + 1 if (loc[m] >= 0).any() else 0):
        zm = m & (loc == z)
        a = int(zm.sum())
        if not a:
            continue
        sub = None
        if a >= FOLD_MIN * k * k:
            dt = cv2.distanceTransform(zm.astype(np.uint8), cv2.DIST_L2, 5)
            if 2.0 * float(dt.max()) >= 1.6 * NARROW_W * k:
                sub = fold_bands(zm, Llift, k, dens)
        if sub is None or sub[zm].max() < 1:
            out[zm] = nxt
            nxt += 1
            continue
        out[zm] = sub[zm] + nxt
        nxt += int(sub[zm].max()) + 1
    return out


# -------------------------------------------------------- colour splits
def _lift(px: np.ndarray) -> np.ndarray:
    """Lab rows with L lifted (10*sqrt L): a black dress or a dark wall
    shows its folds / light falloff as a tone difference like a mid-tone
    garment does."""
    out = px.astype(np.float32).copy()
    out[:, 0] = 10.0 * np.sqrt(np.maximum(out[:, 0], 0.0))
    return out


def colour_split(m: np.ndarray, lab_img: np.ndarray, cls: int, k: float, dens: float, kmax_extra: int = 0,
                 soft: bool = False, texture: bool = False, area_img: int = 0):
    """A thing (garment, object, backdrop) -> tone/colour zones: mask-aware
    heavy blur (texture, lace, bokeh gone) -> k-means in Lab -> classes
    vote-smoothed -> connected pieces. A texture zone (lace, sequins, print)
    becomes at most TEX_KMAX large panels; a narrow part (stocking leg,
    strap, sleeve) keeps one tone; a huge flat backdrop is still cut into
    panels so no region passes ~16% of the page. Returns local labels."""
    H, W = m.shape
    sg = (BLUR_SOFT_BG if soft else (BLUR_TEX if texture else BLUR[cls])) * k
    bb = _bbox(m, int(3 * sg), H, W)
    out = np.full((H, W), -1, np.int32)
    if bb is None:
        return out
    y0, y1, x0, x1 = bb
    mm = m[y0:y1, x0:x1]
    f = _masked_blur(lab_img[y0:y1, x0:x1], mm, sg)
    px = _lift(f[mm])
    area = len(px)
    spread = float(np.sqrt(((px - px.mean(0)) ** 2).sum(1).mean())) if area else 0.0
    unit = A_UNIT[cls] * (3.0 if soft else 1.0) * (2.0 if texture else 1.0)
    kmax = TEX_KMAX if texture else (min(5, 2 + int(round(dens))) if soft else KMAX[cls] + kmax_extra)
    K = int(np.clip(round(np.sqrt(area / (unit * k * k)) * np.clip(spread / 9.0, 0.4, 1.6) * dens), 1, kmax))
    if spread < 4.0:
        K = 1
    k_floor = int(np.ceil(area / (ZONE_MAX * area_img))) if area_img else 1
    forced = K < k_floor
    if forced:                                           # one flat wall would swallow the page
        K = min(k_floor + 1, 6)
    lbl, cen = _kmeans_px(px, K)
    if K > 1 and not forced:
        lbl = _merge_close_centres(lbl, cen, 5.0 if cls != C_BG else 8.0)
    K2 = int(lbl.max()) + 1
    TRACE.append(("split", cls, area, round(spread, 1), K, K2, texture, soft))
    cl = np.full(mm.shape, K2, np.int32)
    cl[mm] = lbl
    if K2 > 1:
        vs = SIGMA[cls] * (5.0 if soft else 1.6) * (1.6 if texture else 1.0) * k
        cl = _vote_smooth(cl, np.r_[np.full(K2, vs), [0.5]].astype(np.float32), valid=mm)
        if cls != C_BG:                                  # narrow parts: one tone, no stripes
            n_, cc_, st_, _c = cv2.connectedComponentsWithStats(mm.astype(np.uint8), connectivity=4)
            dt = cv2.distanceTransform(mm.astype(np.uint8), cv2.DIST_L2, 5)
            for i in range(1, n_):
                part = cc_ == i
                if 2.0 * float(dt[part].max()) < NARROW_W * k:
                    v = cl[part]
                    v = v[(v >= 0) & (v < K2)]
                    if len(v):
                        cl[part] = int(np.bincount(v).argmax())
    cl[~mm] = -1
    out[y0:y1, x0:x1] = cl
    return out


def skin_split(m: np.ndarray, lab_img: np.ndarray, k: float, area_img: int, dens: float = 1.0):
    """Bare skin: one region per connected part; a part with a clear lit /
    shaded divide is cut along smooth tone borders (2 tones, 3 on a big
    part)."""
    H, W = m.shape
    out = np.full((H, W), -1, np.int32)
    n, cc, st, _c = cv2.connectedComponentsWithStats(m.astype(np.uint8), connectivity=4)
    nxt = 0
    for i in range(1, n):
        part = cc == i
        a = st[i, cv2.CC_STAT_AREA]
        x_, y_, w_, h_ = st[i, :4]
        dt = cv2.distanceTransform(part[y_:y_ + h_, x_:x_ + w_].astype(np.uint8), cv2.DIST_L2, 5)
        wide = 2.0 * float(dt.max()) >= NARROW_W * k
        if a >= 0.008 * area_img / dens and wide:
            sg = BLUR[C_SKIN] * k
            bb = _bbox(part, int(3 * sg), H, W)
            y0, y1, x0, x1 = bb
            pm = part[y0:y1, x0:x1]
            f = _masked_blur(lab_img[y0:y1, x0:x1, 0], pm, sg)
            v = (10.0 * np.sqrt(np.maximum(f[pm], 0.0))).reshape(-1, 1)
            K = 3 if a >= 0.03 * area_img / dens else 2
            lbl, cen = _kmeans_px(v, K)
            if len(cen) == K:
                lbl = _merge_close_centres(lbl, cen, 9.0)
            K2 = int(lbl.max()) + 1
            share = np.bincount(lbl, minlength=K2) / len(lbl)
            if K2 >= 2 and share.min() >= 0.15:
                cl = np.full(pm.shape, K2, np.int32)
                cl[pm] = lbl
                cl = _vote_smooth(cl, np.r_[np.full(K2, 14 * k), [0.5]].astype(np.float32), valid=pm)
                o = out[y0:y1, x0:x1]
                for t in range(K2):
                    o[pm & (cl == t)] = nxt + t
                nxt += K2
                continue
        out[part] = nxt
        nxt += 1
    return out


# ------------------------------------------------------------ merging
class Regions:
    """Union-find over region pieces with adjacency counts and Lab sums."""

    def __init__(self, lab: np.ndarray, cls: np.ndarray, seg: np.ndarray, lab_img: np.ndarray, k: float,
                 prob: np.ndarray | None = None):
        self.H, self.W = lab.shape
        self.k = k
        n = int(lab.max()) + 1
        self.n = n
        flat = lab.ravel()
        self.area = np.bincount(flat, minlength=n).astype(np.float64)
        self.sums = np.stack([np.bincount(flat, weights=lab_img[..., c].ravel(), minlength=n) for c in range(3)], 1)
        self.cls = cls.astype(np.int64).copy()
        self.seg = seg.astype(np.int64).copy()
        self.width = _widths(lab, n)
        if prob is None:
            prob = np.full(lab.shape, 0.5, np.float32)
        a, b, c, ps = _adjacency(lab, n, prob)
        self.adj = [dict() for _ in range(n)]
        self.edge = [dict() for _ in range(n)]
        for x, y, z, e in zip(a.tolist(), b.tolist(), c.tolist(), ps.tolist()):
            self.adj[x][y] = z
            self.adj[y][x] = z
            self.edge[x][y] = e
            self.edge[y][x] = e
        self.perim = np.zeros(n)
        for x in range(n):
            self.perim[x] = sum(self.adj[x].values())
        edge = np.concatenate([lab[0, :], lab[-1, :], lab[:, 0], lab[:, -1]])
        self.perim += np.bincount(edge, minlength=n)
        self.root = np.arange(n)
        self.soft: set = set()
        self.alive = np.ones(n, bool)
        self.alive[self.area == 0] = False
        self.lab = lab
        self.seg_n = np.bincount(self.seg[self.alive], minlength=int(self.seg.max()) + 1 if n else 1)
        # face and face parts: one piece each - the biggest piece of the thing
        # (a face cut by a lock may keep a second piece if it is big)
        self.main = np.ones(n, bool)
        for sg in np.unique(self.seg[self.alive]):
            ids = np.flatnonzero(self.alive & (self.seg == sg))
            if len(ids) < 2 or self.cls[ids[0]] not in (C_FP, C_FACE):
                continue
            big = ids[np.argmax(self.area[ids])]
            for i in ids:
                if i == big:
                    continue
                keep = self.cls[i] == C_FACE and self.area[i] >= 0.25 * self.area[big]
                self.main[i] = keep

    def mean(self, i):
        return self.sums[i] / max(self.area[i], 1.0)

    def merge(self, a: int, b: int) -> None:
        """b joins a."""
        self.root[b] = a
        self.alive[b] = False
        self.seg_n[self.seg[b]] -= 1
        self.area[a] += self.area[b]
        self.sums[a] += self.sums[b]
        self.width[a] = max(self.width[a], self.width[b])
        shared = self.adj[a].get(b, 0)
        for q, c in self.adj[b].items():
            if q == a:
                continue
            e = self.edge[b].get(q, 0.0)
            self.adj[a][q] = self.adj[a].get(q, 0) + c
            self.adj[q][a] = self.adj[q].get(a, 0) + c
            self.edge[a][q] = self.edge[a].get(q, 0.0) + e
            self.edge[q][a] = self.edge[q].get(a, 0.0) + e
            self.adj[q].pop(b, None)
            self.edge[q].pop(b, None)
        self.adj[a].pop(b, None)
        self.edge[a].pop(b, None)
        self.adj[b] = {}
        self.edge[b] = {}
        self.perim[a] = self.perim[a] + self.perim[b] - 2 * shared

    def labels(self) -> np.ndarray:
        r = self.root.copy()
        for i in range(self.n):
            j = i
            while r[j] != j:
                j = r[j]
            r[i] = j
        _u, dense = np.unique(r, return_inverse=True)
        return dense[self.lab].astype(np.int32), _u

    def score(self, i: int, q: int) -> float:
        nb = self.adj[i][q]
        de = _delta_e(self.mean(i), self.mean(q))

        same_seg = self.seg[i] == self.seg[q]
        fig_i, fig_q = self.cls[i] in FIGURE, self.cls[q] in FIGURE
        s = nb / max(self.perim[i], 1.0) - de / 45.0 + 0.7 * same_seg + 0.35 * (fig_i == fig_q)
        if self.cls[q] == C_FP and self.cls[i] != C_FP:
            s -= 3.0                                           # never grow a face part
        if self.cls[q] == C_FACE and self.cls[i] not in (C_FACE, C_SKIN, C_HAIR):
            s -= 1.0
        return s

    def best_neighbour(self, i: int):
        nb = [q for q in self.adj[i] if self.alive[q]]
        if not nb:
            return None
        return max(nb, key=lambda q: self.score(i, q))

    def violates(self, i: int) -> bool:
        c = int(self.cls[i])
        k2 = self.k * self.k
        if not self.main[i]:
            return True
        if c == C_FP:
            return self.area[i] < AMIN[C_FP] * k2
        if self.area[i] < AMIN[c] * k2 or self.width[i] < WMIN[c] * self.k:
            return True
        if int(self.seg[i]) in self.soft and (self.area[i] < 4 * AMIN[c] * k2 or self.width[i] < 2.5 * WMIN[c] * self.k):
            return True                                        # bokeh / blur: big calm zones only
        if c in (C_HAIR, C_OBJ, C_FACE) or self.seg_n[self.seg[i]] <= 1:
            return False                                       # a whole thing (strap, belt) stays
        # thin, long strip: a doubled contour / glow band
        w = self.width[i]
        return w < BAND_W * self.k and self.area[i] / max(w * w, 1.0) > BAND_ELONG

    def merge_violators(self, rounds: int = 8) -> int:
        merged = 0
        for _ in range(rounds):
            bad = [i for i in np.flatnonzero(self.alive) if self.violates(int(i))]
            if not bad:
                break
            for i in sorted(bad, key=lambda j: self.area[j]):
                if not self.alive[i] or not self.violates(int(i)):
                    continue
                q = self.best_neighbour(int(i))
                if q is None:
                    continue
                # the bigger, valid one survives (keeps its class)
                self.merge(int(q), int(i))
                merged += 1
        return merged

    def merge_seams(self, classes=(C_SKIN, C_GARM, C_BG), soft_bg: bool = False) -> int:
        """Two things of one class (neck | chest, wall | background) meeting
        along a border the picture does not draw (weak MTEED edge) and of
        similar colour are one surface: SAM's cut there is arbitrary."""
        merged = 0
        changed = True
        while changed:
            changed = False
            for i in np.flatnonzero(self.alive):
                if not self.alive[i] or self.cls[i] not in classes:
                    continue
                for q in list(self.adj[i]):
                    if not self.alive[q] or self.cls[q] != self.cls[i] or self.seg[q] == self.seg[i]:
                        continue
                    sh = self.adj[i][q]
                    if sh < 20 * self.k:
                        continue
                    pm = self.edge[i].get(q, 0.0) / sh
                    c = int(self.cls[i])
                    if c == C_BG and soft_bg:
                        continue                               # a blurred backdrop: SAM cuts are the only structure
                    if pm < SEAM_PROB and _delta_e(self.mean(i), self.mean(q)) < SEAM_DE[c]:
                        a, b = (i, q) if self.area[i] >= self.area[q] else (q, i)
                        self.merge(int(a), int(b))
                        merged += 1
                        changed = True
                        break
        return merged

    def merge_cheapest(self, count_max: int, only_cls=None, only_seg: int | None = None) -> int:
        """Greedy (heap, lazy): merge the most similar same-class neighbours,
        same thing first, small pairs cheaper, until at most count_max
        regions (of only_cls, when given) are left. Face / face parts never."""
        import heapq
        allowed = set(only_cls) if only_cls is not None else set(range(7))
        allowed -= {C_FP, C_FACE}
        ver = np.zeros(self.n, np.int64)

        def cost(i, q):
            de = _delta_e(self.mean(i), self.mean(q))
            small = min(self.area[i], self.area[q]) / (40000.0 * self.k ** 2)
            return de * (0.6 + 0.4 * min(small, 3.0)) + (0.0 if self.seg[i] == self.seg[q] else 12.0)

        def ok(i, q):
            if only_seg is None:
                return True
            return self.seg[i] == only_seg and self.seg[q] == only_seg

        heap = []
        for i in np.flatnonzero(self.alive):
            if self.cls[i] not in allowed:
                continue
            for q in self.adj[i]:
                if q > i and self.alive[q] and self.cls[q] == self.cls[i] and ok(i, q):
                    heapq.heappush(heap, (cost(i, q), int(i), int(q), 0, 0))
        live = int(sum(1 for i in np.flatnonzero(self.alive) if self.cls[i] in allowed
                       and (only_seg is None or self.seg[i] == only_seg)))
        merged = 0
        while live > count_max and heap:
            c, i, q, vi, vq = heapq.heappop(heap)
            if not (self.alive[i] and self.alive[q]) or ver[i] != vi or ver[q] != vq:
                continue
            a, b = (i, q) if self.area[i] >= self.area[q] else (q, i)
            self.merge(a, b)
            ver[a] += 1
            merged += 1
            live -= 1
            for r in self.adj[a]:
                if self.alive[r] and self.cls[r] == self.cls[a] and ok(a, r):
                    x, y = (a, r) if a < r else (r, a)
                    heapq.heappush(heap, (cost(x, y), x, y, int(ver[x]), int(ver[y])))
        return merged


# ---------------------------------------------------------------- build
def build(img_bgr: np.ndarray, masks, parts, skel: np.ndarray | None = None, prob: np.ndarray | None = None,
          dens: float = 1.0, aim: tuple[int, int] = REGIONS_AIM) -> dict:
    """Picture + SAM masks (+ face-crop parts, + MTEED skeleton for detail
    strokes) -> regions, lines, palette, label points, metrics."""
    t0 = time.time()
    H, W = img_bgr.shape[:2]
    k = _k(H, W)
    area = H * W
    bil = cv2.bilateralFilter(img_bgr, 7, 28, 7)
    lab0 = cv2.cvtColor(bil, cv2.COLOR_BGR2LAB).astype(np.float32)
    lab0[..., 0] *= 100.0 / 255.0                       # L in 0..100 like a, b offsets
    lab0[..., 1] -= 128.0
    lab0[..., 2] -= 128.0
    guide = cv2.cvtColor(img_bgr, cv2.COLOR_BGR2GRAY).astype(np.float32) / 255.0
    Llift = 10.0 * np.sqrt(np.maximum(lab0[..., 0], 0.0))
    sharp = cv2.GaussianBlur(np.abs(cv2.Laplacian(cv2.GaussianBlur(guide, (0, 0), 1.0 * k), cv2.CV_32F)),
                             (0, 0), 4 * k)
    if prob is not None:
        if prob.shape != (H, W):
            prob = cv2.resize(prob, (W, H), interpolation=cv2.INTER_LINEAR)
        if prob.dtype == np.uint8:
            prob = prob.astype(np.float32) / 255.0
    timing = {}

    # 1) things ----------------------------------------------------------
    raw = [(n, m, s) for n, m, s in masks]
    person_raw = np.zeros((H, W), bool)
    for n, m, s in raw:
        if _word(n) in PERSON_MASK_WORDS:
            person_raw |= _refine(m, guide, k)
    if person_raw.mean() < 0.01:
        for n, m, s in raw:
            if _word(n) in hc.PERSON_WORDS:
                person_raw |= _refine(m, guide, k)
    things = []
    for n, m, s in raw:
        w = _word(n)
        if w in FACEPART_WORDS or w == "nose":
            continue
        rm = _refine(m, guide, k)
        if rm.sum() < 300 * k * k:
            continue
        if w in HAIR_WORDS:                            # wisps off, gaps between strands closed
            r = int(6 * k) | 1
            ker = cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1, 2 * r + 1))
            rm = cv2.morphologyEx(cv2.morphologyEx(rm.astype(np.uint8), cv2.MORPH_OPEN, ker),
                                  cv2.MORPH_CLOSE, ker).astype(bool)
        c = _thing_class(w, rm, person_raw, float(rm.mean()))
        if c is None:
            continue
        if c != C_BG and float(rm.mean()) > 0.5:
            continue                                   # SAM hallucination
        things.append((w, rm, c))
    face_m = np.zeros((H, W), bool)
    for w, rm, c in things:
        if c == C_FACE:
            face_m |= rm
    ext = _face_fill(face_m, lab0, k)
    if ext is not None:
        things.append(("face", ext, C_FACE))            # shaded cheek / jaw SAM left out: still face skin
        face_m |= ext
    fparts, nose = face_parts(parts or [], lab0, face_m, k)
    order = sorted(things, key=lambda t: (_tier(t[0], t[2]), float(t[1].sum())))
    seg = np.full((H, W), -1, np.int32)
    seg_names, seg_cls = [], []
    for name, m in fparts:                              # face parts first, each its own thing
        mm = m & (seg < 0)
        if mm.sum() < 40 * k * k:
            continue
        seg[mm] = len(seg_names)
        seg_names.append(name)
        seg_cls.append(C_FP)
    for w, rm, c in order:
        mm = rm & (seg < 0)
        if mm.sum() < 300 * k * k:
            continue
        if c == C_OBJ:                                  # every object instance is its own thing
            seg[mm] = len(seg_names)
            seg_names.append(w)
            seg_cls.append(c)
            continue
        same = [i for i, (nm, cc) in enumerate(zip(seg_names, seg_cls)) if nm == w and cc == c]
        if same:
            seg[mm] = same[0]
            continue
        seg[mm] = len(seg_names)
        seg_names.append(w)
        seg_cls.append(c)
    rest = seg < 0
    if rest.any():
        in_p = rest & person_raw
        if in_p.sum() > 300 * k * k:
            seg[in_p] = len(seg_names)
            seg_names.append("figure")
            seg_cls.append(C_GARM)
        rest = seg < 0
        if rest.any():
            seg[rest] = len(seg_names)
            seg_names.append("background")
            seg_cls.append(C_BG)
    seg_cls = np.array(seg_cls, np.int64)
    # reorder things for numbering: face parts, face, hair, skin, garments, objects, backdrops
    rank = np.argsort([int(c) * 1000 + i for i, c in enumerate(seg_cls)], kind="stable")
    remap = np.empty(len(rank), np.int64)
    remap[rank] = np.arange(len(rank))
    seg = remap[seg].astype(np.int32)
    seg_names = [seg_names[i] for i in rank]
    seg_cls = seg_cls[rank]
    figure = np.isin(seg_cls, FIGURE)[seg]
    timing["things"] = round(time.time() - t0, 1)

    # 2) regions per thing (retried denser when the page is short) --------
    flows = []
    tries = []
    bg_sharp: dict = {}
    tex_prob: dict = {}
    soft_ids: set = set()
    for attempt in range(5):
        t1 = time.time()
        lab = np.full((H, W), -1, np.int32)
        reg_cls, reg_seg = [], []
        nxt = 0
        flows = []
        for s_id, (nm, c) in enumerate(zip(seg_names, seg_cls)):
            m = seg == s_id
            if not m.any():
                continue
            if c in (C_FP, C_FACE):
                if c == C_FACE:
                    n_, cc_ = cv2.connectedComponents(m.astype(np.uint8), connectivity=4)
                    loc = cc_.astype(np.int32) - 1
                else:
                    loc = np.where(m, 0, -1).astype(np.int32)
            elif c == C_HAIR:
                loc, flow = hair_locks(m, lab0[..., 0], k, dens)
                if flow is not None:
                    flows.append(flow)
            elif c == C_SKIN:
                loc = skin_split(m, lab0, k, area, dens)
            elif c == C_BG:
                shv = float(sharp[m].mean())
                soft = shv < SOFT_SHARP
                bg_sharp[nm] = round(shv, 4)
                loc = colour_split(m, lab0, int(c), k, dens, soft=soft, area_img=area)
                if soft:
                    soft_ids.add(s_id)
            else:
                tp = float(prob[m].mean()) if prob is not None else 0.0
                tex = c == C_GARM and (tp > TEX_PROB or nm in SHEER_WORDS or nm.split()[-1] in SHEER_WORDS
                                       or nm.split()[0] in SHEER_WORDS)
                tex_prob[nm] = round(tp, 3)
                shv = float(sharp[m].mean())
                soft = c == C_OBJ and shv < SOFT_SHARP          # a prop in the bokeh is bokeh too
                loc = colour_split(m, lab0, int(c), k, dens if c != C_GARM else 1.0, texture=tex, area_img=area,
                                   soft=soft)           # fabric: colours fixed, only the folds get denser
                if soft:
                    soft_ids.add(s_id)
                if c == C_GARM and not tex:
                    if (loc[m] >= 0).any() and int(loc[m].max()) + 1 <= 2:
                        loc = np.where(m, 0, -1).astype(np.int32)   # one-colour fabric: folds over the whole piece
                    loc = garment_folds(loc, m, Llift, k, dens)
            sel = m & (loc >= 0)
            if not sel.any():
                continue
            nl = int(loc[sel].max()) + 1
            lab[sel] = loc[sel] + nxt
            reg_cls += [int(c)] * nl
            reg_seg += [s_id] * nl
            nxt += nl
        if (lab < 0).any():
            lab = hc._fill_lines(lab)
        # connected pieces
        pieces, parent = _components(lab)
        pcls = np.array(reg_cls, np.int64)[parent]
        pseg = np.array(reg_seg, np.int64)[parent]
        R = Regions(pieces, pcls, pseg, lab0, k, prob)
        R.soft = soft_ids
        n_pieces = int(R.alive.sum())
        R.merge_violators()
        n_seam = R.merge_seams(soft_bg=bool(bg_sharp) and min(bg_sharp.values()) < SOFT_SHARP)
        R.merge_violators()
        bg_n = int(sum(1 for i in np.flatnonzero(R.alive) if R.cls[i] == C_BG))
        if bg_n > BG_MAX:
            R.merge_cheapest(BG_MAX, only_cls=(C_BG,))
        per = np.bincount(R.seg[R.alive], minlength=len(seg_names))
        for sg in np.flatnonzero(per > THING_MAX):
            if seg_cls[sg] in (C_GARM, C_OBJ, C_SKIN, C_HAIR):
                R.merge_cheapest(THING_MAX, only_cls=(int(seg_cls[sg]),), only_seg=int(sg))
        n_now = int(R.alive.sum())
        if n_now > aim[1]:
            R.merge_cheapest(aim[1], only_cls=(C_GARM, C_OBJ, C_SKIN, C_BG, C_HAIR))
        lab2, roots = R.labels()
        rc = R.cls[roots]
        rs = R.seg[roots]
        tries.append({"dens": round(dens, 2), "pieces": n_pieces, "regions": int(len(roots)), "seams": n_seam,
                      "seconds": round(time.time() - t1, 1)})
        if len(roots) >= aim[0] or attempt == 4:
            break
        dens *= 1.35
    timing["regions"] = round(time.time() - t0 - timing["things"], 1)

    # 3) smoothing: per-class Gaussian vote, then pieces/tiny again -------
    t2 = time.time()
    sig = np.array([SIGMA[int(c)] * k for c in rc], np.float32)
    lab3 = _vote_smooth(lab2, sig)
    pieces, parent = _components(lab3)
    R = Regions(pieces, rc[parent], rs[parent], lab0, k, prob)
    R.soft = soft_ids
    R.merge_violators()
    full, roots = R.labels()
    reg_cls, reg_seg = R.cls[roots], R.seg[roots]
    n = int(full.max()) + 1
    counts = np.bincount(full.ravel(), minlength=n).astype(np.int64)
    timing["smooth"] = round(time.time() - t2, 1)

    # 4) lines -------------------------------------------------------------
    t3 = time.time()
    lines = line_layers(full, reg_cls, k)
    detail, dinfo = detail_strokes(skel, full, reg_cls, lines["border"], flows, fparts, nose, k)
    timing["lines"] = round(time.time() - t3, 1)

    # 5) palette + numbers -------------------------------------------------
    line_px = cv2.dilate(lines["border"].astype(np.uint8), np.ones((3, 3), np.uint8)).astype(bool)
    target = int(np.clip(round(n / 1.9), COLORS_OK[0] + 4, COLORS_OK[1] - 6))
    pal_lab, region_color, _info = hc.palette_per_object(full, n, lab_cv(lab0), line_px, reg_seg, seg_names,
                                                         counts, target=target)
    pal_bgr = cv2.cvtColor(np.clip(pal_lab, 0, 255).reshape(1, -1, 3).astype(np.uint8),
                           cv2.COLOR_LAB2BGR).reshape(-1, 3)
    palette = [f"#{b[2]:02x}{b[1]:02x}{b[0]:02x}" for b in pal_bgr]
    pts = hc._label_points(full, n)
    pad_px = np.array([(PEN["fine"] if c == C_FP else PEN["sil"]) / 2.0 * k + 1.5 * k for c in reg_cls])
    points = [(x, y, max(float(r) - float(p), 1.0)) for (x, y, r), p in zip(pts, pad_px)]
    widths = np.array([r * 2 for _x, _y, r in pts])

    metrics = measure(full, n, reg_cls, reg_seg, seg_names, seg_cls, counts, widths, palette, fparts, face_m,
                      figure, k, area, detail_info=dinfo, tries=tries)
    metrics["seconds"] = {**timing, "total": round(time.time() - t0, 1)}
    metrics["bg_sharpness"] = bg_sharp
    metrics["texture_prob"] = tex_prob
    metrics["soft_things"] = sorted(seg_names[i] for i in soft_ids)
    metrics.update(verdict(metrics))
    res = {"labels": full, "region_color": region_color, "palette": palette, "palette_lab": pal_lab,
           "points": points, "counts": counts, "seg": seg, "seg_names": seg_names, "region_seg": reg_seg,
           "region_cls": reg_cls, "line": line_px | (detail > 0.35), "metrics": metrics,
           "em_min": np.array([(NUM_EM["min_fp"] if c == C_FP else NUM_EM["min"]) * k for c in reg_cls]),
           "_lines": lines, "_detail": detail}
    res["render"] = lambda base, _r=res: render(_r, base)
    return res


def lab_cv(lab0: np.ndarray) -> np.ndarray:
    """Back to OpenCV's 8-bit Lab scale (what hot_cbn's palette expects)."""
    out = lab0.copy()
    out[..., 0] *= 255.0 / 100.0
    out[..., 1] += 128.0
    out[..., 2] += 128.0
    return out


# ---------------------------------------------------------------- lines
def line_layers(full: np.ndarray, reg_cls: np.ndarray, k: float) -> dict:
    """Region borders split by pen: silhouette (figure | rest), object
    outline, figure inner, backdrop, face part (fine)."""
    H, W = full.shape
    crack = np.zeros((H, W), bool)
    other = np.full((H, W), -1, np.int32)
    d = full[:, 1:] != full[:, :-1]
    crack[:, 1:] |= d
    other[:, 1:][d] = full[:, :-1][d]
    d2 = (full[1:, :] != full[:-1, :]) & ~crack[1:, :]
    crack[1:, :] |= d2
    other[1:, :][d2] = full[:-1, :][d2]
    frame = np.zeros((H, W), bool)
    frame[0, :] = frame[-1, :] = frame[:, 0] = frame[:, -1] = True
    crack &= ~frame
    sk = hc.unstair(crack)
    c1 = reg_cls[full]
    c2 = np.where(other >= 0, reg_cls[np.maximum(other, 0)], -1)
    fig1 = np.isin(c1, FIGURE)
    fig2 = np.isin(c2, FIGURE)
    fine = sk & ((c1 == C_FP) | (c2 == C_FP))
    sil = sk & ~fine & (fig1 != fig2)
    obj = sk & ~fine & ~sil & ((c1 == C_OBJ) | (c2 == C_OBJ))
    bg = sk & ~fine & ~sil & ~obj & (c1 == C_BG) & (c2 == C_BG)
    inner = sk & ~fine & ~sil & ~obj & ~bg
    return {"border": sk, "sil": sil, "obj": obj, "inner": inner, "bg": bg, "fine": fine}


def detail_strokes(skel, full, reg_cls, border, flows, fparts, nose, k):
    """Grey open strokes from the MTEED skeleton that are NOT region
    borders: hair strokes along the flow, folds, eyelids / nostrils near the
    face features. Short or off-flow strokes and strokes hugging a border
    (doubled contour) are dropped. Returns an alpha layer (0..1)."""
    H, W = full.shape
    info = {"chains_in": 0, "kept": 0, "px": 0}
    if skel is None or not np.any(skel):
        return np.zeros((H, W), np.float32), info
    sk = skel.astype(bool)
    if sk.shape != (H, W):
        sk = hc.thin(cv2.resize(sk.astype(np.uint8), (W, H), interpolation=cv2.INTER_NEAREST) > 0)
    dtb = cv2.distanceTransform((~border).astype(np.uint8), cv2.DIST_L2, 3)
    cls_near = reg_cls[full]
    clear = np.where(np.isin(cls_near, (C_FACE, C_FP)), (PEN["fine"] / 2.0 + 2.0) * k, (PEN["inner"] / 2.0 + 5.0) * k)
    sk &= dtb > clear
    sk[:2, :] = sk[-2:, :] = False
    sk[:, :2] = sk[:, -2:] = False
    cls_px = reg_cls[full]
    feat = np.zeros((H, W), bool)
    for name, m in fparts:
        feat |= m
    if nose is not None:
        feat |= nose
    feat_zone = cv2.dilate(feat.astype(np.uint8), np.ones((int(24 * k) | 1,) * 2, np.uint8)).astype(bool)
    fx = np.zeros((H, W), np.float32)
    fy = np.zeros((H, W), np.float32)
    for f in flows:
        y0, y1, x0, x1 = f["box"]
        fx[y0:y1, x0:x1] = f["fx"]
        fy[y0:y1, x0:x1] = f["fy"]
    chains = hc.trace_chains(sk)
    info["chains_in"] = len(chains)
    keep = []
    for pts, closed in chains:
        if len(pts) < 6:
            continue
        p = hc.smooth_chain(pts, closed, 2.0 * k)
        seglen = np.sqrt((np.diff(p, axis=0) ** 2).sum(1))
        length = float(seglen.sum())
        yi = np.clip(np.round(p[:, 0]).astype(int), 0, H - 1)
        xi = np.clip(np.round(p[:, 1]).astype(int), 0, W - 1)
        cl = np.bincount(cls_px[yi, xi], minlength=7)
        c = int(cl.argmax())
        if c in (C_FACE, C_FP):
            if feat_zone[yi, xi].mean() < 0.7:
                continue                                 # cheek / forehead / jaw shading: no line
            need = DETAIL_MIN[C_FACE]
        else:
            need = DETAIL_MIN[c]
        if length < need * k:
            continue
        if np.median(dtb[yi, xi]) < 13 * k and c not in (C_FACE, C_FP):
            continue                                     # runs along a border: a doubled contour
        if c == C_HAIR:
            t = np.diff(p, axis=0)
            t /= np.maximum(np.linalg.norm(t, axis=1, keepdims=True), 1e-6)
            a = np.abs(t[:, 1] * fx[yi[:-1], xi[:-1]] + t[:, 0] * fy[yi[:-1], xi[:-1]])
            if a.mean() < 0.8:
                continue                                 # across the strands: a crack, not a strand
        keep.append((hc.smooth_chain(pts, closed, 3.0 * k), closed))
    info["kept"] = len(keep)
    alpha = _draw_chains(keep, H, W, PEN["detail"] * k)
    info["px"] = int((alpha > 0.35).sum())
    return alpha, info


def _draw_chains(chains, H: int, W: int, width: float, ss: int = 2) -> np.ndarray:
    canvas = np.zeros((H * ss, W * ss), np.uint8)
    th = max(1, int(round(width * ss)))
    shift = 3
    one = float(1 << shift)
    for pts, cl in chains:
        xy = np.round(((pts[:, ::-1] + 0.5) * ss - 0.5) * one).astype(np.int32).reshape(-1, 1, 2)
        cv2.polylines(canvas, [xy], cl, 255, th, cv2.LINE_AA, shift)
    return cv2.resize(canvas, (W, H), interpolation=cv2.INTER_AREA).astype(np.float32) / 255.0


def render(res: dict, base: np.ndarray) -> np.ndarray:
    H, W = base.shape[:2]
    k = _k(H, W)
    out = base.astype(np.float32)
    cache = res.setdefault("_alpha_v2", {})
    a = res["_detail"][..., None]
    out = out * (1 - a) + np.array(INK_DETAIL, np.float32)[None, None, :] * a
    for key in ("bg", "inner", "obj", "fine", "sil"):
        al = cache.get(key)
        if al is None:
            al = hc._stroke_alpha(res["_lines"][key], PEN[key] * k, 2.5 * k)
            cache[key] = al
        al = al[..., None]
        out = out * (1 - al) + np.array(INK, np.float32)[None, None, :] * al
    return np.clip(out, 0, 255).astype(np.uint8)


# ------------------------------------------------------------- metrics
def measure(full, n, reg_cls, reg_seg, seg_names, seg_cls, counts, widths, palette, fparts, face_m, figure,
            k, area, detail_info=None, tries=None) -> dict:
    k2 = k * k
    names = [seg_names[s] for s in reg_seg]
    fp = {"eyes": sum(1 for x in names if x == "eye"), "eyebrows": sum(1 for x in names if x == "eyebrow"),
          "lips": sum(1 for x in names if x in ("upper lip", "lower lip")),
          "upper_lip": int("upper lip" in names), "lower_lip": int("lower lip" in names),
          "teeth": sum(1 for x in names if x == "teeth")}
    face_regions = [r for r in range(n) if reg_cls[r] == C_FACE]
    # fragments: regions that sit mostly on the face but are not the face skin or a face part
    face_zone = face_m.copy()
    for _nm, m in fparts:
        face_zone |= m
    frag = 0
    if face_zone.any():
        on_face = np.bincount(full[face_zone].ravel(), minlength=n)
        for r in range(n):
            if reg_cls[r] in (C_FACE, C_FP):
                continue
            if on_face[r] >= 0.6 * counts[r] and counts[r] >= 400 * k2:
                frag += 1
    fig_regs = [r for r in range(n) if reg_cls[r] in (C_FACE, C_HAIR, C_SKIN, C_GARM)]
    fig_area = float(figure.sum())
    small_fig = [r for r in fig_regs if counts[r] < 3000 * k2]
    bg_regs = [r for r in range(n) if reg_cls[r] == C_BG]
    bands = []
    for r in range(n):
        if reg_cls[r] in (C_FP, C_HAIR, C_OBJ, C_FACE):
            continue
        w = max(float(widths[r]), 1.0)
        if w < BAND_W * k and counts[r] / (w * w) > BAND_ELONG:
            bands.append(r)
    per_thing = np.bincount(reg_seg, minlength=len(seg_names))
    amin = np.array([AMIN[int(c)] * k2 for c in reg_cls])
    wmin = np.array([WMIN[int(c)] * k for c in reg_cls])
    under_a = [r for r in range(n) if counts[r] < amin[r] * 0.999]
    under_w = [r for r in range(n) if widths[r] < wmin[r] * 0.999 and reg_cls[r] != C_FP]
    hair_regs = [r for r in range(n) if reg_cls[r] == C_HAIR]
    return {
        "regions": int(n), "colors": len(palette),
        "smallest_region_px": int(counts.min()), "median_region_px": int(np.median(counts)),
        "largest_region_share": round(float(counts.max()) / area, 3),
        "narrowest_region_px": round(float(widths.min()), 1),
        "tap_min_px": int(AMIN[C_FP] * k2), "tap_min_width": round(WMIN[C_FP] * k, 1),
        "regions_below_class_min": len(under_a) + len(under_w),
        "face_parts": fp, "face_found": bool(face_m.any()),
        "face_share": round(float(face_m.mean()), 4),
        "face_skin_regions": len(face_regions), "face_fragments": int(frag),
        "hair_locks": len(hair_regs),
        "figure_regions": len(fig_regs),
        "figure_small_share": round(len(small_fig) / max(len(fig_regs), 1), 3),
        "figure_density_per_pct": round(len(fig_regs) / max(fig_area / area * 100.0, 0.5), 2),
        "background_regions": len(bg_regs),
        "bands": len(bands),
        "max_regions_per_thing": int(per_thing.max()) if len(per_thing) else 0,
        "max_regions_thing": seg_names[int(per_thing.argmax())] if len(per_thing) else "",
        "classes": {CLASS_NAMES[c]: int((reg_cls == c).sum()) for c in range(7)},
        "segments": seg_names,
        "detail": detail_info or {},
        "tries": tries or [],
    }


def verdict(m: dict) -> dict:
    """Automatic checks, honest version: counts, sizes AND structure (face
    built right, no mosaics, simplified backdrop, no doubled bands)."""
    fails = []
    if not REGIONS_OK[0] <= m["regions"] <= REGIONS_OK[1]:
        fails.append(f"regions {m['regions']} outside {REGIONS_OK[0]}-{REGIONS_OK[1]}")
    if not COLORS_OK[0] <= m["colors"] <= COLORS_OK[1]:
        fails.append(f"colours {m['colors']} outside {COLORS_OK[0]}-{COLORS_OK[1]}")
    if m["largest_region_share"] >= LARGEST_OK:
        fails.append(f"largest region {m['largest_region_share']:.0%} >= {LARGEST_OK:.0%}")
    if m["regions_below_class_min"]:
        fails.append(f"{m['regions_below_class_min']} regions below their tap size")
    fp = m["face_parts"]
    if m["face_found"]:
        if m["face_skin_regions"] != 1:
            fails.append(f"face skin in {m['face_skin_regions']} regions (want 1)")
        if m["face_fragments"]:
            fails.append(f"{m['face_fragments']} stray regions on the face")
        if not 1 <= fp["eyes"] <= 2:
            fails.append(f"{fp['eyes']} eye regions")
        if fp["eyebrows"] < min(1, fp["eyes"]):
            fails.append("no eyebrow region")
        if not (fp["upper_lip"] and fp["lower_lip"]):
            fails.append("lips not split into upper + lower")
    else:
        fails.append("no face found")
    if m["figure_small_share"] > 0.22:
        fails.append(f"mosaic: {m['figure_small_share']:.0%} of figure regions are tiny")
    if m["background_regions"] > BG_MAX + 4:
        fails.append(f"background in {m['background_regions']} regions (max {BG_MAX + 4})")
    if m["bands"] > 1:
        fails.append(f"{m['bands']} thin band regions (doubled contours)")
    if m["max_regions_per_thing"] > 40:
        fails.append(f"'{m['max_regions_thing']}' cut into {m['max_regions_per_thing']} regions")
    return {"verdict": "pass" if not fails else "fail", "fails": fails}
