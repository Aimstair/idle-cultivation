"""The calm pass (2026-10-25): an idle game should relax, so the sounds heard all the time get softer.
Run it last, after build_m0 / make_index / build_sfx / build_stingers.

  py tools/audio/build_calm.py

Two kinds of change, both writing over audio/sfx/ and audio/stingers/:
  * re-voiced: new, gentler sounds for the ones that ring most often (hero tap, plain hits, crits, kills,
    loot, level-up, meditation start). Lower registers, soft attacks, short tails, little reverb.
  * softened: the other combat / UI / stinger files keep their character but lose the edge: a low-pass,
    a 4-30 ms fade-in instead of a click, a shorter tail, and a little less level where they were loud.
The first run keeps the originals in audio/_orig/ (git-ignored like all WAVs) and every later run starts
from them, so the pass never compounds. audio/calm.html plays each sound before and after.
"""
import os, shutil
import numpy as np
from scipy.io import wavfile
from synth import *

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
A = os.path.join(ROOT, "audio")
ORIG = os.path.join(A, "_orig")
rng = np.random.default_rng(2510)
T = tvec

# id: (low-pass Hz, fade-in ms, max length s or None, level change dB)
SOFTEN = {
    # combat
    "atk_heavy": (2000, 20, .4, -2), "miss": (2500, 12, None, -2), "dodge": (3000, 10, None, -2),
    "hit_metal": (3200, 8, .42, -3), "hit_wood": (3200, 8, .34, -2), "hit_water": (3500, 8, .55, -2), "hit_fire": (3500, 10, .55, -2),
    "hit_earth": (900, 10, .4, -2),
    "cast_metal": (3200, 25, 1.0, -3), "cast_wood": (4000, 25, .85, -2), "cast_water": (4000, 25, .9, -2),
    "cast_fire": (4000, 25, .9, -2), "cast_earth": (2500, 25, 1.0, -2),
    "st_poison": (2500, 10, .5, -2), "st_burn": (3000, 20, .55, -4), "st_bleed": (3000, 10, .4, -2),
    "st_freeze": (4500, 10, .6, -3), "st_stun": (3500, 10, .7, -3),
    "shield_up": (5000, 30, None, -2), "shield_break": (4500, 8, None, -3), "heal": (6000, 30, None, -1),
    "swarm_death": (2500, 15, .5, -3), "boss_death": (2500, 20, 1.8, -3), "boss_phase2": (3000, 30, 2.2, -2),
    "boss_roar_beast": (3500, 40, 1.8, -3), "boss_roar_human": (3500, 40, 1.6, -3), "enemy_spawn": (2500, 30, .45, -4),
    # UI and progression
    "ui_back": (4500, 4, None, -1), "ui_open": (4500, 15, None, -1), "ui_close": (4500, 15, None, -1), "ui_tab": (5000, 4, None, -2),
    "ui_toggle": (4500, 4, None, -1), "ui_error": (2500, 6, None, -2), "ui_coin": (5000, 4, None, -2), "ui_jade": (6000, 6, .8, -1),
    "ui_purchase": (6000, 6, 1.2, -1), "ui_badge": (6000, 6, None, -2), "ui_equip": (5000, 8, None, -1),
    "ui_levelup_small": (6000, 6, None, -2), "prg_train_start": (3000, 8, None, -2), "prg_injury": (1500, 10, None, -1),
    "prg_qi_full": (6000, 30, None, -2), "prg_bt_flash": (6000, 10, None, -3), "prg_fail_crack": (5000, 6, None, -2),
    "loot_common": (4500, 6, .3, -4), "loot_immortal": (7000, 15, 2.0, -2), "chest_open": (6000, 10, None, -1),
    "prg_bt_charge": (4000, 30, None, -2), "prg_bt_release": (5000, 20, None, -2), "prg_rebirth_whoosh": (5000, 30, None, -2),
    # crafting, pets, fields and world: heard far more often since every action sounds (2026-10-25)
    "alc_success": (6000, 10, None, -2), "alc_fail": (3000, 10, None, -2), "alc_bubble": (3000, 30, 1.2, -3),
    "forge_hammer": (3500, 6, .6, -3), "forge_success": (6000, 10, 1.4, -2), "forge_fail": (3000, 8, None, -2),
    "mine_pick": (3500, 6, None, -3), "harvest": (5000, 8, None, -2), "pet_cute": (5000, 8, None, -3), "pet_evolve": (6000, 20, None, -2),
    "map_gong": (4000, 25, 3.0, -4), "map_seal_slam": (4000, 15, 2.5, -3), "trib_thunder_small": (4000, 20, None, -3),
    # stingers that come often
    "stg_unlock": (6500, 30, 3.6, -3), "stg_offline": (6500, 30, None, -2), "stg_boss_win": (7000, 20, None, -2),
    "stg_rare_drop": (7000, 20, None, -2), "stg_breakthrough": (8000, 20, None, -1), "stg_fail": (5000, 30, None, -2),
}

