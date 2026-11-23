"""Builds game/assets/ from the repo's art and audio (re-run after art or audio changes).

  py game/tool/build_assets.py [--force]   M1-PLAN §7: WebP + OGG into assets/m1/ (list in tool/assets_m1.txt), the
                                           Ma Shan Zheng subset into assets/fonts/, a size report against the §7.2
                                           budget (exit 1 above it) and game/tool/pubspec_m1.yaml
  --no-svg skips the SVG export, --no-audio skips the OGG encode (both skip up-to-date files anyway).
  --fonts only rebuilds the fonts (after new translations: game/L10N.md) and prints their size.
  Fonts: Baloo 2 / Nunito (Latin + Vietnamese, from assets/fonts/src/), the Ma Shan Zheng brush subset (the
  English strings' and Dart sources' hanzi), and for Simplified Chinese ZCOOL KuaiLe (headings, Baloo's role) and
  Noto Sans SC Bold (body, Nunito's role), subset to the hanzi of every lib/l10n/app_*.arb and
  assets/l10n/content_*.json (sources downloaded once from github.com/google/fonts into assets/fonts/src/).
  --m1 is accepted and ignored (the M0 PNG/WAV mode is gone; the app only reads assets/m1/).
"""
import csv, glob, os, re, shutil, subprocess, sys, tempfile, time
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
import dye_mask  # game/tool/dye_mask.py: the robe-dye masks of the hero sprites (needs numpy + scipy)

GAME = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(GAME)
M1 = os.path.join(GAME, "assets", "m1")
PNG = os.path.join(GAME, "assets", "art")          # tools/export/export.js output (1x, 2.0x/, 3.0x/)
FONTS = os.path.join(GAME, "assets", "fonts")
MB = 1e6
BUDGET = {"ui": 12.5, "bg": 14.5, "char": 10, "audio": 25, "fonts": 1.5}   # MB, M1-PLAN §7.2
ENGINE, TOTAL = 20, 85
QUALITY = {"ui": 90, "bg": 80, "char": 85}
HEIGHT = {"Swift": 190, "Brute": 240, "Swarm": 180, "Caster": 200, "Tank": 220, "Boss": 380, "Mini-boss": 300}
M1_BOARDS = ["F0[1-8]", "F1[0-8]", "F2[1-3]", "F3[0-4]", "F4[0-3]", "F4[5-7]", "F5[0-3]", "F57", "F6[0134679]", "F7[01]"]
HANZI_SAFETY = ("开脉凝气气海筑基金丹元婴化神破虚大乘大飞升凡人凡界仙界 凡体铜皮铁骨银髓玉肌金身金刚仙体炼体 金木水火土雷冰风毒 "
                "一二三四五六七八九十百千万零 突破天劫轮回闭关走火入魔内伤解锁秘境通关首通战法击败胜败宝阁灵石丹药剑刀功"
                "道心魂天地人魔妖兽龙凤福寿运层级境关门山林湖峰洞府宗派修炼采矿锻造工匠试任务设置目录")
# the brush font draws decoration (seals, the hero's hanzi name), never translated text: only the English strings
FONT_TEXT = ["design/screens/*.dc.html", "game/lib/**/*.dart", "game/lib/l10n/app_en.arb", "content/00-Registry.md",
             "content/01-Realms.md", "content/14-UI-Tutorial.md"]
