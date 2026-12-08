"""The woman's mask for the cut-out library card (owner 2026-12-06: the Library shows only the woman, background
removed, in black and white).

Writes 06_person.png (white = the woman, at the size of 00_source) into a level folder. The game packer
(tools/pack_levels.py) turns it into thumb_cut.webp, snapped to the page's own regions.

The mask is SAM's "woman" mask from the level's _masks.npz (else the union of body parts and garments), plus
costume parts that touch her: wings, horns, a tail, a hat or crown, a cape. A fairy keeps her wings, a cowgirl
her hat; horses, chairs, cars and the room stay out.

    python person_cut.py "<level folder>" ...        # writes <folder>/06_person.png
"""
from __future__ import annotations

import sys
from pathlib import Path

import cv2
import numpy as np

HERE = Path(__file__).resolve().parent
if str(HERE) not in sys.path:
    sys.path.insert(0, str(HERE))
import hot_cbn as hc  # noqa: E402
import kid_cbn as kc  # noqa: E402

COSTUME_WORDS = {"wings", "wing", "horns", "horn", "tail", "ears", "hat", "cowboy hat", "witch hat", "crown",
                 "tiara", "headpiece", "flower crown", "halo", "cape", "cloak", "veil", "hood", "gloves",
                 "boots", "shoes", "heels", "sneakers", "sandals", "scarf", "shawl", "stole", "headband", "bow",
                 "ribbon"}
GARMENT_WORDS = {"sweater", "jumper", "cardigan", "hoodie", "vest", "bodysuit", "leotard", "romper", "jumpsuit",
                 "kimono", "sarong", "wrap", "outfit", "costume", "sleeve", "sleeves", "collar"}
# Not here: "fur" (SAM also calls a fur rug "fur") and furniture, vehicles or animals she touches.
# SAM often finds the whole costumed figure under the creature's name.
CHARACTER_WORDS = {"fairy", "vampire", "werewolf", "witch", "mermaid", "angel", "goddess", "devil", "demon",
                   "succubus", "elf", "nymph", "siren", "sorceress", "valkyrie", "queen", "princess", "dancer"}


WORDS = set(hc.PERSON_WORDS) | COSTUME_WORDS | GARMENT_WORDS | CHARACTER_WORDS


def person_cut_mask(level_dir: Path) -> np.ndarray | None:
    src = next((level_dir / n for n in ("00_source.jpg", "00_source.png") if (level_dir / n).is_file()), None)
    if src is None or not (level_dir / "_masks.npz").is_file():
        return None
    im = cv2.imread(str(src), cv2.IMREAD_GRAYSCALE)
    H, W = im.shape[:2]
    masks = hc.fit_masks(kc.load_masks(level_dir / "_masks.npz"), H, W)
    m = hc.person_mask(masks, H, W)
    if m.mean() < 0.02:
        return None
    k = max(3, int(round(min(H, W) * 0.012)) | 1)
    near = cv2.dilate(m.astype(np.uint8), np.ones((k, k), np.uint8)).astype(bool)
    for name, mk, _s in masks:
        if str(name).strip().lower() in WORDS and mk.any() and (mk & near).sum() >= 0.05 * mk.sum():
            m |= mk
    return m


def write_person_png(level_dir: Path) -> Path | None:
    m = person_cut_mask(level_dir)
    if m is None:
        return None
    out = level_dir / "06_person.png"
    cv2.imwrite(str(out), m.astype(np.uint8) * 255, [cv2.IMWRITE_PNG_COMPRESSION, 9])
    return out


if __name__ == "__main__":
    bad = 0
    for a in sys.argv[1:]:
        p = write_person_png(Path(a))
        print(p if p else f"NO MASK: {a}")
        bad += p is None
    sys.exit(1 if bad else 0)
