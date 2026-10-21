"""Builds game/assets/ from the repo's art and audio (re-run after art changes).

  py game/tool/build_assets.py                     M0 prototype: PNG + WAV into assets/img/ and assets/audio/
  py game/tool/build_assets.py --m1 [--force]      M1 (M1-PLAN §7): WebP + OGG into assets/m1/, the Ma Shan Zheng
                                                   subset into assets/fonts/, a size report against the §7.2 budget
                                                   (exit 1 above it) and game/tool/pubspec_m1.yaml
  --no-svg skips the SVG export, --no-audio skips the OGG encode (both skip up-to-date files anyway).
"""
import csv, glob, os, re, shutil, subprocess, sys, tempfile, time
from concurrent.futures import ProcessPoolExecutor
from PIL import Image

GAME = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(GAME)
IMG = os.path.join(GAME, "assets", "img")
AUD = os.path.join(GAME, "assets", "audio")
M1 = os.path.join(GAME, "assets", "m1")
PNG = os.path.join(GAME, "assets", "art")          # tools/export/export.js output (1x, 2.0x/, 3.0x/)
FONTS = os.path.join(GAME, "assets", "fonts")
MB = 1e6
BUDGET = {"ui": 12, "bg": 15, "char": 10, "audio": 25, "fonts": 1.5}   # MB, M1-PLAN §7.2
ENGINE, TOTAL = 20, 85
QUALITY = {"ui": 90, "bg": 80, "char": 85}
HEIGHT = {"Swift": 190, "Brute": 240, "Swarm": 180, "Caster": 200, "Tank": 220, "Boss": 380, "Mini-boss": 300}
M1_BOARDS = ["F0[1-8]", "F1[0-8]", "F2[1-3]", "F3[0-4]", "F4[0-3]", "F4[5-7]", "F5[0-3]", "F57", "F6[0134679]", "F7[01]"]
HANZI_SAFETY = ("开脉凝气气海筑基金丹元婴化神破虚大乘大飞升凡人凡界仙界 凡体铜皮铁骨银髓玉肌金身金刚仙体炼体 金木水火土雷冰风毒 "
                "一二三四五六七八九十百千万零 突破天劫轮回闭关走火入魔内伤解锁秘境通关首通战法击败胜败宝阁灵石丹药剑刀功"
                "道心魂天地人魔妖兽龙凤福寿运层级境关门山林湖峰洞府宗派修炼采矿锻造工匠试任务设置目录")
FONT_TEXT = ["design/screens/*.dc.html", "game/lib/**/*.dart", "game/lib/**/*.arb", "content/00-Registry.md",
             "content/01-Realms.md", "content/14-UI-Tutorial.md"]
FONT_SRC, FONT_OUT = "MaShanZheng-Regular.ttf", "MaShanZheng-M1.ttf"
FONTS_M1 = ["Baloo2-Bold.ttf", "Baloo2-ExtraBold.ttf", "Nunito-Bold.ttf", "Nunito-ExtraBold.ttf", FONT_OUT]


# ---------- M0 ----------

def sprite(src, name, height):
    im = Image.open(os.path.join(ROOT, src)).convert("RGBA")
    im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox())
    im = im.resize((round(height * im.width / im.height), height), Image.LANCZOS)
    im.save(os.path.join(IMG, name + ".png"), optimize=True)
    print(f"  {name}.png {im.size[0]}x{im.size[1]}")


def build_m0():
    os.makedirs(IMG, exist_ok=True)
    os.makedirs(AUD, exist_ok=True)
    # 1. vector art -> PNG (headless Chrome keeps the blur filters)
    if "--no-svg" not in sys.argv:
        subprocess.run([sys.executable, os.path.join(ROOT, "tools", "export_png.py"), os.path.join(GAME, "tool", "assets_m0.txt"), IMG], check=True)
    # 2. painted characters: trim to the alpha box, scale to 2x their on-screen height
    H = "art/masters/hero_official/"
    sprite(H + "m_battle_cutout.png", "hero_m_battle", 340)
    sprite(H + "m_meditate_cutout.png", "hero_m_meditate", 640)
    sprite(H + "m_stand_cutout.png", "hero_m_stand", 520)
    # untrimmed stand for the portrait crop (the boards place a 150x225 image at -46,-14 in a 58x56 window)
    _p = Image.open(os.path.join(ROOT, H + "m_stand_cutout.png")).convert("RGBA").resize((300, 450), Image.LANCZOS)
    _p.save(os.path.join(IMG, "hero_m_portrait.png"), optimize=True)
    sprite(H + "f_battle_cutout.png", "hero_f_battle", 340)
    sprite(H + "f_meditate_cutout.png", "hero_f_meditate", 640)
    M = "art/monsters/"
    for src, name, h in [("B1.png", "mon_bamboo_snake", 190), ("m01_boar.png", "mon_wild_boar", 240), ("m01_rats.png", "mon_bamboo_rats", 180),
                         ("m01_mistfox.png", "mon_mist_fox", 190), ("B4.png", "mon_viper_king", 380),
                         ("m05_guardian.png", "mon_standin_tank", 220)]:
        sprite(M + src, name, h)
    # 3. audio
    A = os.path.join(ROOT, "audio")
    music = ["mus_hub_day", "mus_battle"]
    sfx = ["ui_tap", "ui_claim", "ui_error", "ui_equip", "prg_level", "prg_bt_flash", "prg_fail_crack", "prg_meditate_start", "prg_train_start",
           "hit_wood", "hit_earth", "hit_metal", "hit_water", "hit_crit", "atk_light", "miss", "enemy_death", "swarm_death", "enemy_spawn",
           "loot_common", "loot_spirit", "loot_earth", "loot_heaven", "st_poison", "cast_wood", "cast_metal", "boss_roar_beast", "boss_death",
           "boss_phase2", "map_seal_slam", "chest_open", "prg_injury", "shield_up"]
    stingers = ["stg_breakthrough", "stg_realm", "stg_fail", "stg_boss_win", "stg_offline", "stg_unlock"]
    for n in music:
        shutil.copy(os.path.join(A, "music", n + ".wav"), os.path.join(AUD, n + ".wav"))
    for n in sfx:
        shutil.copy(os.path.join(A, "sfx", n + ".wav"), os.path.join(AUD, n + ".wav"))
    for n in stingers:
        shutil.copy(os.path.join(A, "stingers", n + ".wav"), os.path.join(AUD, n + ".wav"))
    print(len(music) + len(sfx) + len(stingers), "audio files copied")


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
    if kind == "char":
        im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox())
        if height:
            im = im.resize((round(height * im.width / im.height), height), Image.LANCZOS)
    if im.getchannel("A").getextrema()[0] == 255:
        im = im.convert("RGB")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    im.save(out, "WEBP", quality=QUALITY["char" if kind == "portrait" else kind], method=6)
    return out


