"""Builds the 8 ambience beds (11-Audio.md §3) into audio/ambience/: 60 s seamless stereo loops.

  py tools/audio/build_ambience.py [bamboo village lake fire storm marsh ice eerie]
"""
import os, sys
import numpy as np
from synth import *

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "audio", "ambience")
os.makedirs(OUT, exist_ok=True)
L = 60.0      # loop length
F = 4.0       # bed crossfade
TAIL = 6.0    # event tail folded back to the start


class Amb:
    def __init__(self, seed):
        self.rng = np.random.default_rng(seed)
        self.bed = np.zeros((2, int((L + F) * SR)))
        self.ev = Bus(L + TAIL, loop=L)

    def add_bed(self, fn, gain, width=0.6):
        a = fn(np.random.default_rng(self.rng.integers(1 << 30)))
        b = fn(np.random.default_rng(self.rng.integers(1 << 30)))
        n = self.bed.shape[1]
        a, b = a[:n], b[:n]
        self.bed[0, :len(a)] += gain * (a * (1 + width) / 2 + b * (1 - width) / 2)
        self.bed[1, :len(b)] += gain * (b * (1 + width) / 2 + a * (1 - width) / 2)

    def scatter(self, make, rate_per_min, gain, pan=(-0.8, 0.8), jitter_gain=0.4):
        n = self.rng.poisson(rate_per_min * L / 60)
        for _ in range(n):
            at = self.rng.uniform(0, L)
            g = gain * self.rng.uniform(1 - jitter_gain, 1)
            self.ev.add(make(self.rng), at, g, self.rng.uniform(*pan))

    def finish(self, name, rt=1.6, wet=0.25, lp_hz=14000, rms=-22.0):
        bed = loop_xfade(self.bed, L, F)
        ev = add_reverb(self.ev.x, reverb_ir(rt60=rt, damp=5000), wet=wet)
        ev = loop_wrap(ev, L)
        x = master(bed + ev, lp_hz=lp_hz, loop=True)
        x = loudness(x, rms)
        p = os.path.join(OUT, name + ".wav")
        write_wav(p, x, normalise=False)
        print("  wrote", os.path.relpath(p, ROOT), f"{x.shape[-1] / SR:.0f}s")


DUR = L + F


def bird(rng):
    kind = rng.integers(3)
    notes = rng.integers(2, 6)
    out = np.zeros(int(1.6 * SR))
    t = 0.0
    base = rng.uniform(2600, 4200)
    for _ in range(notes):
        d = rng.uniform(0.05, 0.14)
        f0 = base * rng.uniform(0.9, 1.15)
        f1 = f0 * (rng.uniform(1.1, 1.5) if kind == 0 else rng.uniform(0.7, 0.9) if kind == 1 else rng.uniform(0.95, 1.05))
        c = chirp(f0, f1, d, harm=(1, .15))
        i = int(t * SR)
        out[i:i + len(c)] += c[: len(out) - i]
        t += d + rng.uniform(0.03, 0.12)
    return out


def creak(rng):
    d = rng.uniform(0.25, 0.6)
    t = tvec(d)
    f = rng.uniform(180, 320) * (1 + 0.15 * np.sin(2 * np.pi * rng.uniform(2, 6) * t))
    ph = 2 * np.pi * np.cumsum(f) / SR
    s = (np.sin(ph) + 0.5 * np.sign(np.sin(ph)) * 0.3) * np.sin(np.pi * t / d) ** 2
    return lp(s, 1800)


def rustle(rng):
    d = rng.uniform(0.4, 1.2)
    s = noise_burst(d, 2500, 9000, att=d * 0.4, decay=d * 0.4, rng=rng)
    return s * (0.4 + 3 * np.abs(lp(rng.standard_normal(len(s)), 30)))


def stream(rng):
    n = int(DUR * SR)
    s = bp(rng.standard_normal(n), 250, 2200)
    s /= np.std(s) + 1e-9
    return s * (0.8 + 0.2 * lp(rng.standard_normal(n), 2) * 30)


def blip(rng, lo=500, hi=1500):
    d = rng.uniform(0.02, 0.05)
    return chirp(rng.uniform(lo, hi), rng.uniform(lo, hi) * 1.6, d, harm=(1,))


def bamboo():
    a = Amb(101)
    a.add_bed(lambda r: wind(DUR, r, lo=300, hi=2600, gust=0.15), 0.35)
    a.add_bed(stream, 0.12, width=0.3)
    a.scatter(lambda r: blip(r), 70, 0.05, (-0.4, 0.4))
    a.scatter(rustle, 9, 0.18)
    a.scatter(creak, 5, 0.25)
    a.scatter(bird, 11, 0.18)
    a.finish("amb_bamboo", rt=1.8, wet=0.3)