FONT_SRC, FONT_OUT = "MaShanZheng-Regular.ttf", "MaShanZheng-M1.ttf"
# gen-l10n output (every language's strings as Dart): read the arb files instead
GENERATED_L10N = re.compile(r"lib/l10n/app_localizations[_a-z]*.dart$")
# Latin + Vietnamese UI fonts: subset from assets/fonts/src/ (Devanagari and Cyrillic dropped, no hinting)
LATIN_FONTS = ["Baloo2-Bold.ttf", "Baloo2-ExtraBold.ttf", "Nunito-Bold.ttf", "Nunito-ExtraBold.ttf"]
LATIN_DROP = [(0x0400, 0x052F), (0x0900, 0x097F), (0x1CD0, 0x1CFF), (0xA8E0, 0xA8FF)]
# Simplified Chinese (08-Art-Bible §5): (source in assets/fonts/src/, download url, output, wght instance or None, the
# Latin face it backs up). Each takes its Latin face's vertical metrics, so a line mixing the two ("金丹 3") is no
# taller than a Latin line and the boards' fixed boxes hold (the hanzi stay on the baseline).
CJK_FONTS = [
    ("NotoSansSC[wght].ttf", "https://github.com/google/fonts/raw/main/ofl/notosanssc/NotoSansSC%5Bwght%5D.ttf",
     "NotoSansSC-Bold-M1.ttf", 700, "Nunito-Bold.ttf"),
    ("ZCOOLKuaiLe-Regular.ttf", "https://github.com/google/fonts/raw/main/ofl/zcoolkuaile/ZCOOLKuaiLe-Regular.ttf",
     "ZCOOLKuaiLe-M1.ttf", None, "Baloo2-Bold.ttf"),
]
CJK_TEXT = ["game/lib/l10n/app_*.arb", "game/assets/l10n/content_*.json", "game/lib/**/*.dart"]
FONTS_M1 = LATIN_FONTS + [FONT_OUT] + [c[2] for c in CJK_FONTS]


# ---------- M1 ----------

def read_list(path):
    sets = {"ui": {}, "bg": {}, "char": {}, "audio": {}}
    for line in open(path, encoding="utf-8"):
        parts = line.split("#")[0].split()
        if not parts:
            continue
        drop = parts[0].startswith("-")
        kind = parts[0].lstrip("-")
        files = sorted(glob.glob(os.path.join(ROOT, parts[1])))
        if not files and not drop:
            print(f"  ! no match: {parts[1]}")
        for f in files:
            rel = os.path.relpath(f, ROOT).replace("\\", "/")
            if drop:
                sets[kind].pop(rel, None)
            else:
                sets[kind][rel] = int(parts[2]) if len(parts) > 2 else None
    return sets


def webp(job):
    kind, src, out, height = job
    im = Image.open(src)
    im = im.convert("RGBA")
    if kind in ("char", "dye"):
        box = im.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
        if kind == "dye":  # the robe-dye mask, cut and scaled exactly like its sprite
            im = dye_mask.dye_mask(im, src)
        im = im.crop(box)
        if height:
            im = im.resize((round(height * im.width / im.height), height), Image.LANCZOS)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    if kind == "dye":
        im.convert("RGB").save(out, "WEBP", lossless=True, method=6)
        return out
    if im.getchannel("A").getextrema()[0] == 255:
        im = im.convert("RGB")
    im.save(out, "WEBP", quality=QUALITY["char" if kind == "portrait" else kind], method=6)
    return out


def char_name(rel):
    stem = os.path.splitext(os.path.basename(rel))[0]
    return "hero_" + stem[:-len("_cutout")] if "/hero_official/" in rel else stem


def portrait_name(name):
    """Stand-type hero sprites get a portrait (the untrimmed stand for the round portrait windows):
    hero_m_stand -> hero_m_portrait, hero_m_mortal_stand -> hero_m_mortal_portrait, hero_m_golden_core ->
    hero_m_gc_portrait, hero_m_qc_stand -> hero_m_qc_portrait. None for other poses."""
    m = re.fullmatch(r"hero_([mf])_(?:(\w+?)_)?stand", name)
    if m:
        return f"hero_{m[1]}_{m[2] + '_' if m[2] else ''}portrait"
    m = re.fullmatch(r"hero_([mf])_golden_core", name)
    return f"hero_{m[1]}_gc_portrait" if m else None


def hero_pending(name, manifest):
    """A hero sprite whose manifest row is not approved yet (todo / review / redo, e.g. a pose that came
    out wrong) is left out of the game; the app falls back to the nearest robe that has the pose."""
    row = manifest.get(name)
    return row is not None and row.get("where") == "Hero" and row.get("status") != "done"


def monster_pending(name, manifest):
    """An M2 monster image whose manifest row is not approved yet (todo / review / redo) stays out of the
    game: the app draws the row's stand-in (lib/core/content/monsters_m2.dart m2SpriteStandIn) until then."""
    row = manifest.get(name)
    return row is not None and row.get("milestone") == "M2" and row.get("where", "").split(" ")[0] in ("Map", "D2", "D3") \
        and row.get("status") != "done"


