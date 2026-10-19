"""Builds the sound effects (11-Audio.md §4) not in the M0 set into audio/sfx/ (mono, 44.1 kHz, 16-bit).
Loudness is matched per category (UI quieter, big moments louder); the game sets final volumes.

  py tools/audio/build_sfx.py
"""
import os
import numpy as np
from synth import *

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "audio", "sfx")
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(777)
T = tvec
TARGET = {"ui": -24, "prg": -19, "cmb": -19, "st": -21, "cast": -19, "en": -18, "loot": -20, "craft": -21, "world": -16}


def mix(parts, dur, rev=None):
    b = Bus(dur)
    for p in parts:
        sig, at, g = p[:3]
        b.add(sig, at, g, 0.0)
    x = b.x
    if rev:
        x = add_reverb(x, reverb_ir(rt60=rev[0], damp=6000, predelay=0.01), wet=rev[1])
    x = x.mean(axis=0)
    fo = min(len(x), len(T(0.02)))
    x[-fo:] *= np.linspace(1, 0, fo)
    return x


def save(name, x, cat):
    x = hp(x, 35)
    x = loudness(x, TARGET[cat])
    write_wav(os.path.join(OUT, name + ".wav"), x, normalise=False)
    print(f"  {name:22s} {len(x) / SR:4.2f}s")


def tone(f, dur, decay, harm=(1,), att=0.002):
    t = T(dur)
    return sum(a * np.sin(2 * np.pi * f * (k + 1) * t) for k, a in enumerate(harm)) * np.exp(-t / decay) * np.clip(t / att, 0, 1)


def click(dur=0.01, lo=2000, hi=9000, decay=0.002):
    n = int(dur * SR)
    return bp(rng.standard_normal(n), lo, hi) * np.exp(-np.arange(n) / (decay * SR))


def whoosh(dur, lo, hi, sweep=None, att=None, decay=None):
    s = noise_burst(dur, lo, hi, att=att if att is not None else dur * 0.45, decay=decay or dur * 0.25, rng=rng, sweep=sweep)
    return s * smooth((dur - T(dur)[:len(s)]) / min(0.08, dur * 0.3))


def stone(f, dur=0.3):
    return modal(f, dur, [1, 1.9, 3.1, 4.6], [1, .6, .35, .2], [dur * .2, dur * .14, dur * .09, dur * .06], beat=12, strike=0.3, rng=rng)


def wood(f, dur=0.2):
    t = T(dur)
    return (np.sin(2 * np.pi * f * t) * np.exp(-t / (dur * .18)) + .5 * np.sin(2 * np.pi * f * 2.6 * t) * np.exp(-t / (dur * .08))
            + .3 * np.sin(2 * np.pi * f * 4.3 * t) * np.exp(-t / (dur * .04)))


def crackles(dur, rate, lo=1000, hi=7000, decay=None):
    n = int(dur * SR)
    imp = np.zeros(n)
    k = rng.poisson(rate * dur)
    imp[rng.integers(0, n, k)] = rng.uniform(-1, 1, k)
    s = bp(imp, lo, hi)
    if decay:
        s *= np.exp(-T(dur)[:n] / decay)
    return s / (np.max(np.abs(s)) + 1e-9)


def env_ad(n, att, dec):
    t = np.arange(n) / SR
    return smooth(t / att) * np.exp(-np.maximum(t - att, 0) / dec)


# ------------------------------------------------------------------ UI
print("UI")
save("ui_back", mix([(wood(820, .12), 0, .8), (click(.004, 3000, 9000), 0, .2)], .14), "ui")
scroll = whoosh(0.32, 1200, 5000, att=0.05, decay=0.15) * (0.6 + 0.4 * np.abs(np.sin(2 * np.pi * 26 * T(0.32))))
save("ui_open", mix([(scroll, 0, .8), (wood(300, .2), 0.27, .4)], .5), "ui")
save("ui_close", mix([(scroll[::-1], 0, .8), (wood(260, .2), 0.3, .5)], .5), "ui")
save("ui_tab", mix([(modal(2400, .18, [1, 2.3, 3.9], [1, .4, .2], [.05, .03, .015], beat=4, strike=0.05, rng=rng), 0, .8),
                    (wood(900, .1), 0, .3)], .2), "ui")