def cluck(rng):
    out = np.zeros(int(1.2 * SR))
    t = 0
    for _ in range(rng.integers(2, 5)):
        d = rng.uniform(0.06, 0.1)
        f0 = rng.uniform(380, 520)
        tt = tvec(d)
        ph = 2 * np.pi * np.cumsum(f0 * (1 - 0.3 * tt / d)) / SR
        s = sum((1 / k) * np.sin(k * ph) for k in range(1, 9)) * np.sin(np.pi * tt / d)
        s = bp(s, 600, 2600)
        i = int(t * SR)
        out[i:i + len(s)] += s
        t += d + rng.uniform(0.05, 0.15)
    return out


def chimes(rng):
    out = np.zeros(int(4.0 * SR))
    for k in range(rng.integers(2, 5)):
        m = rng.choice([86, 88, 90, 93, 95, 98])
        s = bell(midi(m), 3.2, rng, bright=0.5)
        i = int(rng.uniform(0, 0.5) * SR)
        out[i:i + len(s)] += s[: len(out) - i] * rng.uniform(.4, 1)
    return out


def village():
    a = Amb(202)
    a.add_bed(lambda r: wind(DUR, r, lo=250, hi=1800, gust=0.1), 0.25)
    a.scatter(chimes, 6, 0.16)
    a.scatter(cluck, 5, 0.12, (-0.9, -0.2))
    a.scatter(bird, 9, 0.14)
    a.finish("amb_village", rt=2.0, wet=0.32)


def crickets(rng):
    n = int(DUR * SR)
    t = np.arange(n) / SR
    out = np.zeros(n)
    for _ in range(6):
        f = rng.uniform(4200, 5600)
        rate = rng.uniform(14, 24)
        chirp_rate = rng.uniform(0.4, 1.0)
        gate = (np.sin(2 * np.pi * rate * t) > 0.3).astype(float)
        burst = (np.sin(2 * np.pi * chirp_rate * t + rng.uniform(0, 6)) > rng.uniform(-0.2, 0.4)).astype(float)
        out += np.sin(2 * np.pi * f * t) * lp(gate * burst, 300) * rng.uniform(.4, 1)
    return out / 3


def croak(rng, f=None):
    f = f or rng.uniform(110, 220)
    d = rng.uniform(0.25, 0.5)
    t = tvec(d)
    pulses = (np.sin(2 * np.pi * rng.uniform(25, 45) * t) > 0).astype(float)
    ph = 2 * np.pi * np.cumsum(f * (1 + 0.1 * t / d)) / SR
    s = sum((1 / k) * np.sin(k * ph) for k in range(1, 12)) * lp(pulses, 200) * np.sin(np.pi * t / d)
    return bp(s, 150, 1800)


def lapping(rng):
    n = int(DUR * SR)
    t = np.arange(n) / SR
    s = lp(rng.standard_normal(n), 900)
    s /= np.std(s) + 1e-9
    sw = 0.5 + 0.5 * np.sin(2 * np.pi * rng.uniform(0.12, 0.2) * t) ** 2
    return s * sw


def lake():
    a = Amb(303)
    a.add_bed(crickets, 0.10)
    a.add_bed(lapping, 0.20, width=0.4)
    a.add_bed(lambda r: wind(DUR, r, lo=200, hi=900, gust=0.05), 0.12)
    a.scatter(croak, 8, 0.25, (-0.9, 0.9))
    a.scatter(lambda r: blip(r, 300, 900), 25, 0.06)
    a.finish("amb_lake_night", rt=2.6, wet=0.35, lp_hz=11000)


def crackle(rng):
    n = int(DUR * SR)
    imp = np.zeros(n)
    k = rng.poisson(9 * DUR)
    idx = rng.integers(0, n, k)
    imp[idx] = rng.uniform(-1, 1, k) * rng.uniform(0.2, 1, k) ** 2
    return bp(imp, 900, 7000) * 6


def roar(rng):
    n = int(DUR * SR)
    s = bp(rng.standard_normal(n), 70, 500)
    s /= np.std(s) + 1e-9
    return s * (0.7 + 0.3 * lp(rng.standard_normal(n), 1.5) * 30)


def hiss(rng):
    d = rng.uniform(1.0, 2.5)
    return noise_burst(d, 3000, 10000, att=d * 0.3, decay=d * 0.4, rng=rng)


def fire():
    a = Amb(404)
    a.add_bed(roar, 0.30)
    a.add_bed(crackle, 0.20, width=0.8)
    a.scatter(lambda r: thunder(5, r, crack=0, distance=1.0), 4, 0.35, (-0.3, 0.3))
    a.scatter(hiss, 5, 0.12)
    a.finish("amb_fire", rt=1.4, wet=0.2)


def rain(rng):
    n = int(DUR * SR)
    s = hp(rng.standard_normal(n), 1800)
    s /= np.std(s) + 1e-9
    drops = np.zeros(n)
    k = rng.poisson(40 * DUR)
    drops[rng.integers(0, n, k)] = rng.uniform(-1, 1, k)
    return 0.6 * s + bp(drops, 2000, 8000) * 3


