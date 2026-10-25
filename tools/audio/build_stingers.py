"""Builds the stingers (11-Audio.md §2) other than stg_breakthrough into audio/stingers/.

  py tools/audio/build_stingers.py
"""
import os
import numpy as np
from synth import *

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "audio", "stingers")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(2024)


def zp(m, dur=1.8, bright=0.72, tau=1.2):
    return pluck(midi(m), dur, bright=bright, tau=tau, pos=0.12, rng=rng)


def finish(name, bus, rt=2.6, wet=0.4, lp_hz=15000):
    x = add_reverb(bus.x, reverb_ir(rt60=rt, damp=4800), wet=wet)
    fo = int(0.25 * SR)
    x[:, -fo:] *= np.linspace(1, 0, fo)
    x = loudness(master(x, lp_hz=lp_hz), -17.0)
    p = os.path.join(OUT, name + ".wav")
    write_wav(p, x, normalise=False)
    print("  wrote", os.path.relpath(p, ROOT), f"{x.shape[-1] / SR:.1f}s")


def run(bus, notes, t0, step, gain, pan0=-0.4, pan_step=0.08, **kw):
    for j, m in enumerate(notes):
        bus.add(zp(m, **kw), t0 + j * step, gain + j * 0.02, pan0 + j * pan_step)


# Realm breakthrough fanfare (6-8 s): gong + taiko, choir swells, guzheng sweep, bells cascade, dizi flourish
b = Bus(8.0)
b.add(gong(78, 7.5, rng, rise=0.03), 0.0, 0.7, 0.0)
for at, g in ((0.0, 1.0), (0.45, 0.6), (0.9, 0.8)):
    b.add(taiko(1.8, 90, 38, 0.7, rng), at, g, 0.0)
run(b, [50, 54, 57, 62, 66, 69, 74, 78, 81, 86], 0.9, 0.05, 0.35)
for m in (62, 66, 69, 74):
    b.add(choir(midi(m), 6.2, rng, voices=5, att=1.2, rel=2.5), 1.2, 0.22, 0.0)
for j, m in enumerate([86, 90, 93, 98, 102]):
    b.add(bell(midi(m), 3.5, rng), 1.6 + j * 0.12, 0.28, -0.4 + j * 0.2)
for at, (m, d) in zip((2.2, 2.45, 2.7, 3.0), ((81, .25), (83, .25), (86, .3), (90, 2.8))):
    b.add(flute(midi(m), d + 0.1, "dizi", rng, swell=0.2), at, 0.42, 0.15)
b.add(noise_burst(5.0, 6000, 13000, att=1.0, decay=1.8, rng=rng), 1.0, 0.05, 0.0)
finish("stg_realm", b, rt=3.4, wet=0.45)

# Breakthrough failed / Qi deviation (2-3 s): falling guqin slide, uneasy bowl, muffled thud, sighing xiao
b = Bus(3.2)
b.add(drum_low(0.8, 70, 35, 0.3, rng), 0.0, 0.8, 0.0)
b.add(pluck(midi(57), 3.0, bright=0.3, tau=3.0, pos=0.2, glide=(0, 0, 0), rng=rng), 0.05, 0.5, -0.1)
fall = pluck(midi(50), 3.0, bright=0.3, tau=2.5, pos=0.2, glide=(4, 0.8, 0.2), rng=rng)
b.add(fall, 0.25, 0.6, -0.1)
b.add(modal(midi(62), 3.0, [1, 1.41, 2.83], [1, .7, .4], [2.0, 1.6, 1.0], beat=2.5, strike=0.1, rng=rng), 0.1, 0.25, 0.2)
b.add(flute(midi(69), 0.7, "xiao", rng, swell=0), 0.6, 0.3, 0.3)
b.add(flute(midi(66), 1.4, "xiao", rng, swell=-0.3), 1.25, 0.3, 0.3)
finish("stg_fail", b, rt=2.4, wet=0.35, lp_hz=9000)

# Boss defeated (3-4 s): three taiko hits + cymbal, triumphant dizi motif, gong
b = Bus(4.2)
for at in (0.0, 0.28, 0.56):
    b.add(taiko(1.4, 95, 40, 0.5, rng), at, 0.9, 0.0)