save("ui_toggle", mix([(wood(1300, .08), 0, .8), (click(.003, 3500, 9000), 0, .3), (wood(1500, .08), 0.045, .5)], .14), "ui")
save("ui_error", mix([(wood(210, .25), 0, 1), (wood(195, .25), 0.11, .8)], .4), "ui")
save("ui_coin", mix([(modal(f, .12, [1, 1.5, 2.6], [1, .6, .3], [.04, .03, .02], beat=8, strike=.05, rng=rng), i * .025, .6)
                     for i, f in enumerate([3200, 3700, 2900])], .16), "ui")
save("ui_jade", mix([(modal(1760, .8, [1, 2.76, 5.4], [1, .4, .15], [.45, .2, .1], beat=1.5, strike=.08, rng=rng), 0, .8),
                     (modal(2640, .6, [1, 2.76], [1, .3], [.3, .12], beat=2, strike=.05, rng=rng), .05, .4)], .9, rev=(1.0, .2)), "ui")
save("ui_purchase", mix([(modal(f, .2, [1, 1.5, 2.4], [1, .5, .3], [.06, .04, .03], beat=8, strike=.05, rng=rng), i * .045, .5)
                         for i, f in enumerate([2600, 3100, 2800, 3400])] + [(bell(midi(86), 1.2, rng, bright=.6), .2, .5)], 1.4, rev=(1.2, .2)), "ui")
save("ui_badge", mix([(bell(midi(96), .5, rng, bright=.5), 0, 1)], .55), "ui")
cloth = whoosh(0.22, 600, 3500, att=0.06, decay=0.08) * (0.5 + np.abs(lp(rng.standard_normal(len(T(.22))), 40)) * 6)
save("ui_equip", mix([(cloth, 0, .6), (modal(2900, .25, [1, 1.7, 2.9], [1, .5, .3], [.08, .05, .03], beat=6, strike=.2, rng=rng), .16, .7)], .45), "ui")
save("ui_levelup_small", mix([(pluck(midi(m), .9, bright=.7, tau=.6, pos=.12, rng=rng), j * .05, .6) for j, m in enumerate([74, 78, 81, 86])], 1.0, rev=(1.0, .2)), "ui")

# ------------------------------------------------------------------ progression
print("Progression")
save("prg_qi_full", mix([(whoosh(1.2, 3000, 10000, att=0.6, decay=0.35), 0, .3)] +
                        [(bell(midi(m), 1.2, rng, bright=.4), .35 + j * .07, .25) for j, m in enumerate([86, 93, 98])], 1.5, rev=(1.6, .35)), "prg")
ch = T(1.0)
charge = bp(rng.standard_normal(len(ch)), 300, 2500) * (0.3 + 0.7 * smooth(ch / 1.0))
charge += 0.4 * np.sin(2 * np.pi * np.cumsum(180 + 260 * ch) / SR) * smooth(ch / 0.3)
fi = len(T(0.03))
charge[:fi] *= np.linspace(0, 1, fi)
charge[-fi:] *= np.linspace(1, 0, fi)
save("prg_bt_charge", charge / (np.max(np.abs(charge)) + 1e-9), "prg")
save("prg_bt_flash", mix([(whoosh(.25, 4000, 12000, att=.005, decay=.08), 0, .6)] +
                         [(modal(f, .9, [1, 2.76, 5.4], [1, .5, .25], [.4, .2, .1], beat=3, strike=.05, rng=rng), 0, .35) for f in (2093, 2637, 3136)], 1.0, rev=(1.4, .3)), "prg")
save("prg_bt_release", mix([(taiko(2.2, 70, 30, 0.9, rng), 0, 1), (bowl(midi(38), 3.0, rng), 0, .6),
                            (whoosh(2.2, 5000, 12000, att=.1, decay=.8), .05, .12)], 2.6, rev=(2.4, .35)), "prg")
glass = crackles(0.15, 400, 2500, 9000, decay=0.04)
save("prg_fail_crack", mix([(glass, 0, .7), (modal(3400, .3, [1, 1.37, 2.2], [1, .7, .4], [.08, .06, .04], beat=40, strike=.4, rng=rng), 0, .4),
                            (drum_low(.5, 80, 40, .15, rng), .03, .8)], .6), "prg")