def char_name(rel):
    stem = os.path.splitext(os.path.basename(rel))[0]
    return "hero_" + stem[:-len("_cutout")] if "/hero_official/" in rel else stem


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
        if h is None:
            arch = manifest.get(name, {}).get("archetype")
            if arch not in HEIGHT:
                print(f"  ! {name}: no height and no manifest archetype, kept at source size")
            h = HEIGHT.get(arch)
        jobs.append(("char", os.path.join(ROOT, rel), os.path.join(M1, "chars", name + ".webp"), h))
        if re.search(r"/[mf]_stand_cutout\.png$", rel):
            jobs.append(("portrait", os.path.join(ROOT, rel), os.path.join(M1, "chars", name.replace("_stand", "_portrait") + ".webp"), None))
    todo = []
    for j in jobs:
        made["char" if j[0] == "portrait" else j[0]].append(j[2])
        if not os.path.exists(j[1]):
            print(f"  ! missing source {os.path.relpath(j[1], ROOT)}")
            made["char" if j[0] == "portrait" else j[0]].remove(j[2])
        elif force or not os.path.exists(j[2]) or os.path.getmtime(j[2]) < os.path.getmtime(j[1]):
            todo.append(j)
    return todo, made


def portrait(src, out):
    # untrimmed stand for the portrait crop (the boards place a 150x225 image in a 58x56 window)
    im = Image.open(src).convert("RGBA").resize((300, 450), Image.LANCZOS)
    im.save(out, "WEBP", quality=QUALITY["char"], method=6)


def hanzi():
    pat = re.compile(r"[　-〿㐀-鿿豈-﫿＀-￯]")
    found = set()
    for g in FONT_TEXT:
        for f in glob.glob(os.path.join(ROOT, g), recursive=True):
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


def check_coverage(sets, manifest, made):
    names = {os.path.splitext(os.path.basename(p))[0] for p in made["char"]}
    missing = [i for i, r in manifest.items() if r["milestone"] == "M1" and i not in names]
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
    lines = ["# Generated by game/tool/build_assets.py --m1: the pubspec.yaml `flutter:` entries for the M1 asset set.",
             "# UI/icon/VFX images have only 2.0x/ and 3.0x/ variants, so each needs its own main entry (Flutter",
             "# resolves variants per listed file; a directory entry would not see them).", "flutter:", "  assets:"]
    for d in sorted({os.path.dirname(rel(p)) + "/" for k in ("bg", "char", "audio") for p in made[k]}):
        lines.append(f"    - {d}")
    for p in sorted({rel(p).replace("/2.0x/", "/").replace("/3.0x/", "/") for p in made["ui"]}):
        lines.append(f"    - {p}")
    lines += ["  fonts:", "    - family: Baloo2", "      fonts:", "        - asset: assets/fonts/Baloo2-Bold.ttf", "          weight: 700",
              "        - asset: assets/fonts/Baloo2-ExtraBold.ttf", "          weight: 800", "    - family: Nunito", "      fonts:",
              "        - asset: assets/fonts/Nunito-Bold.ttf", "          weight: 700", "        - asset: assets/fonts/Nunito-ExtraBold.ttf",
              "          weight: 800", "    - family: MaShanZheng", "      fonts:", f"        - asset: assets/fonts/{FONT_OUT}"]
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
    portraits = [j for j in todo if j[0] == "portrait"]
    with ProcessPoolExecutor() as ex:
        list(ex.map(webp, [j for j in todo if j[0] != "portrait"], chunksize=8))
    for j in portraits:
        portrait(j[1], j[2])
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
    keep = {os.path.normcase(p) for v in made.values() for p in v}
    stale = [p for p in glob.glob(os.path.join(M1, "**", "*.*"), recursive=True)
             if os.path.isfile(p) and os.path.normcase(p) not in keep]
    for p in stale:
        os.remove(p)
    if stale:
        print(f"  {len(stale)} stale files removed from assets/m1/")
    subset_font()
    check_coverage(sets, manifest, made)
    pubspec(made)
    ok = report(made)
    print(f"Done in {time.time() - t0:.0f} s")
    if not ok:
        sys.exit(1)


if __name__ == "__main__":
    build_m1() if "--m1" in sys.argv else build_m0()