# per-category RMS (build_sfx.py), 3 dB lower: the re-voiced sounds sit under the old ones
TARGET = {"ui": -27, "prg": -22, "cmb": -22, "en": -21, "loot": -23}


def folder(name):
    return "stingers" if name.startswith("stg_") else "sfx"


def read(path):
    sr, x = wavfile.read(path)
    x = x.astype(np.float64) / 32768
    return x.T if x.ndim == 2 else x


def keep_original(name):
    src = os.path.join(A, folder(name), name + ".wav")
    dst = os.path.join(ORIG, name + ".wav")
    if not os.path.exists(dst):
        if not os.path.exists(src):
            return None
        os.makedirs(ORIG, exist_ok=True)
        shutil.copy2(src, dst)
    return dst


def fade_in(x, ms):
    n = min(x.shape[-1], max(1, int(ms / 1000 * SR)))
    x = x.copy()
    x[..., :n] *= smooth(np.linspace(0, 1, n))
    return x


def trim(x, dur, fade=0.12):
    n = int(dur * SR)
    if x.shape[-1] <= n:
        return x
    x = x[..., :n].copy()
    f = int(fade * SR)
    x[..., -f:] *= np.cos(np.linspace(0, np.pi / 2, f)) ** 2
    return x


def soften(name, lp_hz, att_ms, max_s, db):
    src = keep_original(name)
    if not src:
        return
    x = read(src)
    x = lp(x, lp_hz, order=4)
    x = fade_in(x, att_ms)
    if max_s:
        x = trim(x, max_s)
    x *= 10 ** (db / 20)
    write_wav(os.path.join(A, folder(name), name + ".wav"), x, normalise=False)
    print(f"  ~ {name:20s} lp {lp_hz} Hz, {att_ms} ms in, {db:+d} dB")


def mono(parts, dur, rev=None, lp_hz=None):
    b = Bus(dur)
    for sig, at, g in parts:
        b.add(sig, at, g, 0.0)
    x = b.x
    if rev:
        x = add_reverb(x, reverb_ir(rt60=rev[0], damp=3500, predelay=0.015), wet=rev[1])
    x = x.mean(axis=0)
    if lp_hz:
        x = lp(x, lp_hz, order=4)
    f = min(len(x), int(0.04 * SR))
    x[-f:] *= np.linspace(1, 0, f)
    return x


def save(name, x, cat, keep=True):
    if keep:  # a re-voiced sound keeps the file it replaces; an added one has none
        keep_original(name)
    x = hp(x, 40)
    x = loudness(x, TARGET[cat])
    write_wav(os.path.join(A, "sfx", name + ".wav"), x, normalise=False)
    print(f"  * {name:20s} {len(x) / SR:4.2f}s ({'re-voiced' if keep else 'added'})")


def soft_pluck(m, dur, bright=.35, tau=.6):
    return fade_in(pluck(midi(m), dur, bright=bright, tau=tau, pos=.22, noise=.04, rng=rng), 4)