def image_jobs(sets, manifest, force):
    jobs, made = [], {"ui": [], "bg": [], "char": []}
    for rel in sets["ui"]:
        d, n = os.path.split(rel[len("art/"):-len(".svg")])
        for s in ("2.0x", "3.0x"):
            jobs.append(("ui", os.path.join(PNG, d, s, n + ".png"), os.path.join(M1, d, s, n + ".webp"), None))
    for rel in sets["bg"]:
        d, n = os.path.split(rel[len("art/"):-len(".svg")])
        jobs.append(("bg", os.path.join(PNG, d, "2.0x", n + ".png"), os.path.join(M1, d, n + ".webp"), None))
    for rel, h in sets["char"].items():
        name = char_name(rel)
        if hero_pending(name, manifest) or monster_pending(name, manifest):
            print(f"  i {name}: manifest row is '{manifest[name]['status']}', not shipped until approved")
            continue
        if h is None:
            arch = manifest.get(name, {}).get("archetype")
            if arch not in HEIGHT:
                print(f"  ! {name}: no height and no manifest archetype, kept at source size")
            h = HEIGHT.get(arch)
        jobs.append(("char", os.path.join(ROOT, rel), os.path.join(M1, "chars", name + ".webp"), h))
        hero = name.startswith("hero_") and "expressions" not in name
        if hero:  # robe-dye mask beside the sprite (<sprite>_dye.webp, lib/app/ui/kit/hero_look.dart)
            jobs.append(("dye", os.path.join(ROOT, rel), os.path.join(M1, "chars", name + "_dye.webp"), h))
        pname = portrait_name(name) if hero else None
        if pname:
            for k, suffix in (("portrait", ""), ("dyeportrait", "_dye")):
                jobs.append((k, os.path.join(ROOT, rel), os.path.join(M1, "chars", pname + suffix + ".webp"), None))
    todo = []
    mask_src = os.path.join(GAME, "tool", "dye_mask.py")
    for j in jobs:
        kind = j[0] if j[0] in made else "char"
        made[kind].append(j[2])
        if not os.path.exists(j[1]):
            print(f"  ! missing source {os.path.relpath(j[1], ROOT)}")
            made[kind].remove(j[2])
        elif force or not os.path.exists(j[2]) or os.path.getmtime(j[2]) < os.path.getmtime(j[1]) or \
                (j[0] in ("dye", "dyeportrait") and os.path.getmtime(j[2]) < os.path.getmtime(mask_src)):
            todo.append(j)
    return todo, made


# The alpha boxes of the official stands (1024 x 1536): a stand cutout that was trimmed (the robes made by
# the drop folder) is placed back into this box, so every robe's portrait has the same framing.
STAND_BOX = {"m": (118, 13, 845, 1530), "f": (6, 18, 971, 1527)}


def stand_canvas(src, layer=None):
    """The stand [src] on the official 1024 x 1536 framing; [layer] (e.g. its dye mask, same size as the
    source) is moved the same way."""
    im = Image.open(src).convert("RGBA")
    layer = im if layer is None else layer
    if im.size == (1024, 1536):
        return layer
    sex = os.path.basename(src)[0]
    x0, y0, x1, y1 = STAND_BOX.get(sex, STAND_BOX["m"])
    box = im.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
    layer = layer.crop(box)
    h = y1 - y0
    layer = layer.resize((round(h * layer.width / layer.height), h), Image.LANCZOS)
    out = Image.new(layer.mode, (1024, 1536), 0)
    out.paste(layer, (round((x0 + x1) / 2 - layer.width / 2), y0))
    return out


def portrait(job):
    # untrimmed stand for the portrait crop (the boards place a 150x225 image in a 58x56 window)
    kind, src, out = job[:3]
    if kind == "dyeportrait":  # the mask is found on the source cutout, then framed like the portrait
        mask = dye_mask.dye_mask(Image.open(src).convert("RGBA"), src)
        stand_canvas(src, mask).resize((300, 450), Image.LANCZOS).convert("RGB").save(out, "WEBP", lossless=True, method=6)
        return
    stand_canvas(src).resize((300, 450), Image.LANCZOS).save(out, "WEBP", quality=QUALITY["char"], method=6)