hb = lambda: lp(drum_low(.3, 60, 38, .07, rng), 300)
save("prg_injury", mix([(hb(), 0, 1), (hb(), .2, .7)], .55), "prg")
save("prg_meditate_start", mix([(bowl(midi(62), 3.0, rng), 0, 1)], 3.0, rev=(2.0, .25)), "prg")
save("prg_train_start", mix([(wood(170, .35), 0, 1), (wood(260, .2), 0, .5), (click(.01, 800, 4000, .003), 0, .4)], .4), "prg")
rev_sw = whoosh(1.0, 1500, 9000, att=0.95, decay=0.04)
save("prg_rebirth_whoosh", mix([(rev_sw, 0, .7)] + [(bell(midi(m), 2.0, rng), .98, .4) for m in (74, 81, 86)] + [(gong(110, 2.0, rng), .98, .3)], 3.0, rev=(2.4, .35)), "prg")

# ------------------------------------------------------------------ combat basics
print("Combat")
save("atk_light", mix([(whoosh(.18, 900, 3000, sweep=(2000, 6000), att=.08, decay=.04), 0, 1)], .22), "cmb")
save("atk_heavy", mix([(whoosh(.38, 250, 1200, sweep=(600, 2500), att=.2, decay=.08), 0, 1), (lp(rng.standard_normal(len(T(.38))), 200) * env_ad(len(T(.38)), .18, .08), 0, .3)], .42), "cmb")
save("hit_crit", mix([(click(.015, 1500, 9000, .004), 0, 1), (drum_low(.3, 150, 70, .08, rng), 0, .8),
                      (modal(2600, .7, [1, 1.63, 2.51, 3.3], [1, .7, .5, .3], [.35, .25, .15, .1], beat=6, strike=0, rng=rng), .01, .7)], .8, rev=(1.0, .2)), "cmb")
save("miss", mix([(whoosh(.22, 600, 2200, sweep=(300, 1200), att=.06, decay=.06), 0, 1)], .25), "cmb")
dodge = whoosh(.2, 1500, 6000, att=.03, decay=.06) * (0.5 + np.abs(lp(rng.standard_normal(len(T(.2))), 50)) * 5)
save("dodge", mix([(dodge, 0, 1)], .24), "cmb")

# ------------------------------------------------------------------ defence and status
print("Status")
hum = tone(330, 1.0, 10, harm=(1, .5, .25, .12)) * smooth(T(1.0) / .15) * smooth((1.0 - T(1.0)) / .3)
hum *= 1 + 0.2 * np.sin(2 * np.pi * 7 * T(1.0))
save("shield_up", mix([(hum, 0, .6), (whoosh(.5, 2500, 9000, att=.1, decay=.2), 0, .3), (bell(midi(88), 1.0, rng, bright=.4), .05, .3)], 1.1, rev=(1.4, .3)), "st")
save("shield_break", mix([(crackles(.4, 600, 2000, 10000, decay=.12), 0, .9)] +
                         [(modal(rng.uniform(2500, 6000), .4, [1, 1.5], [1, .5], [.12, .06], beat=20, strike=.2, rng=rng), rng.uniform(0, .12), .25) for _ in range(6)], .6, rev=(1.0, .2)), "st")
save("heal", mix([(pad([midi(74), midi(78), midi(81)], 1.4, att=.35, rel=.8, bright=.5, rng=rng), 0, .6)] +
                 [(bell(midi(m), 1.3, rng, bright=.4), .1 + j * .12, .25) for j, m in enumerate([86, 90, 93])], 1.6, rev=(1.6, .35)), "st")
save("st_burn", mix([(hp(rng.standard_normal(len(T(.7))), 2500) * env_ad(len(T(.7)), .05, .3), 0, .5), (crackles(.7, 40, decay=.4), 0, .5)], .75), "st")
save("st_poison", mix([(chirp(rng.uniform(250, 400), rng.uniform(500, 800), .06), i * .11, .7) for i in range(4)] +
                      [(lp(rng.standard_normal(len(T(.6))), 600) * env_ad(len(T(.6)), .02, .25), 0, .2)], .65), "st")
save("st_freeze", mix([(crackles(.55, 300, 3000, 10000, decay=.25), 0, .8)] +
                      [(modal(rng.uniform(3000, 6000), .5, [1, 2.3], [1, .4], [.2, .1], beat=0, strike=.1, rng=rng), rng.uniform(0, .3), .25) for _ in range(5)], .7, rev=(1.0, .25)), "st")