def drop(f0, f1, dur, decay):
    """A water drop: a sine gliding down, round attack."""
    t = T(dur)
    f = f1 + (f0 - f1) * np.exp(-t / (dur * .25))
    return np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / decay) * smooth(t / .006)


def thump(dur, f0, f1, decay):
    return lp(drum_low(dur, f0, f1, decay, rng), 500) * smooth(T(dur) / .008)[:len(T(dur))]


# ------------------------------------------------------------------ re-voiced
print("Re-voiced")
# tap_qi (new): the hero tap, heard hundreds of times: a low, round water drop with a breath of air
save("tap_qi", mono([(drop(620, 430, .3, .07), 0, 1), (drop(930, 650, .2, .035), .004, .25),
                     (lp(noise_burst(.12, 300, 1500, att=.01, decay=.04, rng=rng), 1500), 0, .12)], .35, rev=(.7, .12), lp_hz=2500), "ui")
# ui_tap: a soft felt-wood tap, no click
tt = T(.12)
tap = np.sin(2 * np.pi * 520 * tt) * np.exp(-tt / .022) + .3 * np.sin(2 * np.pi * 1180 * tt) * np.exp(-tt / .01)
save("ui_tap", mono([(fade_in(tap, 3), 0, 1)], .14, lp_hz=3000), "ui")
# ui_claim: two soft guqin notes (A5 then E6) instead of a bright jade chime
save("ui_claim", mono([(soft_pluck(81, .9), 0, .8), (soft_pluck(88, .9, bright=.3), .09, .6)], 1.0, rev=(1.0, .15), lp_hz=5000), "ui")
# atk_light: a soft cloth swish
save("atk_light", mono([(noise_burst(.2, 400, 1800, att=.06, decay=.05, rng=rng, sweep=(900, 2200)), 0, 1)], .22, lp_hz=2200), "cmb")
# hit_crit: a muffled thump under a low bowl tone (the old one rang at 2.6 kHz)
save("hit_crit", mono([(thump(.3, 140, 70, .07), 0, .9), (noise_burst(.12, 300, 1600, att=.008, decay=.04, rng=rng), 0, .35),
                       (fade_in(modal(midi(67), .55, [1, 2.76], [1, .3], [.25, .1], beat=1.5, strike=0, rng=rng), 6), .01, .45)],
                      .6, rev=(.8, .12), lp_hz=3000), "cmb")
# enemy_death: a soft poof that settles, a single low glint instead of five high sparkles
save("enemy_death", mono([(lp(noise_burst(.4, 150, 1000, att=.03, decay=.1, rng=rng), 900), 0, .9),
                          (fade_in(bell(midi(79), .45, rng, bright=.25), 8), .08, .12)], .5, rev=(.8, .12), lp_hz=3000), "en")
# loot: gentle plucked chimes, pitched by rarity (no high shimmer)
save("loot_spirit", mono([(soft_pluck(76, .6), 0, .7), (soft_pluck(83, .6), .07, .5)], .7, rev=(.8, .15), lp_hz=4500), "loot")
save("loot_earth", mono([(soft_pluck(m, .9, bright=.4), j * .07, .6) for j, m in enumerate([76, 79, 83])] +
                        [(fade_in(bell(midi(88), .9, rng, bright=.25), 8), .2, .15)], 1.1, rev=(1.1, .18), lp_hz=5000), "loot")
save("loot_heaven", mono([(soft_pluck(m, 1.2, bright=.45, tau=.9), j * .08, .55) for j, m in enumerate([76, 79, 81, 84, 88])] +
                         [(fade_in(bell(midi(88), 1.2, rng, bright=.3), 10), .35, .25)], 1.5, rev=(1.4, .22), lp_hz=5500), "loot")
# prg_level: a short, unhurried guzheng run (5 notes, not 9, and no bell on top)
save("prg_level", mono([(soft_pluck(m, 1.0, bright=.45, tau=.8), j * .06, .5 + j * .04) for j, m in enumerate([62, 64, 67, 69, 74])],
                       1.2, rev=(1.2, .18), lp_hz=5000), "prg")