def hanzi():
    pat = re.compile(r"[　-〿㐀-鿿豈-﫿＀-￯]")
    found = set()
    for g in FONT_TEXT:
        for f in glob.glob(os.path.join(ROOT, g), recursive=True):
            if GENERATED_L10N.search(f.replace("\\", "/")):
                continue
            found |= set(pat.findall(open(f, encoding="utf-8", errors="ignore").read()))
    found |= set(pat.findall(HANZI_SAFETY))
    return found


def subset_font():
    src, out = os.path.join(FONTS, FONT_SRC), os.path.join(FONTS, FONT_OUT)
    chars = hanzi()
    text = "".join(sorted(chars)) + "".join(chr(c) for c in range(0x20, 0x7f)) + "·×—–…“”‘’"
    with tempfile.NamedTemporaryFile("w", encoding="utf-8", suffix=".txt", delete=False) as t:
        t.write(text)
    try:
        subprocess.run([sys.executable, "-m", "fontTools.subset", src, f"--text-file={t.name}", f"--output-file={out}",
                        "--no-hinting", "--layout-features=*"], check=True)
    finally:
        os.remove(t.name)
    cjk = sum(1 for c in chars if "㐀" <= c <= "鿿")
    print(f"  {FONT_OUT}: {cjk} hanzi + ASCII, {os.path.getsize(src) / MB:.2f} MB -> {os.path.getsize(out) / MB:.3f} MB")


def _subset(font, opts_text=None, unicodes=None):
    from fontTools import subset
    o = subset.Options()
    o.layout_features, o.name_IDs, o.notdef_outline, o.hinting = ["*"], ["*"], True, False
    s = subset.Subsetter(o)
    s.populate(text=opts_text or "", unicodes=unicodes or [])
    s.subset(font)


def subset_latin():
    from fontTools.ttLib import TTFont
    for name in LATIN_FONTS:
        src, out = os.path.join(FONTS, "src", name), os.path.join(FONTS, name)
        f = TTFont(src)
        keep = [u for u in f.getBestCmap() if not any(a <= u <= b for a, b in LATIN_DROP)]
        _subset(f, unicodes=keep)
        f.recalcTimestamp = False  # keep head.modified from the source: same input, same bytes (no git churn)
        f.save(out)
        print(f"  {name}: {len(keep)} chars, {os.path.getsize(src) / MB:.3f} MB -> {os.path.getsize(out) / MB:.3f} MB")


def cjk_chars():
    # hanzi and CJK punctuation, plus the symbols the strings use (arrows, ✓, ▲ ...) that the Latin faces lack
    pat = re.compile(r"[ -⯿　-〿㐀-鿿豈-﫿＀-￯]")
    found = set()
    for g in CJK_TEXT:
        for f in glob.glob(os.path.join(ROOT, g), recursive=True):
            if GENERATED_L10N.search(f.replace("\\", "/")):
                continue
            found |= set(pat.findall(open(f, encoding="utf-8", errors="ignore").read()))
    found |= set(pat.findall(HANZI_SAFETY))
    return found | set("·×—–…“”‘’、。，：；！？「」『』（）《》〈〉【】～·")


def subset_cjk():
    import urllib.request
    from fontTools.ttLib import TTFont
    from fontTools.varLib import instancer
    chars = cjk_chars()
    text = "".join(sorted(chars)) + "".join(chr(c) for c in range(0x20, 0x7f))
    for src_name, url, out_name, wght, latin in CJK_FONTS:
        src, out = os.path.join(FONTS, "src", src_name), os.path.join(FONTS, out_name)
        if not os.path.exists(src):
            print(f"  downloading {url}")
            os.makedirs(os.path.dirname(src), exist_ok=True)
            urllib.request.urlretrieve(url, src)
        f = TTFont(src)
        _subset(f, opts_text=text)
        if wght is not None:
            f = instancer.instantiateVariableFont(f, {"wght": wght}, updateFontNames=False)
        ref = TTFont(os.path.join(FONTS, latin))
        k = f["head"].unitsPerEm / ref["head"].unitsPerEm
        for tag, names in (("hhea", ("ascent", "descent", "lineGap")),
                           ("OS/2", ("sTypoAscender", "sTypoDescender", "sTypoLineGap", "usWinAscent", "usWinDescent"))):
            for n in names:
                setattr(f[tag], n, round(getattr(ref[tag], n) * k))
        f["OS/2"].fsSelection = (f["OS/2"].fsSelection & ~128) | (ref["OS/2"].fsSelection & 128)
        f.recalcTimestamp = False  # deterministic output
        f.save(out)
        cjk = sum(1 for c in chars if "㐀" <= c <= "鿿")
        print(f"  {out_name}: {cjk} hanzi, {os.path.getsize(src) / MB:.2f} MB -> {os.path.getsize(out) / MB:.3f} MB")


