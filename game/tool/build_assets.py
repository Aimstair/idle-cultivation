"""Builds game/assets/ for the M0 prototype from the repo's art and audio (re-run after art changes).

  py game/tool/build_assets.py
"""
import os, shutil, subprocess, sys
from PIL import Image

GAME = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROOT = os.path.dirname(GAME)
IMG = os.path.join(GAME, "assets", "img")
AUD = os.path.join(GAME, "assets", "audio")
os.makedirs(IMG, exist_ok=True)
os.makedirs(AUD, exist_ok=True)

# 1. vector art -> PNG (headless Chrome keeps the blur filters)
if "--no-svg" not in sys.argv:
    subprocess.run([sys.executable, os.path.join(ROOT, "tools", "export_png.py"), os.path.join(GAME, "tool", "assets_m0.txt"), IMG], check=True)


# 2. painted characters: trim to the alpha box, scale to 2x their on-screen height
def sprite(src, name, height):
    im = Image.open(os.path.join(ROOT, src)).convert("RGBA")
    im = im.crop(im.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox())
    im = im.resize((round(height * im.width / im.height), height), Image.LANCZOS)
    im.save(os.path.join(IMG, name + ".png"), optimize=True)
    print(f"  {name}.png {im.size[0]}x{im.size[1]}")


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
