"""Builds the M0 audio set (11-Audio.md §8) into audio/m0/.

  py tools/audio/build_m0.py            all files
  py tools/audio/build_m0.py hub sfx    only some groups (hub, battle, stinger, sfx)
"""
import os, sys
import numpy as np
from synth import *

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "audio", "m0")
os.makedirs(OUT, exist_ok=True)


def save(name, x, mono=False):
    p = os.path.join(OUT, name + ".wav")
    write_wav(p, x, mono=mono)
    print("  wrote", os.path.relpath(p, ROOT), f"{x.shape[-1] / SR:.2f}s")


# =================================================================== mus_hub_day
# Serene meditation, D gong-mode pentatonic (D E F# A B), 60 bpm, 40 bars = 160 s seamless loop.
# Five 8-bar sections over a 4-chord cycle (2 bars each): D · Bm · G(maj7 colour) · A(sus2).
def hub_day():
    rng = np.random.default_rng(11)
    beat = 1.0
    bars = 40
    L = bars * 4 * beat
    bus = {k: Bus(L + 9, loop=L) for k in ("pad", "zheng", "qin", "xiao", "bowl", "fan")}

    pads = [[50, 57, 62, 66], [47, 54, 62, 66], [43, 50, 59, 66], [45, 52, 59, 64]]
    pools = [[50, 57, 62, 64, 66, 69, 74], [47, 54, 59, 62, 66, 71, 74],
             [52, 59, 62, 64, 66, 71, 76], [45, 52, 57, 59, 64, 69, 71]]
    for c in range(bars // 2):
        ch = c % 4
        t0 = c * 8 * beat
        for side, pan in ((0, -0.6), (1, 0.6)):
            p = pad([midi(m) for m in pads[ch]], 10.5, att=2.6, rel=2.6, bright=0.35, rng=np.random.default_rng(c * 7 + side))
            bus["pad"].add(p, t0 - 1.2, 0.34, pan)

    # guzheng arpeggios: sparse in sections 1 and 5, flowing in 2 and 4, thin in 3
    pats = {
        "flow": [(0, 0), (0.5, 2), (1, 4), (2, 3), (3, 5), (4, 4), (5, 2), (6, 3), (7, 1)],
        "sparse": [(0, 0), (1, 3), (1.5, 4), (3, 5), (4.5, 3), (6, 2)],
        "thin": [(0, 1), (3, 4), (5.5, 3)],
    }
    sec_pat = ["sparse", "flow", "thin", "flow", "sparse"]
    for c in range(bars // 2):
        ch, sec = c % 4, c // 4
        t0 = c * 8 * beat
        pool = pools[ch]
        pat = pats[sec_pat[sec]]
        for i, (b, idx) in enumerate(pat):
            m = pool[min(idx, len(pool) - 1)]
            vel = (0.9 if i == 0 else 0.62) * rng.uniform(0.85, 1.1)
            vib = (16, 5.8, 0.3) if rng.random() < 0.3 else None
            s = pluck(midi(m), 3.2, bright=0.62, tau=2.1, pos=0.13, vib=vib, rng=rng)
            bus["zheng"].add(s, t0 + b * beat + rng.uniform(-0.012, 0.012), vel, -0.25)
        if c % 4 == 0 and sec in (1, 3):  # gliss into the section
            for j, m in enumerate([62, 64, 66, 69, 71, 74, 76, 78, 81]):
                s = pluck(midi(m), 2.0, bright=0.7, tau=1.4, pos=0.12, rng=rng)
                bus["zheng"].add(s, t0 - 0.36 + j * 0.04, 0.35 + j * 0.03, -0.2 + j * 0.05)

    # guqin: low melody with slides in section 3; harmonics (fanyin) in sections 1 and 5
    qin = [(57, 4, (-2, 0.35, 0.05)), (54, 2, None), (52, 2, None), (50, 6, (0.0, 0, 0)), (52, 2, None),
           (54, 3, None), (57, 1, None), (59, 4, (-2, 0.4, 0.5)), (57, 4, None), (50, 4, (-0.6, 0.25, 1.2))]
    t = 16 * 4 * beat
    for m, b, gl in qin:
        g = gl if gl and gl[0] else None
        s = pluck(midi(m), b * beat + 2.5, bright=0.32, tau=4.2, pos=0.2, glide=g, vib=(10, 4.5, 0.6), noise=0.2, rng=rng)
        bus["qin"].add(s, t, 0.85, 0.08)
        t += b * beat
    for sec_start in (0, 128):
        for k, (m, b) in enumerate([(74, 2), (81, 6), (78, 4), (74, 4), (69, 8)]):
            s = modal(midi(m), 4.5, [1, 2], [1, .12], [2.6, 1.1], beat=0.15, strike=0.04, rng=rng)
            bus["fan"].add(s, sec_start + 4 + sum(x[1] for x in [(74, 2), (81, 6), (78, 4), (74, 4), (69, 8)][:k]) * beat, 0.5, -0.1)

    # xiao: phrase A in section 2, answers in 3, phrase B in 4
    A = [(69, 3), (71, 1), (69, 2), (66, 2), (64, 3), (62, 1), (64, 4), (66, 2), (69, 2), (71, 3), (74, 1), (71, 2), (69, 2), (66, 4)]
    ans = [(None, 8), (66, 4), (64, 4), (None, 8), (69, 3), (66, 1), (64, 4)]
    B = [(74, 2), (76, 1), (74, 1), (71, 4), (71, 2), (69, 1), (71, 1), (74, 4), (78, 3), (76, 1), (74, 2), (71, 2), (69, 3), (71, 1), (69, 4)]

    def play_xiao(phrase, start, gain):
        t = start
        for i, (m, b) in enumerate(phrase):
            if m is not None:
                d = b * beat
                if b >= 3 and rng.random() < 0.5:  # grace note from a step above
                    g = flute(midi(m + 2), 0.16, "xiao", rng, swell=0)
                    bus["xiao"].add(g, t - 0.1, gain * 0.7, 0.3)
                s = flute(midi(m), d + 0.12, "xiao", rng)
                bus["xiao"].add(s, t + rng.uniform(-0.01, 0.02), gain, 0.3)
            t += b * beat

    play_xiao(A, 32, 0.42)
    play_xiao(ans, 64, 0.36)
    play_xiao(B, 96, 0.42)

    for at, m in ((0, 62), (64, 57), (128, 62)):
        bus["bowl"].add(bowl(midi(m), 12, rng), at, 0.28, 0.0)

    bus["qin"].x = bus["qin"].x + 0.35 * bp(bus["qin"].x, 140, 600)
    bus["qin"].filt(lp, 3800)
    bus["zheng"].filt(lp, 7500)
    bus["xiao"].filt(lp, 7000)
    mix = sum(b.x for b in bus.values())
    mix = add_reverb(mix, reverb_ir(rt60=3.6, damp=3000), wet=0.38)
    mix = loop_wrap(mix, L)
    save("mus_hub_day", master(mix, lp_hz=11000, loop=True))


# =================================================================== mus_battle
# Light martial adventure, E yu-mode pentatonic (E G A B D), 110 bpm, 56 bars ≈ 122 s seamless loop.
def battle():
    rng = np.random.default_rng(23)
    beat = 60 / 110
    bars = 56
    L = bars * 4 * beat
    bus = {k: Bus(L + 5, loop=L) for k in ("drum", "pipa", "bass", "dizi", "zheng", "pad")}
    chords = [[40, 47, 52, 55, 59, 64], [38, 45, 50, 54, 57, 62], [36, 43, 48, 52, 55, 60], [38, 45, 50, 54, 57, 62]]
    roots = [40, 38, 36, 38]

    sections = ["intro", "A", "B", "break", "A", "B", "outro"]
    for bar in range(bars):
        sec = sections[bar // 8]
        ch = (bar // 2) % 4
        t0 = bar * 4 * beat
        pool = chords[ch]
        full = sec in ("A", "B", "outro")
        # bass (ruan-like low pluck)
        for b, off in ((0, 0), (1.5, 0), (2, 7), (3.5, 0)) if sec != "break" else ((0, 0), (2, 7)):
            s = pluck(midi(roots[ch] + off - 12 + 12), 1.0, bright=0.4, tau=0.6, pos=0.2, rng=rng)
            bus["bass"].add(s, t0 + b * beat, 0.7, 0.0)
        # pipa ostinato, 3-3-2 accents
        if sec != "break":
            seq = [2, 4, 3, 2, 4, 3, 5, 4]
            for e in range(8):
                acc = e in (0, 3, 6)
                m = pool[seq[e]]
                s = pluck(midi(m), 0.6, bright=0.88, tau=0.32, pos=0.09, noise=0.25, rng=rng)
                bus["pipa"].add(s, t0 + e * beat / 2 + rng.uniform(-0.006, 0.006), (0.75 if acc else 0.45) * rng.uniform(.9, 1.1), -0.3)
        # drums
        lows = (0, 1.5, 2, 3) if full else (0, 2)
        if sec == "break":
            lows = (0,)
        for b in lows:
            bus["drum"].add(drum_low(rng=rng), t0 + b * beat, 0.9 if b == 0 else 0.6, 0.0)
        if sec != "break":
            for b in (1, 3):
                bus["drum"].add(drum_small(rng=rng), t0 + b * beat, 0.55, 0.1)
            if full:
                for e in range(8):
                    if e % 2 == 1 and rng.random() < 0.8:
                        bus["drum"].add(woodblock(rng=rng), t0 + e * beat / 2, 0.22, 0.35)
        if bar % 8 == 0:
            bus["drum"].add(cymbal(rng=rng), t0, 0.35, -0.15)
        # guzheng arps in the break and glisses into sections
        if sec == "break":
            for e, idx in enumerate([0, 2, 3, 4, 5, 4, 3, 2]):
                s = pluck(midi(pool[idx] + 12), 1.6, bright=0.65, tau=1.0, pos=0.12, rng=rng)
                bus["zheng"].add(s, t0 + e * beat / 2, 0.42, 0.25)
        if bar % 8 == 7:
            for j, m in enumerate([64, 67, 69, 71, 74, 76, 79, 81, 83]):
                s = pluck(midi(m), 1.2, bright=0.75, tau=0.8, pos=0.12, rng=rng)
                bus["zheng"].add(s, t0 + 4 * beat - 0.36 + j * 0.04, 0.3 + j * 0.025, 0.2)
        # pad bed (soft strings)
        if bar % 2 == 0:
            p = pad([midi(m) for m in pool[1:4]], 2 * 4 * beat + 1.0, att=0.4, rel=0.8, bright=0.45, rng=rng)
            bus["pad"].add(p, t0, 0.18, 0.0)

    A = [(83, 1.5), (81, .5), (79, 1), (76, 1), (79, 2), (81, 2), (83, 3), (86, 1), (83, 2), (81, 2),
         (79, 1.5), (81, .5), (79, 1), (76, 1), (74, 2), (76, 2), (79, 2), (81, 1), (79, 1), (76, 4)]
    B = [(88, 2), (86, 1), (83, 1), (86, 2), (88, 2), (86, 3), (83, 1), (81, 4),
         (79, 1), (81, 1), (83, 2), (86, 2), (83, 2), (81, 2), (79, 2), (76, 4)]

    def play(phr, bar0, gain):
        t = bar0 * 4 * beat
        for m, b in phr:
            s = flute(midi(m), b * beat + 0.05, "dizi", rng, swell=0.1)
            bus["dizi"].add(s, t, gain, 0.2)
            t += b * beat

    play(A, 8, 0.36); play(B, 16, 0.36); play(A, 32, 0.38); play(B, 40, 0.38)

    bus["dizi"].filt(lp, 9000)
    bus["bass"].filt(lp, 1800)
    mix = sum(b.x for b in bus.values())
    mix = add_reverb(mix, reverb_ir(rt60=1.9, damp=4500, seed=3), wet=0.22)
    mix = loop_wrap(mix, L)
    save("mus_battle", master(mix, lp_hz=15000, loop=True))


# =================================================================== stinger
def stinger():
    rng = np.random.default_rng(5)
    bus = Bus(3.4)
    for j, m in enumerate([62, 64, 66, 69, 71, 74, 76, 78, 81, 83, 86]):
        bus.add(pluck(midi(m), 1.6, bright=0.75, tau=1.0, pos=0.12, rng=rng), j * 0.028, 0.32 + j * 0.03, -0.4 + j * 0.08)
    for m, pan in ((86, -0.3), (90, 0.3), (93, 0.0)):
        bus.add(bell(midi(m), 2.6, rng), 0.32, 0.38, pan)
    bus.add(bowl(midi(50), 3.2, rng), 0.3, 0.5, 0.0)
    bus.add(pad([midi(m) for m in (62, 69, 76)], 2.9, att=0.25, rel=1.6, bright=0.6, rng=rng), 0.28, 0.5, 0.0)
    bus.add(noise_burst(2.4, 6000, 13000, att=0.25, decay=0.8, rng=rng), 0.3, 0.06, 0.0)
    mix = add_reverb(bus.x, reverb_ir(rt60=2.6, damp=5000), wet=0.42)
    save("stg_breakthrough", master(mix, lp_hz=16000))


# =================================================================== sfx (mono)
def mono_mix(parts, dur, rev=None):
    b = Bus(dur)
    for sig, at, g in parts:
        b.add(sig, at, g, 0.0)
    x = b.x
    if rev:
        x = add_reverb(x, reverb_ir(rt60=rev[0], damp=6000, predelay=0.01), wet=rev[1])
    x = x.mean(axis=0)
    fo = int(0.02 * SR)
    x[-fo:] *= np.linspace(1, 0, fo)
    return x


def sfx():
    rng = np.random.default_rng(99)
    t = tvec

    # ui_tap: soft wooden tap
    tt = t(0.12)
    tap = (np.sin(2 * np.pi * 640 * tt) * np.exp(-tt / 0.02) + .5 * np.sin(2 * np.pi * 1450 * tt) * np.exp(-tt / 0.011)
           + .25 * np.sin(2 * np.pi * 2650 * tt) * np.exp(-tt / 0.006))
    tap[:130] += 0.3 * lp(rng.standard_normal(130), 4000) * np.exp(-np.arange(130) / 30)
    save("ui_tap", mono_mix([(tap, 0, 1)], 0.14), mono=True)

    # ui_claim: bright jade chime (E6 then B6)
    save("ui_claim", mono_mix([(bell(midi(88), 1.1, rng), 0, .8), (bell(midi(95), 1.0, rng), 0.07, .7),
                               (noise_burst(0.6, 7000, 13000, att=.05, decay=.2, rng=rng), 0.05, .05)], 1.2, rev=(1.2, .25)), mono=True)

    # prg_level: rising guzheng glissando
    parts = [(pluck(midi(m), 1.3, bright=0.72, tau=1.0, pos=0.12, rng=rng), j * 0.035, .5 + j * .05)
             for j, m in enumerate([62, 64, 66, 69, 71, 74, 76, 78, 81])]
    parts.append((bell(midi(86), 1.0, rng, bright=.6), 0.3, .35))
    save("prg_level", mono_mix(parts, 1.4, rev=(1.4, .25)), mono=True)

    # hit_metal: sword slice with ring
    ring = modal(2100, 0.55, [1, 1.63, 2.51, 3.3], [1, .6, .4, .2], [.22, .16, .1, .07], beat=8, strike=0, rng=rng)
    swish = noise_burst(0.09, 1500, 4000, att=0.03, decay=0.03, rng=rng, sweep=(4000, 9500))
    save("hit_metal", mono_mix([(swish, 0, .7), (ring, 0.05, .55), (drum_low(.15, 170, 95, .05, rng), .05, .35)], 0.62), mono=True)

    # hit_wood: leafy whip snap
    snap = hp(rng.standard_normal(300), 2000) * np.exp(-np.arange(300) / 60)
    rust = noise_burst(0.28, 2500, 8000, att=0.01, decay=0.08, rng=rng)
    rust *= 0.5 + np.abs(lp(rng.standard_normal(len(rust)), 45)) * 8
    save("hit_wood", mono_mix([(snap, 0, .9), (rust, 0.01, .35), (woodblock(420, .14), 0.005, .55)], 0.38), mono=True)

    # hit_water: heavy splash
    drops = []
    for _ in range(7):
        d = t(0.05)
        f = 500 + 900 * smooth(d / 0.025) * rng.uniform(.7, 1.3)
        drops.append((np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-d / 0.02), rng.uniform(0.04, 0.3), rng.uniform(.12, .25)))
    save("hit_water", mono_mix([(drum_low(.45, 95, 45, .12, rng), 0, .8),
                                (noise_burst(.55, 500, 3000, att=.004, decay=.12, rng=rng, sweep=(200, 1200)), 0, .6)] + drops, 0.7), mono=True)

    # hit_fire: flame burst whoosh with crackle
    cr = np.zeros(int(0.6 * SR))
    for _ in range(40):
        i = int(rng.uniform(0.02, 0.5) * SR)
        cr[i] += rng.uniform(-1, 1)
    cr = bp(cr, 1000, 6000) * np.exp(-tvec(0.6) / 0.2)
    save("hit_fire", mono_mix([(noise_burst(.65, 300, 1800, att=.03, decay=.17, rng=rng), 0, .7),
                               (cr / (np.max(np.abs(cr)) + 1e-9), 0.02, .35), (drum_low(.4, 85, 40, .14, rng), 0, .55)], 0.7), mono=True)

    # hit_earth: heavy rock thud with gravel
    gr = np.zeros(int(0.45 * SR))
    for _ in range(30):
        i = int(rng.uniform(0.01, 0.35) * SR)
        gr[i] += rng.uniform(-1, 1)
    gr = lp(gr, 2500) * np.exp(-tvec(0.45) / 0.15)
    save("hit_earth", mono_mix([(drum_low(.6, 78, 38, .2, rng), 0, 1),
                                (noise_burst(.4, 80, 900, att=.002, decay=.09, rng=rng), 0, .6),
                                (gr / (np.max(np.abs(gr)) + 1e-9), 0.02, .3)], 0.7), mono=True)

    # enemy_death: soft poof with sparkle
    sp = [(bell(rng.uniform(2500, 5000), 0.5, rng, bright=.4), rng.uniform(.05, .25), .12) for _ in range(5)]
    save("enemy_death", mono_mix([(lp(noise_burst(.45, 200, 1500, att=.02, decay=.1, rng=rng), 1200), 0, .8)] + sp, 0.7, rev=(1.0, .2)), mono=True)

    # loot_common: small clink
    clk = lambda f: modal(f, 0.3, [1, 1.5, 2.4], [1, .5, .3], [.08, .05, .03], beat=6, strike=.05, rng=rng)
    save("loot_common", mono_mix([(clk(2600), 0, .8), (clk(3100), 0.06, .6)], 0.38), mono=True)

    # loot_heaven: sparkling pentatonic chime with shimmer
    parts = [(bell(midi(m), 1.6, rng), j * 0.07, .45) for j, m in enumerate([83, 86, 88, 93, 95])]
    parts.append((noise_burst(1.4, 6000, 12000, att=.2, decay=.5, rng=rng), 0.1, .1))
    save("loot_heaven", mono_mix(parts, 2.0, rev=(2.0, .4)), mono=True)


if __name__ == "__main__":
    want = set(sys.argv[1:]) or {"hub", "battle", "stinger", "sfx"}
    print("Building M0 audio ->", os.path.relpath(OUT, ROOT))
    if "sfx" in want: sfx()
    if "stinger" in want: stinger()
    if "hub" in want: hub_day()
    if "battle" in want: battle()