st = T(1.0)
ring = (np.sin(2 * np.pi * 2200 * st) + np.sin(2 * np.pi * 2290 * st)) * np.exp(-st / .45) * (0.7 + 0.3 * np.sin(2 * np.pi * 9 * st))
save("st_stun", mix([(ring, 0, .6), (drum_low(.2, 180, 100, .05, rng), 0, .5)], 1.0), "st")
save("st_bleed", mix([(whoosh(.12, 1500, 5000, att=.03, decay=.04), 0, .7), (lp(rng.standard_normal(len(T(.3))), 1500) * env_ad(len(T(.3)), .01, .08), .05, .4)] +
                     [(chirp(600, 300, .04), .12 + i * .07, .2) for i in range(3)], .45), "st")

# ------------------------------------------------------------------ casts (one per element)
print("Casts")
save("cast_metal", mix([(whoosh(.35, 2000, 7000, att=.25, decay=.05), 0, .5),
                        (modal(1800, 1.0, [1, 1.63, 2.51, 3.3], [1, .6, .4, .2], [.6, .4, .25, .15], beat=3, strike=.1, rng=rng), .3, .6),
                        (modal(2400, .8, [1, 1.63, 2.51], [1, .5, .3], [.5, .3, .2], beat=3, strike=.05, rng=rng), .4, .4)], 1.4, rev=(1.4, .3)), "cast")
save("cast_wood", mix([(whoosh(.7, 800, 4000, att=.4, decay=.15) * (0.5 + np.abs(lp(rng.standard_normal(len(T(.7))), 25)) * 6), 0, .6),
                       (lp(np.sin(2 * np.pi * np.cumsum(140 + 60 * np.sin(2 * np.pi * 3 * T(.6))) / SR) * env_ad(len(T(.6)), .15, .2), 900), .1, .5)], .9, rev=(1.2, .25)), "cast")
save("cast_water", mix([(whoosh(.8, 200, 1500, sweep=(500, 3000), att=.45, decay=.2), 0, .8)] +
                       [(chirp(rng.uniform(400, 900), rng.uniform(900, 1600), .04), rng.uniform(.3, .7), .2) for _ in range(6)], 1.0, rev=(1.4, .3)), "cast")
save("cast_fire", mix([(whoosh(.8, 200, 2500, att=.55, decay=.15), 0, .9), (crackles(.8, 60, decay=.5), .2, .3), (drum_low(.6, 70, 40, .2, rng), .55, .5)], 1.0, rev=(1.0, .2)), "cast")
save("cast_earth", mix([(lp(rng.standard_normal(len(T(1.0))), 180) * env_ad(len(T(1.0)), .6, .2), 0, 1),
                        (crackles(1.0, 30, 300, 2500, decay=.6), .2, .3), (drum_low(.6, 60, 32, .25, rng), .62, .7)], 1.2), "cast")

# ------------------------------------------------------------------ enemies
print("Enemies")
poof = lambda: lp(noise_burst(.3, 200, 1500, att=.015, decay=.07, rng=rng), 1200)
save("swarm_death", mix([(poof(), i * .09, .7) for i in range(3)] + [(bell(rng.uniform(2500, 5000), .4, rng, bright=.4), rng.uniform(.05, .3), .1) for _ in range(4)], .7, rev=(1.0, .2)), "en")


def roar(dur, f0, fpeak, formants, rough=35, growl=0.5):
    t = T(dur)
    f = f0 + (fpeak - f0) * np.sin(np.pi * np.clip(t / dur, 0, 1)) ** 0.8
    ph = 2 * np.pi * np.cumsum(f) / SR
    K = 30
    ks = np.arange(1, K + 1)
    s = np.zeros(len(t))
    for k in ks:
        fk = f * k
        w = sum(g * np.exp(-0.5 * ((fk - fc) / bw) ** 2) for fc, bw, g in formants) + 0.05
        s += w / k ** 0.5 * np.sin(k * ph)
    s *= 1 + growl * np.sin(2 * np.pi * rough * t)
    s += 0.1 * bp(rng.standard_normal(len(t)), 300, 3000)
    return s * smooth(t / 0.08) * smooth((dur - t) / 0.4)