# prg_meditate_start: a lower singing bowl, struck softly, shorter
save("prg_meditate_start", mono([(fade_in(bowl(midi(55), 2.2, rng), 15), 0, 1)], 2.2, rev=(1.4, .15), lp_hz=3500), "prg")

# ------------------------------------------------------------------ added: every action, softly
# The user (2026-10-25): "there should be a sound effect on every action". These fill the gaps: plain hits
# on both sides (three variants each, rotated in the game so hundreds of hits don't tire the ear), screen
# and panel moves, unlocks, toasts, slider ticks. All low, round and short: wood, felt, breath, soft plucks.
print("Added")


def swish(dur, lo, hi, to, att=.03, decay=.04):
    return noise_burst(dur, lo, hi, att=att, decay=decay, rng=rng, sweep=to)


def knock(f, dur=.16, tau=.022):
    """A felt-covered wood knock: woodblock partials, short and round, no click."""
    t = T(dur)
    x = np.sin(2 * np.pi * f * t) * np.exp(-t / tau) + .25 * np.sin(2 * np.pi * f * 2.31 * t) * np.exp(-t / (tau * .5))
    return fade_in(x, 3)


# hero plain hits: a short cloth swish, then a muted wood-and-leather tap (the lunge lands at ~0.1 s)
for i, (sw, kf, th) in enumerate([((500, 1700), 430, 150), ((600, 1900), 390, 140), ((450, 1500), 470, 160)], 1):
    save(f"hero_hit_{i}", mono([(swish(.13, sw[0], sw[1], (sw[0] * 1.6, sw[1] * 1.3)), 0, .55),
                                (knock(kf, .2, .024), .085, .8), (thump(.22, th, th * .55, .05), .085, .5),
                                (lp(noise_burst(.08, 250, 1400, att=.004, decay=.02, rng=rng), 1400), .085, .25)],
                               .32, rev=(.5, .08), lp_hz=2800), "cmb", keep=False)
# enemy hits on the hero: lower and duller, a felt drum thud with a breath of cloth (no swish on top)
for i, (f0, kf) in enumerate([(135, 240), (120, 210), (150, 260)], 1):
    save(f"enemy_hit_{i}", mono([(lp(swish(.09, 250, 900, (200, 700)), 900), 0, .3),
                                 (thump(.3, f0, f0 * .45, .075), .05, 1), (knock(kf, .16, .02), .05, .6),
                                 (lp(noise_burst(.1, 120, 800, att=.005, decay=.03, rng=rng), 800), .05, .3)],
                                .36, rev=(.5, .06), lp_hz=1600), "cmb", keep=False)
# ui_confirm: a soft knock under two rising plucks (D5, A5): "done"
save("ui_confirm", mono([(knock(620, .14), 0, .5), (soft_pluck(74, .5, bright=.3), .01, .55), (soft_pluck(81, .55, bright=.3), .075, .5)],
                        .65, rev=(.8, .12), lp_hz=4200), "ui", keep=False)
# ui_page: a screen changes: one slow breath of paper and air
save("ui_page", mono([(swish(.34, 350, 1500, (700, 2400), att=.12, decay=.08), 0, 1)], .36, lp_hz=2400), "ui", keep=False)
# ui_appear: something appears (a panel, an icon, a tip): a rising breath and a far, small bell
save("ui_appear", mono([(swish(.3, 300, 1100, (800, 2300), att=.1, decay=.07), 0, .8),
                        (fade_in(bell(midi(88), .5, rng, bright=.2), 8), .12, .22)], .6, rev=(.9, .15), lp_hz=4000), "ui", keep=False)
