"""Launcher and web icons from the chosen store icon (B, Golden Core), without the seal.

    py tools/store/launcher.py      (after `node tools/store/render.js launcher`)

Source: store/play/launcher_B_bare.png (1024 x 1024, rendered from tools/store/icon.html?v=B&bare=1).
Writes:
  game/android/app/src/main/res/mipmap-<dpi>/ic_launcher.png          legacy square icon (API < 26)
  game/android/app/src/main/res/mipmap-<dpi>/ic_launcher_round.png    legacy round icon
  game/android/app/src/main/res/mipmap-<dpi>/ic_launcher_foreground.png  adaptive foreground (108 dp)
  game/android/app/src/main/res/mipmap-anydpi-v26/ic_launcher(.xml, _round.xml)
  game/android/app/src/main/res/values/ic_launcher_background.xml
  game/web/favicon.png, game/web/icons/Icon-{192,512}.png, Icon-maskable-{192,512}.png

Adaptive icons show only the central 72 of 108 dp. The whole icon is scaled to 76/108 of the layer, so the
mask trims just its outer edge (the face sits in the icon's central 66%); the rest of the layer is the
icon's own edge colour, which also fills the slack when launchers shift the layer for parallax.
"""
from pathlib import Path

from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / 'store' / 'play' / 'launcher_B_bare.png'
RES = ROOT / 'game' / 'android' / 'app' / 'src' / 'main' / 'res'
WEB = ROOT / 'game' / 'web'

DPI = {'mdpi': 1, 'hdpi': 1.5, 'xhdpi': 2, 'xxhdpi': 3, 'xxxhdpi': 4}
ICON_FILL = 76 / 108  # share of the adaptive layer the icon covers
EDGE = '#130710'  # the icon's outer ink (icon.html variant B ground)


def rgb(hex_):
    return tuple(int(hex_[i:i + 2], 16) for i in (1, 3, 5))


def layer(src, size, fill):
    """The icon centred on an edge-coloured square, covering `fill` of it."""
    out = Image.new('RGBA', (size, size), rgb(EDGE) + (255,))
    s = round(size * fill)
    out.alpha_composite(src.resize((s, s), Image.LANCZOS), ((size - s) // 2, (size - s) // 2))
    return out


def rounded(im, radius):
    mask = Image.new('L', im.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, im.width - 1, im.height - 1), radius, fill=255)
    out = im.copy()
    out.putalpha(mask)
    return out


def circle(im):
    mask = Image.new('L', im.size, 0)
    ImageDraw.Draw(mask).ellipse((0, 0, im.width - 1, im.height - 1), fill=255)
    out = im.copy()
    out.putalpha(mask)
    return out


def main():
    src = Image.open(SRC).convert('RGBA')
    for dpi, k in DPI.items():
        d = RES / f'mipmap-{dpi}'
        d.mkdir(parents=True, exist_ok=True)
        legacy = round(48 * k)
        # legacy icons: 44 of 48 dp visible, as the old launcher templates draw them
        icon = layer(src, legacy, 44 / 48)
        rounded(icon, round(legacy * .16)).save(d / 'ic_launcher.png', optimize=True)
        circle(layer(src, legacy, 1.0)).save(d / 'ic_launcher_round.png', optimize=True)
        layer(src, round(108 * k), ICON_FILL).save(d / 'ic_launcher_foreground.png', optimize=True)

    v26 = RES / 'mipmap-anydpi-v26'
    v26.mkdir(exist_ok=True)
    xml = ('<?xml version="1.0" encoding="utf-8"?>\n'
           '<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">\n'
           '    <background android:drawable="@color/ic_launcher_background"/>\n'
           '    <foreground android:drawable="@mipmap/ic_launcher_foreground"/>\n'
           '</adaptive-icon>\n')
    (v26 / 'ic_launcher.xml').write_text(xml, encoding='utf-8')
    (v26 / 'ic_launcher_round.xml').write_text(xml, encoding='utf-8')
    (RES / 'values' / 'ic_launcher_background.xml').write_text(
        '<?xml version="1.0" encoding="utf-8"?>\n<resources>\n'
        f'    <color name="ic_launcher_background">{EDGE}</color>\n</resources>\n', encoding='utf-8')

    # web: plain icons are the full square; maskable ones keep the face inside the 80% safe circle
    full = lambda n: src.resize((n, n), Image.LANCZOS).convert('RGB')
    full(192).save(WEB / 'icons' / 'Icon-192.png', optimize=True)
    full(512).save(WEB / 'icons' / 'Icon-512.png', optimize=True)
    for n in (192, 512):
        layer(src, n, .9).convert('RGB').save(WEB / 'icons' / f'Icon-maskable-{n}.png', optimize=True)
    full(64).save(WEB / 'favicon.png', optimize=True)
    print('launcher + web icons written')


if __name__ == '__main__':
    main()