save("boss_roar_beast", mix([(roar(1.6, 70, 130, [(400, 150, 1), (900, 250, .6), (2200, 400, .25)], rough=32, growl=.7), 0, 1)], 2.0, rev=(1.8, .3)), "en")
save("boss_roar_human", mix([(roar(1.3, 160, 230, [(800, 120, 1), (1150, 140, .6), (2900, 260, .25)], rough=0, growl=0), 0, .9)], 1.8, rev=(1.6, .3)), "en")
save("boss_phase2", mix([(whoosh(1.4, 80, 900, att=1.0, decay=.3), 0, .8),
                         (np.sin(2 * np.pi * np.cumsum(50 + 60 * smooth(T(1.6) / 1.4)) / SR) * smooth(T(1.6) / 1.2) * smooth((1.6 - T(1.6)) / .3), 0, .7),
                         (taiko(1.4, 80, 34, .6, rng), 1.35, .8)], 2.6, rev=(2.0, .3)), "en")
save("boss_death", mix([(taiko(1.8, 75, 30, .8, rng), 0, 1), (crackles(1.6, 60, 200, 3000, decay=.6), .1, .6),
                        (lp(rng.standard_normal(len(T(1.6))), 400) * env_ad(len(T(1.6)), .05, .5), .05, .6)], 2.2, rev=(2.0, .3)), "en")
save("enemy_spawn", mix([(whoosh(.45, 300, 2500, sweep=(1000, 5000), att=.3, decay=.08), 0, 1)], .5), "en")

# ------------------------------------------------------------------ loot
print("Loot")
save("loot_spirit", mix([(modal(f, .4, [1, 1.5, 2.4], [1, .5, .3], [.15, .1, .06], beat=4, strike=.05, rng=rng), i * .06, .7)
                         for i, f in enumerate([2900, 3500])] + [(bell(midi(91), .7, rng, bright=.4), .08, .25)], .8), "loot")
save("loot_earth", mix([(bell(midi(m), 1.0, rng, bright=.6), j * .06, .5) for j, m in enumerate([86, 90, 93])], 1.2, rev=(1.2, .25)), "loot")
save("loot_immortal", mix([(choir(midi(m), 2.0, rng, voices=4, att=.25, rel=1.0), 0.1, .3) for m in (74, 78, 81)] +
                          [(bell(midi(m), 2.0, rng), j * .08, .35) for j, m in enumerate([93, 98, 102, 105])] +
                          [(whoosh(1.8, 6000, 13000, att=.3, decay=.6), .1, .15)], 2.4, rev=(2.4, .4)), "loot")
lid = whoosh(.45, 250, 1200, att=.1, decay=.15) * (0.6 + 0.4 * np.sin(2 * np.pi * 34 * T(.45)))
save("chest_open", mix([(lid, 0, .8), (wood(220, .2), .4, .6)] + [(bell(midi(m), 1.2, rng, bright=.5), .45 + j * .06, .3) for j, m in enumerate([86, 90, 93])], 1.6, rev=(1.2, .25)), "loot")

# ------------------------------------------------------------------ crafting & life skills
print("Crafting")
bub_len = 2.0
bub = Bus(bub_len + 0.3, loop=bub_len)
for _ in range(26):
    bub.add(chirp(rng.uniform(120, 260), rng.uniform(260, 520), rng.uniform(.04, .09)), rng.uniform(0, bub_len), rng.uniform(.3, .8), 0)
boil = lp(rng.standard_normal(int((bub_len + 0.3) * SR)), 500) * 0.15
bub.add(boil, 0, 1, 0)
alc = loop_wrap(bub.x, bub_len).mean(axis=0)
save("alc_bubble", alc, "craft")
save("alc_success", mix([(lp(noise_burst(.4, 200, 2000, att=.02, decay=.12, rng=rng), 2500), 0, .7)] + [(bell(midi(m), 1.1, rng, bright=.6), .1 + j * .05, .4) for j, m in enumerate([86, 93])], 1.3, rev=(1.2, .25)), "craft")
fizz = hp(rng.standard_normal(len(T(.8))), 3000) * env_ad(len(T(.8)), .05, .3) * (0.5 + 0.5 * np.abs(np.sin(2 * np.pi * 15 * T(.8))))
save("alc_fail", mix([(lp(noise_burst(.4, 100, 900, att=.02, decay=.12, rng=rng), 700), 0, .8), (fizz, .1, .3)], .9), "craft")
anvil = lambda f=1250: modal(f, 1.0, [1, 2.71, 5.12, 7.9], [1, .6, .35, .2], [.5, .3, .18, .1], beat=2, strike=.5, rng=rng)
save("forge_hammer", mix([(anvil(), 0, .8), (drum_low(.2, 200, 120, .04, rng), 0, .5)], 1.0), "craft")
save("forge_success", mix([(anvil(1320), 0, .8), (anvil(1320), .35, .6)] + [(whoosh(1.2, 6000, 12000, att=.3, decay=.4), .4, .12)] +
                          [(bell(midi(m), 1.2, rng, bright=.5), .45 + j * .06, .3) for j, m in enumerate([88, 93])], 1.8, rev=(1.4, .3)), "craft")