# ui_unlock: a new icon or feature: three soft plucks up the pentatonic (G5 C6 E6) and a faint bell
save("ui_unlock", mono([(soft_pluck(m, .9, bright=.4, tau=.8), j * .07, .5 + j * .05) for j, m in enumerate([79, 84, 88])] +
                       [(fade_in(bell(midi(91), .8, rng, bright=.2), 10), .2, .14)], 1.1, rev=(1.2, .18), lp_hz=5000), "ui", keep=False)
# ui_tick: a slider step: the smallest wood tick
save("ui_tick", mono([(knock(1100, .05, .006), 0, 1)], .06, lp_hz=3200), "ui", keep=False)
# ui_stamp: a seal pressed on paper (toasts): a low felt thud, a paper press and a small wood knock
save("ui_stamp", mono([(thump(.26, 125, 70, .05), 0, .9), (lp(noise_burst(.1, 200, 1300, att=.004, decay=.025, rng=rng), 1300), 0, .4),
                       (knock(300, .12, .02), .005, .35)], .34, rev=(.5, .08), lp_hz=2000), "ui", keep=False)
# gain_arrive: a resource lands on its counter: one small jade tink
save("gain_arrive", mono([(fade_in(modal(midi(86), .35, [1, 2.4, 3.9], [1, .3, .1], [.12, .05, .03], beat=1, strike=0, rng=rng), 4), 0, .7),
                          (soft_pluck(86, .35, bright=.25, tau=.4), 0, .3)], .4, rev=(.6, .1), lp_hz=4500), "ui", keep=False)

ADDED = ["hero_hit_1", "hero_hit_2", "hero_hit_3", "enemy_hit_1", "enemy_hit_2", "enemy_hit_3", "ui_confirm", "ui_page", "ui_appear",
         "ui_unlock", "ui_tick", "ui_stamp", "gain_arrive"]

# ------------------------------------------------------------------ softened
print("Softened")
for name, args in SOFTEN.items():
    soften(name, *args)

# ------------------------------------------------------------------ before / after page
REVOICED = ["tap_qi", "ui_tap", "ui_claim", "atk_light", "hit_crit", "enemy_death", "loot_spirit", "loot_earth", "loot_heaven",
            "prg_level", "prg_meditate_start"]
# new stingers made since the calm pass (build_stingers.py), listed so the page has every new sound
NEW_STINGERS = ["stg_boss_intro"]
rows = []
for name in ADDED + NEW_STINGERS + REVOICED + list(SOFTEN):
    new = f"{folder(name)}/{name}.wav"
    old = f"_orig/{name}.wav" if os.path.exists(os.path.join(ORIG, name + ".wav")) else None
    kind = "added" if name in ADDED + NEW_STINGERS else "re-voiced" if name in REVOICED else "softened"
    before = f'<audio controls preload="none" src="{old}"></audio>' if old else '<span class="none">new sound</span>'
    rows.append(f'<tr><td><code>{name}</code><small>{kind}</small></td><td>{before}</td><td><audio controls preload="none" src="{new}"></audio></td></tr>')
html = f"""<!doctype html><html><head><meta charset="utf-8"><title>Calm pass · before / after</title>
<style>body{{font:14px system-ui;background:#1b120c;color:#eadbc4;margin:24px}}h1{{font-size:20px}}table{{border-collapse:collapse}}
td{{padding:6px 14px;border-bottom:1px solid #3a2a1e;vertical-align:middle}}code{{color:#f0c674}}small{{display:block;color:#9c8670}}
.none{{color:#9c8670}}audio{{height:32px}}</style></head><body>
<h1>Calm pass · before / after</h1><p>Each sound as it was (left) and after the calm pass (right). Built by tools/audio/build_calm.py. The "added" rows are the
sounds made for "every action, softly" (hero and enemy hits in three variants, screen and panel moves, unlocks, toasts, slider ticks).</p>
<table><tr><th>Sound</th><th>Before</th><th>After</th></tr>{''.join(rows)}</table></body></html>"""
open(os.path.join(A, "calm.html"), "w", encoding="utf-8").write(html)
print("done · listen: audio/calm.html")
