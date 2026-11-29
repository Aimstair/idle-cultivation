"""Builds the music loops (11-Audio.md §2) other than the M0 pair into audio/music/.

  py tools/audio/build_music.py                 all tracks
  py tools/audio/build_music.py night boss      some tracks (night, title, map, boss, dungeon, trib, bt)
"""
import os, sys
import numpy as np
from synth import *

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "audio", "music")
os.makedirs(OUT, exist_ok=True)


def save(name, x):
    p = os.path.join(OUT, name + ".wav")
    write_wav(p, x)
    print("  wrote", os.path.relpath(p, ROOT), f"{x.shape[-1] / SR:.1f}s")


class Song:
    def __init__(self, bpm, bars, tail=8, seed=1):
        self.beat = 60 / bpm
        self.bars = bars
        self.L = bars * 4 * self.beat
        self.tail = tail
        self.rng = np.random.default_rng(seed)
        self.buses = {}

    def bus(self, name):
        if name not in self.buses:
            self.buses[name] = Bus(self.L + self.tail, loop=self.L)
        return self.buses[name]

    def at(self, bar, beat=0.0):
        return (bar * 4 + beat) * self.beat

    def phrase(self, bus, notes, bar0, make, gain, pan=0.0, legato=0.08):
        """notes: (midi or None, beats[, extra kwargs for make])"""
        t = self.at(bar0)
        for n in notes:
            m, b = n[0], n[1]
            kw = n[2] if len(n) > 2 else {}
            if m is not None:
                s = make(midi(m), b * self.beat + legato, **kw)
                self.bus(bus).add(s, t + self.rng.uniform(-0.008, 0.012), gain, pan)
            t += b * self.beat

    def mix(self, rt60=3.0, wet=0.3, damp=3500, lp_hz=14000, eq=None):
        for name, fn in (eq or {}).items():
            if name in self.buses:
                self.buses[name].x = fn(self.buses[name].x)
        x = sum(b.x for b in self.buses.values())
        x = add_reverb(x, reverb_ir(rt60=rt60, damp=damp), wet=wet)
        x = loop_wrap(x, self.L)
        return master(x, lp_hz=lp_hz, loop=True)


def zheng(rng, bright=0.65, tau=1.8):
    return lambda f, d, **k: pluck(f, max(d, 1.2) + tau * 0.6, bright=bright, tau=tau, pos=0.13, rng=rng, **k)


def gliss(song, bus, notes, t_end, gain=0.35, pan=0.0, step=0.04):
    for j, m in enumerate(notes):
        s = pluck(midi(m), 1.6, bright=0.72, tau=1.1, pos=0.12, rng=song.rng)
        song.bus(bus).add(s, t_end - len(notes) * step + j * step, gain + j * 0.02, pan)