save("forge_fail", mix([(modal(700, .4, [1, 2.2, 3.4], [1, .6, .3], [.08, .05, .03], beat=20, strike=.4, rng=rng), 0, .9), (drum_low(.3, 120, 70, .06, rng), 0, .6)], .45), "craft")
save("mine_pick", mix([(stone(2300, .3), 0, .8), (crackles(.3, 120, 1500, 7000, decay=.08), .005, .4), (drum_low(.15, 160, 100, .03, rng), 0, .4)], .35), "craft")
save("wood_chop", mix([(wood(190, .3), 0, 1), (click(.02, 1500, 7000, .004), 0, .5), (crackles(.2, 80, 800, 4000, decay=.06), .01, .3)], .35), "craft")
save("fish_cast", mix([(whoosh(.3, 1500, 6000, sweep=(800, 3000), att=.08, decay=.06), 0, .8), (chirp(380, 180, .08, harm=(1, .3)), .5, .7),
                       (noise_burst(.25, 400, 2500, att=.005, decay=.06, rng=rng), .5, .4)], .85), "craft")
save("fish_reel", mix([(click(.006, 2500, 8000, .0015), .025 * i + .0004 * i * i * 0, .6) for i in range(24)], .7), "craft")
save("harvest", mix([(whoosh(.35, 2500, 8000, att=.12, decay=.1) * (0.5 + np.abs(lp(rng.standard_normal(len(T(.35))), 35)) * 6), 0, .7),
                     (chirp(300, 700, .05, harm=(1, .3)), .3, .6), (wood(600, .12), .3, .3)], .55), "craft")
siz = hp(rng.standard_normal(len(T(1.5))), 2500) * (0.7 + 0.3 * np.abs(lp(rng.standard_normal(len(T(1.5))), 8)) * 12)
save("cook_sizzle", mix([(siz * env_ad(len(siz), .03, 2.0), 0, .5), (crackles(1.5, 50), 0, .4)], 1.5), "craft")

# ------------------------------------------------------------------ world & special
print("World")
save("map_seal_slam", mix([(taiko(1.6, 75, 32, .6, rng), 0, 1), (drum_low(.8, 60, 30, .3, rng), 0, .8),
                           (noise_burst(.5, 300, 4000, att=.003, decay=.12, rng=rng), 0, .6), (gong(98, 3.5, rng), .02, .5)], 3.5, rev=(2.2, .3)), "world")
save("map_gong", mix([(gong(105, 5.0, rng, rise=0.025), 0, 1)], 5.0, rev=(2.4, .3)), "world")
save("trib_thunder_small", mix([(thunder(2.0, rng, crack=1.0, distance=0.2), 0, 1)], 2.0), "world")
save("trib_thunder_big", mix([(thunder(5.0, rng, crack=1.4, distance=0.0), 0, 1), (taiko(2.0, 60, 28, 1.0, rng), 0, .6)], 5.0, rev=(2.4, .25)), "world")
save("pet_cute", mix([(chirp(1800, 2600, .08, harm=(1, .25)), 0, .8), (chirp(2200, 3000, .1, harm=(1, .25)), .12, .7)], .3), "world")
save("pet_evolve", mix([(whoosh(1.6, 3000, 11000, att=1.2, decay=.3), 0, .2)] +
                       [(pluck(midi(m), 1.2, bright=.85, tau=.8, pos=.1, rng=rng), .1 + j * .1, .3) for j, m in enumerate([74, 78, 81, 86, 90, 93, 98])] +
                       [(bell(midi(98), 2.0, rng), 0.9, .4)], 2.6, rev=(2.0, .35)), "world")
print("done:", len([f for f in os.listdir(OUT) if f.endswith('.wav')]), "files in", os.path.relpath(OUT, ROOT))