b.add(cymbal(2.5, rng, decay=0.9), 0.56, 0.5, -0.2)
b.add(gong(96, 4.0, rng), 0.56, 0.4, 0.0)
for at, (m, d) in zip((0.62, 0.82, 1.02, 1.3), ((74, .2), (76, .2), (81, .28), (86, 2.4))):
    b.add(flute(midi(m), d + 0.08, "dizi", rng, swell=0.2), at, 0.45, 0.15)
run(b, [62, 66, 69, 74, 78, 81, 86], 1.25, 0.04, 0.3)
for m in (62, 66, 69):
    b.add(pad([midi(m)], 3.0, att=0.3, rel=1.5, bright=0.6, rng=rng), 1.2, 0.35, 0.0)
finish("stg_boss_win", b, rt=2.6, wet=0.38)

# New land unlocked (4-5 s): seal slam, golden Qi rising, clouds part (wind), choir opens to a bright chord
b = Bus(5.2)
b.add(taiko(1.6, 80, 34, 0.6, rng), 0.0, 1.0, 0.0)
b.add(drum_low(1.0, 60, 30, 0.4, rng), 0.0, 0.8, 0.0)
b.add(noise_burst(0.5, 300, 3000, att=0.003, decay=0.12, rng=rng), 0.0, 0.5, 0.0)
run(b, [62, 64, 66, 69, 71, 74, 76, 78, 81, 83, 86], 0.8, 0.07, 0.3)
w = wind(2.4, rng, lo=300, hi=2500, gust=0.05) * smooth(tvec(2.4) / 1.0) * smooth((2.4 - tvec(2.4)) / 1.0)
b.add(w, 1.6, 0.25, 0.0)
for m in (62, 66, 69, 74):
    b.add(choir(midi(m), 3.4, rng, voices=5, att=1.0, rel=1.6), 1.8, 0.22, 0.0)
for j, m in enumerate([90, 93, 98]):
    b.add(bell(midi(m), 2.6, rng), 2.6 + j * 0.1, 0.3, -0.3 + j * 0.3)
finish("stg_unlock", b, rt=3.0, wet=0.42)

# Rare drop (2-3 s): bright hammered-dulcimer (yangqin) sparkle run, bells, shimmer
b = Bus(3.0)
for j, m in enumerate([86, 90, 93, 98, 93, 98, 102, 105]):
    b.add(pluck(midi(m), 1.4, bright=0.95, tau=0.7, pos=0.08, noise=0.25, rng=rng), j * 0.06, 0.32, -0.5 + (j % 4) * 0.33)
for j, m in enumerate([98, 102, 105]):
    b.add(bell(midi(m), 2.4, rng), 0.5 + j * 0.05, 0.3, -0.3 + j * 0.3)
b.add(noise_burst(2.2, 7000, 14000, att=0.15, decay=0.7, rng=rng), 0.2, 0.07, 0.0)
finish("stg_rare_drop", b, rt=2.2, wet=0.4, lp_hz=16000)

# Welcome back (3 s): chest lid creak, warm guzheng phrase, chime
b = Bus(3.4)
cr = noise_burst(0.35, 250, 1200, att=0.05, decay=0.12, rng=rng) * (0.6 + 0.4 * np.sin(2 * np.pi * 38 * tvec(0.35)))
b.add(cr, 0.0, 0.35, 0.0)
for at, m in zip((0.3, 0.55, 0.8, 1.05, 1.3), (62, 66, 69, 71, 74)):
    b.add(zp(m, 2.2, bright=0.6, tau=1.6), at, 0.5, -0.2)
b.add(bell(midi(86), 2.0, rng), 1.35, 0.3, 0.2)
b.add(pad([midi(62), midi(69)], 2.4, att=0.5, rel=1.2, bright=0.4, rng=rng), 0.4, 0.3, 0.0)
finish("stg_offline", b, rt=2.2, wet=0.35, lp_hz=12000)

# Rebirth (5-6 s): reverse swell, gong + big choir chord, rising wheel of sparkles
b = Bus(6.2)
rs = noise_burst(1.6, 2000, 12000, att=1.55, decay=0.05, rng=rng)
b.add(rs, 0.0, 0.25, 0.0)
b.add(gong(70, 5.5, rng, rise=0.04), 1.6, 0.75, 0.0)
b.add(taiko(2.0, 75, 32, 0.9, rng), 1.6, 0.9, 0.0)
for m in (50, 57, 62, 66, 69):
    b.add(choir(midi(m + 12 if m < 55 else m), 4.4, rng, voices=5, att=0.5, rel=2.0), 1.6, 0.2, 0.0)
