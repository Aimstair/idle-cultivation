"""Prints the hero sprites' body axis for lib/app/ui/kit/hero_image.dart (heroAxis).

  py tool/hero_axis.py      (after tool/build_assets.py; paste the output over the heroAxis table)

The M1 hero sprites are trimmed to their alpha box, but long hair flowing to one side and an arm held
out widen that box unevenly, so the box's centre is not where the body sits. The axis is the centre of
the opaque base (the lotus, the crossed legs or the stance's feet: the bottom 20 % of the rows, alpha
> 128), as a fraction of the sprite's width. test/app/hero_axis_test.dart checks the table against the
assets.
"""
import glob, os
import numpy as np
from PIL import Image

CHARS = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "m1", "chars")


def axis(path):
    a = np.asarray(Image.open(path).getchannel("A"))
    h, w = a.shape
    band = a[int(h * .8):]
    cols = np.where((band > 128).any(0))[0]
    return w, h, (cols[0] + cols[-1] + 1) / 2 / w


if __name__ == "__main__":
    for p in sorted(glob.glob(os.path.join(CHARS, "hero_*.webp"))):
        name = os.path.basename(p)[:-5]
        if not (name.endswith("_meditate") or name.endswith("_train")):  # the poses the Hub and Train centre
            continue
        w, h, ax = axis(p)
        print(f"  '{name}': ({w}, {h}, {ax:.3f}),")