def build_fonts():
    subset_latin()
    subset_font()
    subset_cjk()


def check_coverage(sets, manifest, made):
    names = {os.path.splitext(os.path.basename(p))[0] for p in made["char"]}
    missing = [i for i, r in manifest.items() if r["milestone"] == "M1" and i not in names and not hero_pending(i, manifest)]
    if missing:
        print(f"  ! M1 manifest rows without a sprite: {' '.join(missing)}")
    listed = set(sets["ui"]) | set(sets["bg"]) | set(sets["char"])
    refs = set()
    for b in M1_BOARDS:
        for f in glob.glob(os.path.join(ROOT, "design", "screens", b + "_*.dc.html")):
            refs |= set(re.findall(r"@/(art/[\w/.-]+\.(?:svg|png))", open(f, encoding="utf-8").read()))
    extra = sorted(r for r in refs - listed if "/pets/" not in r)
    if extra:
        print(f"  i {len(extra)} files on the M1 boards not in assets_m1.txt (sample/M2 art on the boards?):")
        for r in extra:
            print("     ", r)


def pubspec(made):
    rel = lambda p: os.path.relpath(p, GAME).replace("\\", "/")
    lines = ["# Generated by game/tool/build_assets.py: the pubspec.yaml `flutter:` entries for the M1 asset set.",
             "# UI/icon/VFX images have only 2.0x/ and 3.0x/ variants, so each needs its own main entry (Flutter",
             "# resolves variants per listed file; a directory entry would not see them).", "flutter:", "  assets:"]
    # assets/vfx_recipes/: the combat-art VFX timelines (copies of art/vfx/recipes, test/app/vfx_recipes_sync_test.dart)
    for d in sorted({os.path.dirname(rel(p)) + "/" for k in ("bg", "char", "audio") for p in made[k]} | {"assets/l10n/", "assets/vfx_recipes/"}):
        lines.append(f"    - {d}")
    for p in sorted({rel(p).replace("/2.0x/", "/").replace("/3.0x/", "/") for p in made["ui"]}):
        lines.append(f"    - {p}")
    lines += ["  fonts:", "    - family: Baloo2", "      fonts:", "        - asset: assets/fonts/Baloo2-Bold.ttf", "          weight: 700",
              "        - asset: assets/fonts/Baloo2-ExtraBold.ttf", "          weight: 800", "    - family: Nunito", "      fonts:",
              "        - asset: assets/fonts/Nunito-Bold.ttf", "          weight: 700", "        - asset: assets/fonts/Nunito-ExtraBold.ttf",
              "          weight: 800", "    - family: MaShanZheng", "      fonts:", f"        - asset: assets/fonts/{FONT_OUT}",
              "    - family: ZcoolKuaiLe # Simplified Chinese headings (Baloo 2's role), subset by tool/build_assets.py --fonts", "      fonts:", f"        - asset: assets/fonts/{CJK_FONTS[1][2]}",
              "    - family: NotoSansSC # Simplified Chinese body (Nunito's role), Bold, subset by tool/build_assets.py --fonts", "      fonts:", f"        - asset: assets/fonts/{CJK_FONTS[0][2]}", "          weight: 700"]
    open(os.path.join(GAME, "tool", "pubspec_m1.yaml"), "w", encoding="utf-8", newline="\n").write("\n".join(lines) + "\n")
    print(f"  game/tool/pubspec_m1.yaml: {len(lines)} lines")