for j in range(18):
    m = [74, 76, 78, 81, 83][j % 5] + 12 * (j // 5)
    b.add(pluck(midi(m), 1.2, bright=0.9, tau=0.8, pos=0.08, rng=rng), 1.8 + j * 0.09, 0.22 + j * 0.01, np.sin(j * 0.7) * 0.6)
finish("stg_rebirth", b, rt=3.6, wet=0.45)

# Tribulation passed (4-5 s): distant thunder fades, choir opens major, erhu rises, bells
b = Bus(5.2)
b.add(thunder(3.5, rng, crack=0, distance=0.8), 0.0, 0.45, 0.0)
for m in (62, 66, 69, 74):
    b.add(choir(midi(m), 4.2, rng, voices=5, att=0.8, rel=1.8), 0.6, 0.22, 0.0)
b.add(erhu(midi(69), 1.0, rng, glide=(-2, 0.3, 0.0)), 0.8, 0.4, 0.15)
b.add(erhu(midi(74), 2.8, rng, glide=(-2, 0.25, 0.0), swell=0.4), 1.75, 0.45, 0.15)
for j, m in enumerate([86, 90, 93]):
    b.add(bell(midi(m), 2.6, rng), 2.0 + j * 0.15, 0.3, -0.3 + j * 0.3)
finish("stg_trib_win", b, rt=3.2, wet=0.42)

# Tribulation failed (3 s): thunder crack, low choir falls minor, erhu slides down
b = Bus(3.4)
b.add(thunder(2.0, rng, crack=0.6, distance=0.0), 0.0, 0.3, 0.0)
for m in (50, 53, 57):
    c = choir(midi(m), 2.8, rng, voices=4, att=0.3, rel=1.2, vowel="o")
    b.add(c, 0.3, 0.32, 0.0)
b.add(erhu(midi(62), 2.2, rng, glide=(3, 1.4, 0.2), vib_cents=30, swell=-0.2), 0.5, 0.6, 0.1)
finish("stg_trib_lose", b, rt=2.6, wet=0.38, lp_hz=10000)

# Boss entrance (3.8 s, 2026-10-25): the battle dims to a low swell, war drums build (taiko hits closing in,
# small drums flamming between them), a breath of reversed air pulls in, and at 2.3 s a big taiko, gong and
# soft cymbal land with the boss's seal (ui/screens/boss_intro.dart); the gong rings out under the boss music.
b = Bus(3.8)
b.add(pad([midi(33), midi(40)], 3.7, att=2.0, rel=0.9, bright=0.3, rng=rng), 0.0, 0.55, 0.0)
for m in (45, 52):
    b.add(choir(midi(m), 3.0, rng, voices=4, att=1.6, rel=1.0, vowel="o"), 0.6, 0.16, 0.0)
hits = [0.0, 0.62, 1.12, 1.5, 1.78, 1.98, 2.12, 2.22]
for j, at in enumerate(hits):
    b.add(taiko(1.2, 88 + j * 2, 38, 0.45, rng), at, 0.55 + j * 0.045, (-0.25 if j % 2 else 0.25) * (1 - j / 10))
for j, at in enumerate([1.62, 1.88, 2.05, 2.17, 2.26]):
    b.add(drum_small(0.25, rng), at, 0.16 + j * 0.03, 0.35 if j % 2 else -0.35)
b.add(lp(noise_burst(0.9, 300, 4000, att=0.85, decay=0.05, rng=rng), 4000), 1.4, 0.22, 0.0)
b.add(taiko(2.2, 84, 30, 0.95, rng), 2.3, 1.0, 0.0)
b.add(drum_low(1.2, 70, 32, 0.5, rng), 2.3, 0.7, 0.0)
b.add(gong(66, 3.0, rng, rise=0.04), 2.3, 0.7, 0.0)
b.add(cymbal(1.5, rng, decay=0.6), 2.32, 0.18, 0.15)
finish("stg_boss_intro", b, rt=2.8, wet=0.36, lp_hz=8000)