def pads(song, voicings, bars_per, gain, bright=0.4, pan_w=0.6, att=1.5):
    for c in range(song.bars // bars_per):
        v = voicings[c % len(voicings)]
        d = bars_per * 4 * song.beat
        for side, pan in ((0, -pan_w), (1, pan_w)):
            p = pad([midi(m) for m in v], d + 2.4, att=att, rel=att, bright=bright,
                    rng=np.random.default_rng(c * 13 + side))
            song.bus("pad").add(p, song.at(c * bars_per) - 1.2, gain, pan)


def arps(song, pools, bars_per, pattern, gain, bus="zheng", octave=0, pan=-0.25, bars=None, bright=0.65):
    for c in range(song.bars // bars_per):
        bar = c * bars_per
        if bars and bar not in bars:
            continue
        pool = pools[c % len(pools)]
        for i, (b, idx) in enumerate(pattern):
            m = pool[min(idx, len(pool) - 1)] + octave
            vib = (15, 5.8, 0.3) if song.rng.random() < 0.25 else None
            s = pluck(midi(m), 2.6, bright=bright, tau=1.8, pos=0.13, vib=vib, rng=song.rng)
            song.bus(bus).add(s, song.at(bar, b) + song.rng.uniform(-0.01, 0.01),
                              gain * (1.15 if i == 0 else 0.85) * song.rng.uniform(.88, 1.08), pan)


# =================================================================== night (A yu-mode: A C D E G), 55 bpm
def night():
    s = Song(55, 36, tail=12, seed=31)
    pads(s, [[45, 52, 57, 64], [43, 50, 57, 62], [41, 48, 57, 64], [43, 50, 55, 62]], 4, 0.30, bright=0.3, att=3.5)
    for bar, m in ((0, 57), (8, 64), (16, 62), (24, 57), (32, 64)):
        s.bus("bowl").add(bowl(midi(m), 14, s.rng), s.at(bar), 0.32, s.rng.uniform(-0.2, 0.2))
    harm = [69, 72, 74, 76, 79, 81]
    for bar in range(36):
        if s.rng.random() < 0.7:
            m = harm[s.rng.integers(len(harm))]
            sig = modal(midi(m), 5, [1, 2], [1, .12], [3.0, 1.2], beat=0.15, strike=0.04, rng=s.rng)
            s.bus("fan").add(sig, s.at(bar, s.rng.choice([0, 1.5, 2, 3])), 0.42, s.rng.uniform(-0.5, 0.5))
    xiao = lambda f, d: flute(f, d, "xiao", s.rng, swell=0.1)
    N1 = [(64, 4), (67, 2), (64, 2), (62, 6), (60, 2), (57, 8), (None, 8)]
    N2 = [(69, 3), (67, 1), (64, 4), (62, 2), (64, 2), (67, 4), (64, 8), (57, 8)]
    s.phrase("xiao", N1, 8, xiao, 0.34, 0.35)
    s.phrase("xiao", N2, 24, xiao, 0.34, 0.35)
    for bar, m, g in ((0, 45, (-2, 0.4, 0.4)), (16, 52, (-2, 0.5, 0.6)), (28, 50, None)):
        sig = pluck(midi(m), 6, bright=0.3, tau=4.5, pos=0.2, glide=g, vib=(10, 4.5, 0.8), noise=0.2, rng=s.rng)
        s.bus("qin").add(sig, s.at(bar, 2), 0.7, 0.05)
    x = s.mix(rt60=5.0, wet=0.5, damp=2600, lp_hz=9000,
              eq={"xiao": lambda x: lp(x, 4200), "qin": lambda x: lp(x, 3200)})
    save("mus_hub_night", x)


# =================================================================== title (D gong-mode), 96 bpm, 48 bars
THEME = [(74, 1), (76, 1), (78, 2), (81, 3), (78, 1), (76, 2), (74, 2), (71, 4), (69, 1), (71, 1), (74, 2), (76, 2), (78, 2), (76, 6), (None, 2),
         (74, 1), (76, 1), (78, 2), (81, 2), (83, 2), (86, 3), (83, 1), (81, 4), (78, 2), (81, 1), (78, 1), (76, 2), (74, 2), (74, 8)]


def title():
    s = Song(96, 48, tail=8, seed=41)
    pools = [[50, 57, 62, 64, 66, 69, 74], [47, 54, 59, 62, 66, 71, 74], [52, 59, 62, 64, 66, 71, 76], [45, 52, 57, 59, 64, 69, 71]]
    pads(s, [[50, 57, 62, 66], [47, 54, 62, 66], [43, 50, 59, 66], [45, 52, 59, 64]], 2, 0.30, bright=0.45)
    flow = [(0, 0), (0.5, 2), (1, 4), (1.5, 3), (2, 5), (3, 4), (4, 2), (4.5, 3), (5, 5), (6, 4), (7, 2)]
    arps(s, pools, 2, flow, 0.42)
    dizi = lambda f, d: flute(f, d, "dizi", s.rng, swell=0.12)
    s.phrase("dizi", THEME, 4, dizi, 0.42, 0.2)
    ER = [(69, 2), (71, 2), (74, 4), (71, 2), (69, 2), (66, 4), (64, 2), (66, 2), (69, 3), (71, 1), (69, 8)]
    s.phrase("erhu", ER, 20, lambda f, d: erhu(f, d, s.rng), 0.40, -0.15)
    s.phrase("dizi", THEME, 28, dizi, 0.46, 0.2)
    holds = [66, 62, 59, 64] * 2
    for i, m in enumerate(holds):
        s.phrase("erhu", [(m - 12 + 12, 8, {"glide": (-2, 0.3, 0.05)})], 28 + i * 2, lambda f, d, **k: erhu(f, d, s.rng, vib_cents=25, **k), 0.22, -0.3)
    for i, v in enumerate([[62, 66, 69], [59, 62, 66], [59, 62, 66], [57, 61, 64]] * 2):
        for m in v:
            s.bus("choir").add(choir(midi(m), 2 * 4 * s.beat + 1.5, s.rng, voices=4), s.at(28 + i * 2) - 0.3, 0.16, 0.0)
    for bar in range(28, 44):
        s.bus("drum").add(taiko(rng=s.rng), s.at(bar), 0.55, 0.0)
        s.bus("drum").add(drum_small(rng=s.rng), s.at(bar, 2), 0.25, 0.1)
    gliss(s, "zheng", [62, 64, 66, 69, 71, 74, 76, 78, 81], s.at(4), 0.3)
    gliss(s, "zheng", [62, 64, 66, 69, 71, 74, 76, 78, 81, 83, 86], s.at(28), 0.32)
    s.bus("bowl").add(gong(98, 7, s.rng, rise=0.02), s.at(28), 0.25, 0.0)
    x = s.mix(rt60=3.0, wet=0.32, damp=4200, lp_hz=14000, eq={"dizi": lambda x: lp(x, 9000), "erhu": lambda x: lp(x, 7000)})
    save("mus_title", x)


# =================================================================== map (G gong-mode: G A B D E), 95 bpm, 40 bars
def journey():
    s = Song(95, 40, tail=6, seed=51)
    pools = [[43, 50, 55, 57, 59, 62, 67], [40, 47, 52, 55, 59, 64, 67], [48, 55, 59, 62, 64, 67, 71], [50, 57, 62, 64, 66, 69, 74]]
    pools = [[m for m in p if m % 12 in (7, 9, 11, 2, 4)] or p for p in pools]
    pads(s, [[43, 50, 59, 62], [40, 47, 55, 59], [36, 43, 52, 55], [38, 45, 54, 57]], 2, 0.24, bright=0.5)
    flow = [(0, 0), (0.5, 2), (1, 3), (1.5, 4), (2, 3), (2.5, 2), (3, 4), (4, 1), (4.5, 3), (5, 4), (6, 5), (6.5, 4), (7, 2)]
    arps(s, pools, 2, flow, 0.40, octave=12)
    for bar in range(40):
        for b in (0, 1.5, 2.5):
            s.bus("perc").add(drum_small(rng=s.rng), s.at(bar, b), 0.28 if b == 0 else 0.18, 0.15)
        for e in range(8):
            if e % 2 and s.rng.random() < 0.6:
                s.bus("perc").add(woodblock(1100, rng=s.rng), s.at(bar, e / 2), 0.12, -0.3)
    M = [(79, 1), (81, 1), (83, 2), (86, 2), (83, 2), (81, 3), (79, 1), (76, 4), (74, 1), (76, 1), (79, 2), (81, 2), (83, 2), (81, 8),
         (83, 1), (86, 1), (88, 2), (86, 2), (83, 2), (86, 3), (83, 1), (81, 4), (79, 2), (81, 1), (79, 1), (76, 2), (74, 2), (79, 8)]
    dizi = lambda f, d: flute(f, d, "dizi", s.rng, swell=0.12)
    s.phrase("dizi", M, 8, dizi, 0.40, 0.2)
    s.phrase("xiao", [(67, 4), (69, 2), (71, 2), (74, 6), (71, 2), (69, 4), (67, 4), (64, 8)], 24, lambda f, d: flute(f, d, "xiao", s.rng), 0.36, 0.25)
    s.phrase("dizi", M[:14], 32, dizi, 0.42, 0.2)
    gliss(s, "zheng", [67, 69, 71, 74, 76, 79, 81, 83, 86], s.at(8), 0.3, 0.2)
    gliss(s, "zheng", [67, 69, 71, 74, 76, 79, 81, 83, 86], s.at(32), 0.3, 0.2)
    x = s.mix(rt60=2.4, wet=0.26, damp=4800, lp_hz=15000, eq={"dizi": lambda x: lp(x, 9000)})
    save("mus_map", x)


# =================================================================== boss (E yu-mode, B chord tension), 140 bpm, 48 bars
def boss():
    s = Song(140, 48, tail=4, seed=61)
    pools = [[40, 47, 52, 55, 59, 64], [36, 43, 48, 52, 55, 60], [38, 45, 50, 54, 57, 62], [35, 42, 47, 51, 54, 59]]
    roots = [40, 36, 38, 35]
    secs = ["intro", "E1", "E2", "break", "E1", "E2"]
    for bar in range(48):
        sec = secs[bar // 8]
        ch = (bar // 2) % 4
        pool = pools[ch]
        heavy = sec != "intro" and sec != "break"
        for b in ((0, 0.75, 1.5, 2, 3, 3.5) if heavy else (0, 2)):
            s.bus("taiko").add(taiko(rng=s.rng, decay=0.45), s.at(bar, b), 0.85 if b in (0, 2) else 0.55, s.rng.uniform(-.15, .15))
        if heavy:
            for b in (1, 3):
                s.bus("drum").add(drum_small(rng=s.rng), s.at(bar, b), 0.5, 0.2)
            if bar % 8 == 7:
                for k in range(8):
                    s.bus("drum").add(drum_small(rng=s.rng), s.at(bar, 2 + k * 0.25), 0.25 + k * 0.05, -0.2)
        for e in range(16):  # pipa tremolo on the top chord tone, ostinato below
            m = pool[4] if e % 4 else pool[3]
            sig = pluck(midi(m + 12), 0.35, bright=0.9, tau=0.18, pos=0.09, noise=0.2, rng=s.rng)
            s.bus("pipa").add(sig, s.at(bar, e * 0.25), (0.5 if e % 4 == 0 else 0.3) * (1.0 if sec != "break" else 0.6), -0.35)
        for b in (0, 1.5, 2, 3.5):
            sig = pluck(midi(roots[ch]), 0.6, bright=0.45, tau=0.4, pos=0.2, rng=s.rng)
            s.bus("bass").add(sig, s.at(bar, b), 0.7, 0.0)
        if bar % 8 == 0:
            s.bus("drum").add(cymbal(rng=s.rng, decay=0.6), s.at(bar), 0.5, -0.2)
    s.bus("drum").add(gong(90, 6, s.rng), 0, 0.45, 0.0)
    E1 = [(76, 2), (74, 1), (71, 1), (74, 2), (76, 2), (79, 3), (76, 1), (74, 4), (72, 2), (71, 2), (67, 2), (64, 2), (63, 4), (66, 4)]
    E2 = [(64, 1), (67, 1), (71, 2), (76, 4), (74, 1), (72, 1), (71, 2), (67, 4), (69, 2), (71, 2), (74, 2), (78, 2), (75, 4), (71, 4)]
    eh = lambda f, d: erhu(f, d, s.rng, vib_cents=45, vib_rate=6.3, att=0.05)
    for bar0, ph in ((8, E1), (16, E2), (32, E1), (40, E2)):
        s.phrase("erhu", ph + ph, bar0, eh, 0.5, 0.15)
    for i, m in enumerate([64, 60, 62, 59]):
        s.phrase("erhu", [(m, 8, {"glide": (-3, 0.5, 0.0)})], 24 + i * 2, lambda f, d, **k: erhu(f, d, s.rng, vib_cents=50, **k), 0.45, 0.15)
    for i, v in enumerate([[52, 55, 59], [48, 52, 55], [50, 54, 57], [47, 51, 54]] * 2):
        for m in v:
            s.bus("choir").add(choir(midi(m + 12), 2 * 4 * s.beat + 1, s.rng, voices=4, att=0.4), s.at(32 + i * 2), 0.13, 0.0)
    x = s.mix(rt60=1.8, wet=0.2, damp=4200, lp_hz=15000, eq={"erhu": lambda x: lp(x, 7500), "bass": lambda x: lp(x, 1500)})
    save("mus_boss", x)


# =================================================================== dungeon (B yu-mode: B D E F# A), 70 bpm, 32 bars
def dungeon():
    s = Song(70, 32, tail=12, seed=71)
    for c in range(8):
        d = 4 * 4 * s.beat
        p = pad([midi(35), midi(42), midi(47)], d + 3, att=2.5, rel=2.5, bright=0.2, rng=np.random.default_rng(c))
        s.bus("pad").add(p, s.at(c * 4) - 1.5, 0.45, 0.0)
        s.bus("pad").add(choir(midi(47 if c % 2 == 0 else 45), d + 3, s.rng, voices=3, att=2.5, rel=2.5, vowel="o"), s.at(c * 4) - 1.5, 0.12, 0.0)
    for bar in range(32):
        if s.rng.random() < 0.55:
            m = s.rng.choice([59, 66, 64, 71])
            s.bus("bell").add(bell(midi(m), 4.5, s.rng, bright=0.5), s.at(bar, s.rng.choice([0, 2])), 0.30, s.rng.uniform(-.6, .6))
        if 8 <= bar < 24:
            for b in (0, 2):
                s.bus("perc").add(woodblock(780, rng=s.rng), s.at(bar, b), 0.16, 0.3)
        if bar % 4 == 0:
            s.bus("perc").add(drum_low(1.0, 70, 38, 0.5, s.rng), s.at(bar), 0.45, 0.0)
    G1 = [(59, 4, {"glide": (-2, 0.4, 0.3)}), (57, 2), (54, 2), (52, 6), (50, 2), (47, 8), (None, 8)]
    G2 = [(54, 3), (57, 1), (59, 4), (62, 4, {"glide": (-2, 0.4, 0.4)}), (59, 4), (57, 2), (54, 2), (52, 4), (54, 8)]
    qin = lambda f, d, **k: pluck(f, d + 2.5, bright=0.3, tau=4.0, pos=0.2, vib=(10, 4.5, 0.6), noise=0.2, rng=s.rng, **k)
    s.phrase("qin", G1, 4, qin, 0.7, -0.15)
    s.phrase("qin", G2, 20, qin, 0.7, -0.15)
    x = s.mix(rt60=5.5, wet=0.5, damp=2400, lp_hz=9000, eq={"qin": lambda x: lp(x, 2600)})
    save("mus_dungeon", x)


# =================================================================== tribulation (D yu-mode, A chord tension), 120 bpm, 44 bars
def tribulation():
    s = Song(120, 44, tail=8, seed=81)
    pools = [[38, 45, 50, 53, 57], [34, 41, 46, 50, 53], [36, 43, 48, 52, 55], [33, 40, 45, 49, 52]]
    triads = [[62, 65, 69], [58, 62, 65], [60, 64, 67], [57, 61, 64]]
    for bar in range(44):
        sec = 0 if bar < 4 else 1 + (bar - 4) // 8
        ch = (bar // 2) % 4
        if sec >= 1 and sec != 4:
            for b in (0, 1.5, 2, 3, 3.5):
                s.bus("taiko").add(taiko(1.6, 85, 36, 0.65, s.rng), s.at(bar, b), 0.9 if b in (0, 2) else 0.55, s.rng.uniform(-.2, .2))
            if bar % 8 == 7:
                for k in range(12):
                    s.bus("taiko").add(taiko(0.8, 120, 60, 0.2, s.rng), s.at(bar, 3 + k / 12), 0.25 + k * 0.04, (k % 2 - 0.5) * 0.4)
        elif sec == 4:
            s.bus("taiko").add(taiko(1.8, 80, 34, 0.8, s.rng), s.at(bar), 0.8, 0.0)
        if sec >= 1:
            for e in range(8):
                sig = pluck(midi(pools[ch][0]), 0.5, bright=0.5, tau=0.35, pos=0.2, rng=s.rng)
                s.bus("bass").add(sig, s.at(bar, e / 2), 0.6 if e % 2 == 0 else 0.4, 0.0)
        if bar % 2 == 0 and sec >= 1:
            for m in triads[ch]:
                s.bus("choir").add(choir(midi(m), 2 * 4 * s.beat + 1.2, s.rng, voices=4, att=0.6), s.at(bar) - 0.2, 0.2, 0.0)
        if bar % 8 == 4 or bar == 0:
            s.bus("fx").add(gong(82, 7, s.rng, rise=0.025), s.at(bar), 0.35, 0.0)
    t = 0.3
    while t < s.L - 2:
        crack = s.rng.random() < 0.4
        s.bus("fx").add(thunder(4.5, s.rng, crack=0.8 if crack else 0, distance=0.0 if crack else 0.7), t, 0.55, s.rng.uniform(-.5, .5))
        t += s.rng.uniform(6, 11)
    T1 = [(62, 4), (65, 2), (67, 2), (69, 6), (67, 2), (70, 4), (69, 2), (67, 2), (69, 8)]
    T2 = [(69, 4), (72, 2), (74, 2), (77, 6), (74, 2), (77, 2), (76, 2), (74, 2), (72, 2), (73, 8)]
    eh = lambda f, d: erhu(f, d, s.rng, vib_cents=42, vib_rate=6.0, att=0.08, swell=0.4)
    s.phrase("erhu", T1 + T1, 12, eh, 0.5, 0.1)
    s.phrase("erhu", T2 + T2, 20, eh, 0.5, 0.1)
    s.phrase("erhu", T2 + T2, 36, eh, 0.55, 0.1)
    x = s.mix(rt60=3.2, wet=0.32, damp=3200, lp_hz=13000, eq={"erhu": lambda x: lp(x, 7500), "bass": lambda x: lp(x, 1200)})
    save("mus_tribulation", x)


# =================================================================== breakthrough (A yu-mode, rising keys), 132 bpm, 32 bars
# F09, the breakthrough run (user 2026-11-29: "more intense and exciting" than the hub music under it).
# Pushing through a barrier: four 8-bar pushes, each a key higher (A -> C -> D -> E, i-III-iv-v), on one
# driving guzheng ostinato; each push adds a layer (pipa tremolo + xiao, small drums + dizi, double-time
# taiko + erhu + choir). Reversed gong swells and a beating pair of bowls (a quarter tone apart) carry
# the strain into every new push; the last bar's taiko roll lands on bar 0's gong, so the loop restarts
# as the next push. Exciting, not harsh: no cymbals, the dizi is low-passed and stays under A5, the
# master stops at 9.5 kHz.
def breakthrough():
    s = Song(132, 32, tail=6, seed=91)
    roots = [45, 48, 50, 52]                      # A2, C3, D3, E3: one 8-bar push each
    osti = [0, 7, 12, 7, 10, 7, 12, 15]           # yu-mode ostinato (A E A E G E A C), 16ths
    for bar in range(32):
        sec = bar // 8
        r = roots[sec]
        last = bar % 8 == 7
        # ---- guzheng ostinato: every 16th, the first of each beat leaning in, louder push by push
        for e in range(16):
            m = r + osti[e % 8] + (12 if (sec >= 2 and e % 8 in (2, 6) and bar % 2) else 0)
            sig = pluck(midi(m), 0.5, bright=0.55, tau=0.32, pos=0.12, noise=0.15, rng=s.rng)
            g = (0.42 if e % 4 == 0 else 0.27) * (0.85 + 0.07 * sec)
            s.bus("zheng").add(sig, s.at(bar, e * 0.25) + s.rng.uniform(-.004, .004), g, -0.3)
        # ---- bass: the root on the 8ths, the 5th on the "and" of 4
        for e in range(8):
            m = r - 12 + (7 if e == 7 else 0)
            sig = pluck(midi(m), 0.45, bright=0.4, tau=0.3, pos=0.2, rng=s.rng)
            s.bus("bass").add(sig, s.at(bar, e / 2), 0.62 if e % 2 == 0 else 0.42, 0.0)
        # ---- taiko: a heartbeat that quickens push by push
        hits = {0: (0, 1.5, 2, 3), 1: (0, 0.75, 1.5, 2, 3), 2: (0, 0.75, 1.5, 2, 3, 3.5), 3: tuple(k / 2 for k in range(8))}[sec]
        if sec < 2 and bar % 2:
            hits = hits + (3.5,)
        for b in hits:
            acc = b in (0, 2)
            s.bus("taiko").add(taiko(1.4, 88, 38, 0.5 if acc else 0.32, s.rng), s.at(bar, b),
                               (0.85 if acc else 0.5), s.rng.uniform(-.15, .15))
        if bar % 2 == 0:
            s.bus("taiko").add(drum_low(1.0, 70, 36, 0.55, s.rng), s.at(bar), 0.55, 0.0)
        # ---- small drums on the backbeat from the third push, flams into each push
        if sec >= 2:
            for b in (1, 3):
                s.bus("drum").add(drum_small(rng=s.rng), s.at(bar, b), 0.34, 0.2)
        if last and bar != 31:
            for k in range(8):
                s.bus("drum").add(drum_small(rng=s.rng), s.at(bar, 2 + k * 0.25), 0.18 + k * 0.035, -0.2)
        # ---- pipa tremolo from the second push: the 5th, then the octave, every 32nd note
        if sec >= 1:
            top = r + 12 + (7 if bar % 2 == 0 else 12)
            for e in range(32):
                sig = pluck(midi(top), 0.22, bright=0.6, tau=0.12, pos=0.1, noise=0.12, rng=s.rng)
                swell = 0.6 + 0.4 * (e / 31)
                s.bus("pipa").add(sig, s.at(bar, e * 0.125), (0.2 if e % 4 else 0.28) * swell, 0.35)
    # the last bar: a taiko roll that rises into bar 0's gong (the loop restarts as the next push)
    for k in range(16):
        s.bus("taiko").add(taiko(0.8, 120, 60, 0.18, s.rng), s.at(31, k * 0.25), 0.28 + k * 0.035, (k % 2 - 0.5) * 0.4)
    # ---- each push opens on a gong, a reversed gong swells into it, and two bowls beat against each other
    for sec, r in enumerate(roots):
        s.bus("fx").add(gong(82, 6, s.rng, rise=0.02), s.at(sec * 8), 0.42, 0.0)
        sw = gong(78, 3.4, np.random.default_rng(sec))[::-1] * smooth(tvec(3.4) / 3.4)
        s.bus("fx").add(sw, s.at(sec * 8) - 3.4 if sec else s.L - 3.4, 0.26, 0.0)
        f = midi(r + 24)
        s.bus("bowl").add(bowl(f, 9, s.rng), s.at(sec * 8, 0.02), 0.2, -0.4)
        s.bus("bowl").add(bowl(f * 2 ** (0.5 / 12), 9, s.rng), s.at(sec * 8, 0.04), 0.16, 0.4)
    # ---- melodies, one voice per push
    xiao = lambda f, d: flute(f, d, "xiao", s.rng, swell=0.2)
    s.phrase("xiao", [(67, 4), (70, 2), (72, 2), (75, 6), (72, 2), (70, 4), (67, 2), (65, 2), (67, 8)], 8, xiao, 0.36, 0.2)
    dizi = lambda f, d: flute(f, d, "dizi", s.rng, swell=0.15)
    s.phrase("dizi", [(74, 2), (77, 2), (79, 4), (81, 3), (79, 1), (77, 2), (74, 2), (72, 4), (74, 2), (77, 2), (79, 2), (81, 2), (81, 4)],
             16, dizi, 0.34, 0.2)
    eh = lambda f, d, **k: erhu(f, d, s.rng, vib_cents=40, vib_rate=6.2, att=0.1, swell=0.4, **k)
    s.phrase("erhu", [(64, 4, {"glide": (-2, 0.3, 0.0)}), (67, 4), (69, 4), (71, 4), (74, 8, {"glide": (-2, 0.4, 0.0)}), (76, 8)],
             24, eh, 0.46, 0.15)
    for i, v in enumerate([[52, 59, 64], [55, 59, 64], [57, 64, 69], [59, 64, 71]]):
        for m in v:
            s.bus("choir").add(choir(midi(m), 2 * 4 * s.beat + 1.0, s.rng, voices=4, att=0.5, vowel="o"), s.at(24 + i * 2) - 0.2, 0.14, 0.0)
    x = s.mix(rt60=2.2, wet=0.22, damp=3600, lp_hz=9500,
              eq={"dizi": lambda x: lp(x, 6000), "xiao": lambda x: lp(x, 5000), "erhu": lambda x: lp(x, 6500),
                  "pipa": lambda x: lp(x, 5500), "zheng": lambda x: lp(x, 7000), "bass": lambda x: lp(x, 1200),
                  "drum": lambda x: lp(x, 5000)})
    save("mus_breakthrough", x)


TRACKS = {"night": night, "title": title, "map": journey, "boss": boss, "dungeon": dungeon, "trib": tribulation, "bt": breakthrough}

if __name__ == "__main__":
    want = sys.argv[1:] or list(TRACKS)
    print("Building music ->", os.path.relpath(OUT, ROOT))
    for k in want:
        TRACKS[k]()
