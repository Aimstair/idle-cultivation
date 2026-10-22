"""Robe-dye masks for the hero sprites (05-Monetization: a dye recolours whatever robe the hero wears).

Every realm robe is painted with one dominant, saturated blue (the default dye, Royal Blue) and neutral
trims (white, cream, silver, brown, gold). The game recolours that blue in code; this module finds it.
`dye_mask(img, robe)` returns an 8-bit mask (255 = robe blue, 0 = keep): blue hue, enough saturation
and value to be cloth rather than the blue-black hair and its pale sheen, minus the eyes and small gems
of the head (compact blue blobs in the top of the sprite). The Mortal clothes are a faded slate blue, so
they use a looser saturation floor and a value floor that leaves the darker hair out.

build_assets.py writes the mask next to each hero sprite as `<sprite>_dye.webp` (lossless, grey);
lib/app/ui/kit/hero_look.dart reads it. Needs numpy and scipy.
"""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage as ndi

# (hue centre, full width, zero width) in degrees; (sat lo, hi, max); (val lo, hi)
PROFILES = {
    "silk": ((228, 20, 38), (.36, .52, 1.1), (.30, .46)),   # QC, QS, FE, GC and later robes: saturated blue
    # MO: faded slate-blue cotton; the hair ends fade to a more saturated blue (S ~.45), so cap S
    "mortal": ((224, 8, 15), (.15, .22, .43), (.22, .34)),
}


def robe_profile(name):
    return "mortal" if "_mortal_" in name else "silk"


def _hsv(a):
    rgb = a[..., :3].astype(np.float32) / 255
    mx, mn = rgb.max(-1), rgb.min(-1)
    d = mx - mn
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    h = np.zeros_like(mx)
    m = d > 1e-6
    rr = m & (mx == r)
    gg = m & (mx == g) & ~rr
    bb = m & ~rr & ~gg
    h[rr] = ((g - b)[rr] / d[rr]) % 6
    h[gg] = (b - r)[gg] / d[gg] + 2
    h[bb] = (r - g)[bb] / d[bb] + 4
    h *= 60
    s = np.where(mx > 0, d / np.maximum(mx, 1e-6), 0)
    return h, s, mx


def _ramp(x, lo, hi):
    return np.clip((x - lo) / (hi - lo), 0, 1)


def dye_weights(a, robe="silk"):
    """Float mask 0..1 for an RGBA uint8 array."""
    (hc, hf, hz), (s0, s1, smax), (v0, v1) = PROFILES[robe]
    h, s, v = _hsv(a)
    dh = np.abs((h - hc + 180) % 360 - 180)
    w = (1 - _ramp(dh, hf, hz)) * _ramp(s, s0, s1) * (1 - _ramp(s, smax - .03, smax + .03)) * _ramp(v, v0, v1) * (a[..., 3] / 255.0)
    H, W = w.shape
    if robe == "mortal":
        # the slate cloth is close to the hair's blue sheen: keep broad cloth, drop thin strands
        r = max(2, round(H / 300))
        st = ndi.generate_binary_structure(2, 1)
        broad = ndi.binary_opening(w > .3, structure=st, iterations=r)
        lab, n = ndi.label(broad)
        if n:  # and specks left in the hair
            area = np.bincount(lab.ravel(), minlength=n + 1)
            broad &= (area >= .0004 * H * W)[lab]
        w *= ndi.binary_dilation(broad, structure=st, iterations=2)
    # eyes, crown gems, earrings: compact blue blobs in the top 42% of the sprite
    lab, n = ndi.label(w > .25)
    if n:
        objs = ndi.find_objects(lab)
        area = np.bincount(lab.ravel(), minlength=n + 1)
        drop = []
        for i, (ys, xs) in enumerate(objs, 1):
            bh, bw = ys.stop - ys.start, xs.stop - xs.start
            compact = max(bh, bw) <= 2.4 * max(1, min(bh, bw))
            if ys.stop < .42 * H and area[i] < .0006 * H * W and compact:  # an eye is ~.0002-.0003 of the canvas
                drop.append(i)
        if drop:
            w[ndi.binary_dilation(np.isin(lab, drop), iterations=3)] = 0
    return w