def storm():
    a = Amb(505)
    a.add_bed(lambda r: wind(DUR, r, lo=200, hi=1600, gust=0.3, howl=True), 0.40)
    a.add_bed(rain, 0.08)
    a.scatter(lambda r: thunder(6, r, crack=0, distance=r.uniform(0.6, 1.0)), 5, 0.6, (-0.6, 0.6))
    a.scatter(lambda r: thunder(5, r, crack=0.9, distance=0.2), 1, 0.5, (-0.4, 0.4))
    a.finish("amb_storm", rt=2.4, wet=0.25)


def insects(rng):
    n = int(DUR * SR)
    t = np.arange(n) / SR
    f = rng.uniform(230, 320)
    am = 0.6 + 0.4 * np.sin(2 * np.pi * rng.uniform(0.1, 0.3) * t)
    s = sum((1 / k) * np.sin(2 * np.pi * f * k * t) for k in range(1, 7)) * am
    return bp(s, 300, 3000) * (0.6 + 0.4 * lp(rng.standard_normal(n), 0.5) * 20)


def bubble(rng):
    return chirp(rng.uniform(220, 420), rng.uniform(500, 900), rng.uniform(0.03, 0.07), harm=(1, .2))


def marsh():
    a = Amb(606)
    a.add_bed(insects, 0.07)
    a.add_bed(lambda r: wind(DUR, r, lo=150, hi=700, gust=0.05), 0.12)
    for _ in range(3):  # frog chorus: each frog repeats with its own pitch
        f = a.rng.uniform(100, 200)
        a.scatter(lambda r, f=f: croak(r, f), 14, 0.22, (-0.9, 0.9))
    a.scatter(bubble, 60, 0.12, (-0.5, 0.5))
    a.finish("amb_marsh", rt=1.6, wet=0.25, lp_hz=11000)


def groan(rng):
    d = rng.uniform(0.8, 1.8)
    t = tvec(d)
    f = rng.uniform(70, 140) * (1 + 0.3 * smooth(t / d))
    ph = 2 * np.pi * np.cumsum(f) / SR
    rough = 1 + 0.6 * np.sin(2 * np.pi * rng.uniform(20, 40) * t)
    s = sum((1 / k) * np.sin(k * ph) for k in range(1, 10)) * rough * np.sin(np.pi * t / d) ** 2
    return lp(s, 900)


def ice_tick(rng):
    d = 0.08
    return modal(rng.uniform(2500, 5000), d * 3, [1, 2.3], [1, .4], [d * 0.4, d * 0.2], beat=0, strike=0.3, rng=rng)


def ice():
    a = Amb(707)
    a.add_bed(lambda r: wind(DUR, r, lo=700, hi=5000, gust=0.2, howl=True), 0.30)
    a.scatter(groan, 4, 0.30, (-0.6, 0.6))
    a.scatter(ice_tick, 14, 0.10)
    a.scatter(lambda r: bell(r.uniform(2800, 5200), 3.0, r, bright=0.4), 5, 0.07)
    a.finish("amb_ice", rt=3.2, wet=0.4, lp_hz=13000)


def hum(rng):
    n = int(DUR * SR)
    t = np.arange(n) / SR
    s = np.sin(2 * np.pi * 55 * t) + 0.6 * np.sin(2 * np.pi * 55.4 * t) + 0.35 * np.sin(2 * np.pi * 82.6 * t) + 0.2 * np.sin(2 * np.pi * 110.3 * t)
    return s * (0.75 + 0.25 * np.sin(2 * np.pi * 0.07 * t))


def whisper(rng):
    """Breathy, vowel-like formant sweeps over noise: whisper-ish wind, never words."""
    d = rng.uniform(1.2, 2.6)
    t = tvec(d)
    nz = rng.standard_normal(len(t))
    f1 = 500 + 400 * np.sin(2 * np.pi * rng.uniform(0.6, 1.4) * t)
    a = bp(nz, 400, 1100) * (0.5 + 0.5 * np.sin(2 * np.pi * rng.uniform(1, 3) * t))
    b = bp(nz, 1600, 3200) * (0.5 + 0.5 * np.cos(2 * np.pi * rng.uniform(1, 3) * t))
    s = (a + 0.6 * b) * np.sin(np.pi * t / d) ** 2
    return s / (np.std(s) + 1e-9)


def eerie():
    a = Amb(808)
    a.add_bed(hum, 0.10, width=0.2)
    a.add_bed(lambda r: wind(DUR, r, lo=150, hi=900, gust=0.1), 0.18)
    a.scatter(whisper, 6, 0.10)
    a.scatter(lambda r: bell(midi(r.choice([45, 52, 57])), 6.0, r, bright=0.3), 3, 0.30, (-0.5, 0.5))
    a.scatter(lambda r: drum_low(1.5, 55, 30, 0.8, r), 2, 0.30, (-0.2, 0.2))
    a.finish("amb_eerie", rt=4.5, wet=0.45, lp_hz=10000)


BEDS = {"bamboo": bamboo, "village": village, "lake": lake, "fire": fire, "storm": storm, "marsh": marsh, "ice": ice, "eerie": eerie}

if __name__ == "__main__":
    want = sys.argv[1:] or list(BEDS)
    print("Building ambience ->", os.path.relpath(OUT, ROOT))
    for k in want:
        BEDS[k]()
