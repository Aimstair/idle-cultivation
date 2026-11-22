"""Store art helper: remove the fake checkerboard that GPT baked into ENCLOSED gaps of a cutout
(e.g. between hair strands), which the flood-fill keyer of tools/inbox.py cannot reach from the border.

    py tools/store/clean_cutouts.py [--report]

For each source below it finds the connected regions of light, neutral pixels (the checker's two greys,
about 255 and 237) that are opaque, keeps the regions rimmed by the strands' saturated highlights that show both checker greys, keys those out, and softens the new edges.
Results go to tools/store/cutouts/<name>.png (the masters are left untouched). --report only prints.
"""
import os
import sys
from collections import deque
from PIL import Image, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(os.path.dirname(__file__), "cutouts")
# Only f_meditate has baked checker gaps (its hair). On the other poses this heuristic also catches eye
# whites and white collars rimmed by blue, so they are used as they are (checked at full size in the frames).
# (source, smallest region keyed): the battle poses (set 3, promo.html) have big checker gaps between the
# sword, the arm and the hair; a 400 px floor keeps their eye whites and white cloth specks untouched.
SOURCES = [
    ("art/masters/hero_official/f_meditate_cutout.png", 25),
    ("art/masters/hero_official/f_battle_cutout.png", 400, [(90, 670), (390, 795), (240, 875)]),
    ("art/masters/hero_official/m_battle_cutout.png", 400),
]


def light(c):
    return min(c[:3]) >= 222 and max(c[:3]) - min(c[:3]) <= 10 and c[3] > 200


def grey_mix(pts, px):
    """Share of the region in the checker's lighter grey (the rest is the darker grey, ~237)."""
    return sum(1 for x, y in pts if min(px[x, y][:3]) >= 247) / len(pts)


def process(rel, report, min_px=25, seeds=()):
    """seeds: points inside checker gaps rimmed by neutral fur/cloth, which the rim test misses; their light
    region is keyed as well."""
    im = Image.open(os.path.join(ROOT, rel)).convert("RGBA")
    w, h = im.size
    px = im.load()
    seen = bytearray(w * h)
    kill = []
    found = []
    for y0 in range(h):
        for x0 in range(w):
            i = y0 * w + x0
            if seen[i] or not light(px[x0, y0]):
                continue
            comp, q = [], deque([(x0, y0)])
            seen[i] = 1
            touches_clear = False
            border = []
            while q:
                x, y = q.popleft()
                comp.append((x, y))
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    if 0 <= nx < w and 0 <= ny < h:
                        j = ny * w + nx
                        if seen[j]:
                            continue
                        c = px[nx, ny]
                        if c[3] < 40:
                            touches_clear = True
                        if light(c):
                            seen[j] = 1
                            q.append((nx, ny))
                        elif c[3] > 200:
                            border.append(c)
            if len(comp) < min_px or not border:
                continue
            sat = sum((max(c[:3]) - min(c[:3])) / max(1, max(c[:3])) for c in border) / len(border)
            mix = grey_mix(comp, px)
            # a hair gap: rimmed by the strands' saturated blue highlights (fur and cloth are rimmed by
            # near-neutral shading) and showing both checker greys in similar amounts
            if sat >= .15 and .25 <= mix <= .75:
                kill.append(comp)
                found.append((len(comp), round(sat, 2), round(mix, 2), comp[0]))
    for sx, sy in seeds:
        if not light(px[sx, sy]):
            print("  seed not light:", (sx, sy), px[sx, sy]); continue
        comp, q, seen2 = [], deque([(sx, sy)]), {(sx, sy)}
        while q:
            x, y = q.popleft(); comp.append((x, y))
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < w and 0 <= ny < h and (nx, ny) not in seen2 and light(px[nx, ny]):
                    seen2.add((nx, ny)); q.append((nx, ny))
        kill.append(comp); found.append((len(comp), "seed", (sx, sy)))
    print(rel, "checker regions:", len(found), sum(f[0] for f in found), "px", found[:8])
    if report:  # a lime map of what would be keyed, for review
        dbg = im.convert("RGB")
        dp = dbg.load()
        for comp in kill:
            for x, y in comp:
                dp[x, y] = (0, 255, 0)
        os.makedirs(OUT, exist_ok=True)
        dbg.save(os.path.join(OUT, "_debug_" + os.path.basename(rel)))
        return
    keep = Image.new("L", (w, h), 255)
    kp = keep.load()
    for comp in kill:
        for x, y in comp:
            kp[x, y] = 0
    keep = keep.filter(ImageFilter.MinFilter(3)).filter(ImageFilter.GaussianBlur(0.8))
    a = im.getchannel("A")
    from PIL import ImageChops
    im.putalpha(ImageChops.multiply(a, keep))
    os.makedirs(OUT, exist_ok=True)
    name = os.path.basename(rel)
    im.save(os.path.join(OUT, name), optimize=True)


if __name__ == "__main__":
    rep = "--report" in sys.argv
    for src in SOURCES:
        process(src[0], rep, src[1], src[2] if len(src) > 2 else ())