# Painted parts that share the robe's blue but are not cloth, per source cutout (untrimmed pixels of the
# master): the jian blade of the battle pose (a centre line (x0, y0) -> (x1, y1) with a half thickness),
# the hair where the official art paints it navy with saturated blue sheen, and the meditation lotus
# (polygons). Found by eye on the dev sheet (`?demo=cosm:DYES`, screens/dev_dyes.dart): a new hero image
# whose hair or props catch the dye gets its polygons here.
EXCLUDE = {
    "m_battle": [((300, 622), (1024, 780), 28),
                 [(30, 270), (560, 230), (560, 330), (480, 420), (330, 450), (200, 460), (160, 530), (40, 500)]],
    "f_battle": [((380, 700), (1024, 852), 28),
                 [(0, 270), (560, 230), (560, 330), (520, 440), (420, 500), (300, 520), (230, 560), (200, 620), (100, 620), (0, 560)]],
    "m_meditate": [[(0, 180), (330, 180), (330, 420), (290, 520), (220, 640), (150, 690), (0, 690)],
                   [(640, 380), (1015, 380), (1015, 760), (930, 760), (760, 700), (660, 560)],
                   [(190, 1090), (830, 1090), (880, 1170), (930, 1260), (930, 1395), (90, 1395), (90, 1260), (150, 1170)]],
    "f_meditate": [[(30, 450), (345, 450), (345, 600), (310, 700), (290, 790), (200, 790), (100, 805), (30, 805)],
                   [(230, 1225), (800, 1225), (950, 1330), (950, 1536), (80, 1536), (80, 1330)]],
    "m_stand": [[(100, 450), (250, 450), (250, 590), (225, 700), (160, 720), (100, 700)],
                [(300, 80), (380, 80), (370, 300), (330, 470), (290, 470), (290, 300)]],
    "f_stand": [[(0, 320), (300, 320), (300, 500), (235, 560), (205, 700), (140, 780), (0, 800)],
                [(280, 20), (380, 20), (360, 260), (300, 300), (270, 250)]],
    "m_train": [[(60, 120), (360, 120), (345, 480), (300, 560), (240, 620), (225, 800), (60, 800)]],
    "f_train": [[(0, 380), (330, 380), (390, 450), (330, 560), (300, 650), (310, 780), (0, 780)]],
    "m_golden_core": [[(90, 480), (280, 480), (270, 560), (230, 700), (150, 720), (90, 700)],
                      [(300, 60), (370, 60), (360, 300), (330, 450), (300, 450)]],
    "f_golden_core": [[(0, 420), (150, 420), (150, 540), (130, 700), (60, 760), (0, 760)]],
    "f_mortal_stand": [[(0, 480), (230, 480), (230, 600), (150, 1000), (0, 1000)]],
}


def _exclude(w, key):
    H, W = w.shape
    shapes = EXCLUDE.get(key, [])
    polys = [p for p in shapes if isinstance(p, list)]
    if polys:
        cut = Image.new("L", (W, H), 0)
        d = ImageDraw.Draw(cut)
        for p in polys:
            d.polygon(p, fill=255)
        cut = np.array(cut.filter(ImageFilter.GaussianBlur(3))) / 255.0
        w *= 1 - cut
    lines = [p for p in shapes if isinstance(p, tuple)]
    if lines:
        yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
        for (x0, y0), (x1, y1), r in lines:
            dx, dy = x1 - x0, y1 - y0
            t = np.clip(((xx - x0) * dx + (yy - y0) * dy) / (dx * dx + dy * dy), 0, 1)
            d = np.hypot(xx - (x0 + t * dx), yy - (y0 + t * dy))
            w *= _ramp(d, r - 3, r + 3)
    return w


def source_key(path):
    """'.../hero_official/m_battle_cutout.png' -> 'm_battle'."""
    stem = path.replace("\\", "/").rsplit("/", 1)[-1].rsplit(".", 1)[0]
    return stem[:-len("_cutout")] if stem.endswith("_cutout") else stem


def dye_mask(img, source):
    """PIL RGBA image of the source cutout [source] (a path or key) -> PIL 'L' mask of the same size,
    softened by half a pixel."""
    key = source_key(source)
    w = _exclude(dye_weights(np.array(img.convert("RGBA")), robe_profile("_" + key + "_")), key)
    m = Image.fromarray((w * 255 + .5).astype(np.uint8), "L")
    return m.filter(ImageFilter.GaussianBlur(.6))