def report(made):
    sizes = {k: sum(os.path.getsize(p) for p in made[k]) / MB for k in ("ui", "bg", "char", "audio")}
    sizes["fonts"] = sum(os.path.getsize(os.path.join(FONTS, f)) for f in FONTS_M1) / MB
    labels = {"ui": "UI + icons + VFX (2x/3x WebP)", "bg": "Backgrounds + grounds + maps", "char": "Characters",
              "audio": "Audio (OGG)", "fonts": "Fonts"}
    print("\nSize report (M1-PLAN 7.2)")
    ok = True
    for k, label in labels.items():
        n = len(made[k]) if k in made else len(FONTS_M1)
        over = sizes[k] > BUDGET[k]
        ok &= not over
        print(f"  {label:32s} {n:4d} files {sizes[k]:7.2f} MB / {BUDGET[k]:5.1f} MB  {'OVER' if over else 'ok'}")
    total = sum(sizes.values())
    over = total + ENGINE > TOTAL
    ok &= not over
    print(f"  {'Assets total':32s}            {total:7.2f} MB  (+ ~{ENGINE} MB engine = {total + ENGINE:.1f} / {TOTAL} MB)  {'OVER' if over else 'ok'}")
    return ok


def build_m1():
    t0 = time.time()
    force = "--force" in sys.argv
    sets = read_list(os.path.join(GAME, "tool", "assets_m1.txt"))
    if "--no-svg" not in sys.argv:
        dirs = sorted({os.path.dirname(r)[len("art/"):] + "/" for k in ("ui", "bg") for r in sets[k]})
        subprocess.run(["node", os.path.join(ROOT, "tools", "export", "export.js"), *dirs], check=True)
    if "--no-audio" not in sys.argv:
        subprocess.run([sys.executable, os.path.join(ROOT, "tools", "audio", "encode.py"),
                        "audio/music/", "audio/stingers/", "audio/ambience/", "audio/sfx/"], check=True)
        sets["audio"] = read_list(os.path.join(GAME, "tool", "assets_m1.txt"))["audio"]
    t1 = time.time()
    manifest = {r["id"]: r for r in csv.DictReader(open(os.path.join(ROOT, "art", "character_manifest.csv"), encoding="utf-8"))}
    todo, made = image_jobs(sets, manifest, force)
    portraits = [j for j in todo if j[0] in ("portrait", "dyeportrait")]
    with ProcessPoolExecutor() as ex:
        list(ex.map(webp, [j for j in todo if j not in portraits], chunksize=4))
        list(ex.map(portrait, portraits))
    print(f"  {len(todo)} WebP written, {sum(len(v) for v in made.values()) - len(todo)} up to date ({time.time() - t1:.0f} s)")
    made["audio"] = []
    os.makedirs(os.path.join(M1, "audio"), exist_ok=True)
    for rel in sets["audio"]:
        out = os.path.join(M1, "audio", os.path.basename(rel))
        src = os.path.join(ROOT, rel)
        if force or not os.path.exists(out) or os.path.getmtime(out) < os.path.getmtime(src):
            shutil.copy2(src, out)
        made["audio"].append(out)
    print(f"  {len(made['audio'])} OGG files in assets/m1/audio/")
    subprocess.run([sys.executable, os.path.join(GAME, "tool", "gen_audio_lengths.py")], check=True)
    subprocess.run([sys.executable, os.path.join(GAME, "tool", "gen_version.py")], check=True)  # lib/app/version.g.dart
    keep = {os.path.normcase(p) for v in made.values() for p in v}
    stale = [p for p in glob.glob(os.path.join(M1, "**", "*.*"), recursive=True)
             if os.path.isfile(p) and os.path.normcase(p) not in keep]
    for p in stale:
        os.remove(p)
    if stale:
        print(f"  {len(stale)} stale files removed from assets/m1/")
    build_fonts()
    check_coverage(sets, manifest, made)
    pubspec(made)
    ok = report(made)
    print(f"Done in {time.time() - t0:.0f} s")
    if not ok:
        sys.exit(1)


def fonts_only():
    build_fonts()
    size = sum(os.path.getsize(os.path.join(FONTS, f)) for f in FONTS_M1) / MB
    print(f"Fonts {len(FONTS_M1)} files {size:.2f} MB / {BUDGET['fonts']:.1f} MB  {'OVER' if size > BUDGET['fonts'] else 'ok'}")
    if size > BUDGET["fonts"]:
        sys.exit(1)


if __name__ == "__main__":
    fonts_only() if "--fonts" in sys.argv else build_m1()
