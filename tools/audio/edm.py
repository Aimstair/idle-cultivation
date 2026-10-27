"""Electronic drums, 808 bass and production tools for the upbeat trailer score (numpy + scipy only; the Chinese
instruments come from synth.py). 44.1 kHz float64 mono unless noted.

  kick(), clap(), snare(), hat()           punchy kick, layered clap, trap snare, 808-style metallic hats
  bass808(notes, dur)                      a continuous-phase 808 sub line with pitch glides, saturated so phones hear it
  saws(freqs, dur)                         a detuned saw chord (the EDM pad), low-passed
  riser(), impact(), sub_boom()            transition tools: noise + pitched risers, the drop hit, a sub drop
  tv_filter(x, kind, fc)                   a time-varying low/high-pass (fc per sample, applied block-wise)
  tape_stop(x, t0, t1)                     the record slows to a stop between t0 and t1 (gate what follows)
  sidechain(n, kicks, depth, rel)          a gain curve that pumps from each kick
"""
import numpy as np
from scipy.signal import butter, sosfilt
from synth import SR, tvec, smooth, lp, hp, bp


def _fade_end(x, ms=8):
    k = min(len(x), int(ms / 1000 * SR))
    x[-k:] *= np.linspace(1, 0, k)
    return x


def kick(dur=0.42, f0=165, f1=48, decay=0.2, click=0.35, drive=1.8, rng=None):
    """Punchy electronic kick: a sine dropping from f0 to f1, a short click, soft saturation."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    f = f1 + (f0 - f1) * np.exp(-t / 0.028)
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / decay) * smooth(t / 0.0008)
    m = int(0.012 * SR)
    ck = np.zeros(len(t))
    ck[:m] = hp(rng.standard_normal(m), 2500) * np.exp(-np.arange(m) / (0.0025 * SR))
    ck += np.sin(2 * np.pi * 1500 * t) * np.exp(-t / 0.004) * 0.5
    x = np.tanh(drive * (body + click * ck)) / np.tanh(drive)
    return _fade_end(x)


def clap(dur=0.4, rng=None, tail=0.12, lo=900, hi=4200):
    """A hand clap: three quick noise bursts and a short diffuse tail."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    nz = bp(rng.standard_normal(len(t)), lo, hi)
    nz /= np.std(nz) + 1e-9
    env = np.zeros(len(t))
    for k, o in enumerate((0.0, 0.010, 0.021)):
        env += (t >= o) * np.exp(-np.maximum(t - o, 0) / 0.0045) * (0.8 + 0.1 * k)
    o = 0.031
    env += (t >= o) * np.exp(-np.maximum(t - o, 0) / tail)
    return _fade_end(nz * env * 0.5)


def snare(dur=0.32, rng=None, tone=185, decay=0.13, snap=1.0):
    """Trap snare: a short tonal body and a bright noise snap."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    f = tone * (1 + 0.25 * np.exp(-t / 0.01))
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 0.07) + 0.4 * np.sin(2 * np.pi * np.cumsum(f * 1.72) / SR) * np.exp(-t / 0.04)
    nz = bp(rng.standard_normal(len(t)), 1600, 9500)
    nz = nz / (np.std(nz) + 1e-9) * np.exp(-t / decay)
    x = 0.55 * body + 0.5 * snap * nz
    return _fade_end(np.tanh(1.4 * x) / np.tanh(1.4))


_HAT_F = (205.3, 304.4, 369.6, 522.7, 540.0, 800.0)


def hat(dur=0.09, decay=0.035, rng=None, bright=1.0):
    """808-style hat: six detuned square waves, band-passed high, plus air noise."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    sq = sum(np.sign(np.sin(2 * np.pi * f * 1.7 * t + rng.uniform(0, 6))) for f in _HAT_F)
    metal = bp(sq, 6500, 13000) / 6
    air = hp(rng.standard_normal(len(t)), 8000) * 0.5
    x = (metal + air * bright) * np.exp(-t / decay) * smooth(t / 0.0006)
    return _fade_end(x / (np.max(np.abs(x)) + 1e-9), 3)


def bass808(notes, dur, glide_t=0.07, decay=1.4, drive=2.4, knock=0.25, lp_hz=1800):
    """An 808 line. notes = [(t, length, midi, glide_from_midi or None)] in seconds; the phase runs continuously,
    so glides are smooth; each note has a 3 ms attack, a long decay and a 15 ms release before the next."""
    n = int(round(dur * SR))
    f = np.full(n, 55.0)
    a = np.zeros(n)
    kn = np.zeros(n)
    for (t0, ln, m, gl) in notes:
        i0, i1 = int(round(t0 * SR)), min(n, int(round((t0 + ln) * SR)))
        if i0 >= n or i1 <= i0:
            continue
        tt = np.arange(i1 - i0) / SR
        target = 440.0 * 2 ** ((m - 69) / 12)
        semi = 0.0 if gl is None else (gl - m) * (1 - smooth(tt / glide_t))
        f[i0:i1] = target * 2 ** (semi / 12)
        env = smooth(tt / 0.003) * np.exp(-tt / decay)
        rk = min(len(tt), int(0.015 * SR))
        env[-rk:] *= np.linspace(1, 0, rk)
        a[i0:i1] = env
        kn[i0:i1] = np.exp(-tt / 0.018)
    ph = 2 * np.pi * np.cumsum(f) / SR
    x = (np.sin(ph) + 0.12 * np.sin(2 * ph)) * a
    x += knock * np.sin(2 * ph) * kn * a
    sat = np.tanh(drive * x) / np.tanh(drive)
    return lp(0.55 * sat + 0.45 * x, lp_hz)


def saws(freqs, dur, voices=5, detune=16, att=0.02, rel=0.2, lp_hz=3600, rng=None):
    """A detuned saw chord (supersaw-style), low-passed; mono (call twice with other seeds for width)."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    out = np.zeros(len(t))
    for f in freqs:
        for v in range(voices):
            c = (v - (voices - 1) / 2) / max(1, (voices - 1) / 2) * detune + rng.uniform(-3, 3)
            ph = (f * 2 ** (c / 1200) * t + rng.uniform(0, 1)) % 1.0
            out += 2 * ph - 1
    out /= len(freqs) * voices
    out = lp(out, lp_hz, order=2)
    return out * smooth(t / att) * smooth((dur - t) / rel)


def tv_filter(x, kind, fc, block=256, order=2):
    """A time-varying Butterworth low- or high-pass. fc: an array of cutoffs, one per sample (or a constant);
    the coefficients change per block and the filter state carries across, so the sweep is smooth."""
    x = np.atleast_2d(x)
    n = x.shape[-1]
    fc = np.broadcast_to(np.asarray(fc, dtype=float), (n,))
    nyq = SR / 2
    y = np.empty_like(x)
    zi = None
    for i in range(0, n, block):
        j = min(n, i + block)
        f = float(np.clip(np.mean(fc[i:j]), 20, nyq * 0.95))
        sos = butter(order, f / nyq, btype=kind, output="sos")
        if zi is None:
            zi = np.zeros((sos.shape[0], x.shape[0], 2))
        y[:, i:j], zi = sosfilt(sos, x[:, i:j], axis=-1, zi=zi)
    return y


def sweep(n, pts):
    """A per-sample curve through (time, value) points, interpolated in the log domain (for cutoffs)."""
    t = np.arange(n) / SR
    ts, vs = zip(*pts)
    return np.exp(np.interp(t, ts, np.log(vs)))


def tape_stop(x, t0, t1, power=1.6):
    """The music slows to a stop from t0 to t1 (pitch and speed fall together); gate the time after t1 yourself."""
    i0, i1 = int(t0 * SR), int(t1 * SR)
    L = i1 - i0
    u = np.arange(L) / L
    speed = (1 - u) ** power
    pos = i0 + np.cumsum(speed)
    y = x.copy()
    for c in range(x.shape[0]):
        y[c, i0:i1] = np.interp(pos, np.arange(x.shape[1]), x[c])
    y[:, i0:i1] *= 1 - smooth((u - 0.85) / 0.15)
    return y


def sidechain(n, kicks, depth=0.6, rel=0.18, att=0.003):
    """A gain curve that ducks by `depth` at each kick time and recovers over `rel` seconds."""
    g = np.ones(n)
    ra, rr = int(att * SR), int(rel * SR)
    down = 1 - depth * smooth(np.arange(ra) / max(ra, 1))
    up = 1 - depth * (1 - smooth(np.arange(rr) / rr))
    for tk in kicks:
        i = int(round(tk * SR))
        a0 = max(0, i - ra)
        if a0 < n:
            seg = down[ra - (i - a0):][: n - a0]
            g[a0:a0 + len(seg)] = np.minimum(g[a0:a0 + len(seg)], seg)
        if i < n:
            seg = up[: n - i]
            g[i:i + len(seg)] = np.minimum(g[i:i + len(seg)], seg)
    return g


def riser(dur, rng=None, lo=400, hi=9000, tone=(50, 74), tone_g=0.35):
    """A build-up riser: noise through a band climbing from lo to hi Hz, plus a pitched saw sweep (midi range),
    swelling to the end."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    n = len(t)
    nz = rng.standard_normal(n)
    fc = lo * (hi / lo) ** (t / dur) ** 1.4
    x = tv_filter(tv_filter(nz, "high", fc * 0.5), "low", fc * 2.2)[0]
    x /= np.std(x) + 1e-9
    m = tone[0] + (tone[1] - tone[0]) * (t / dur) ** 1.3
    f = 440.0 * 2 ** ((m - 69) / 12)
    ph = np.cumsum(f) / SR
    saw = sum((2 * ((ph * r + o) % 1.0) - 1) for r, o in ((1, 0), (1.006, .3), (0.994, .6))) / 3
    saw = lp(saw, 5000)
    env = (t / dur) ** 2.2 * smooth((dur - t) / 0.01)
    return (0.6 * x + tone_g * saw) * env


def sub_boom(dur=1.4, f0=62, f1=30, decay=0.7):
    t = tvec(dur)
    f = f1 + (f0 - f1) * np.exp(-t / 0.25)
    x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / decay) * smooth(t / 0.004)
    return _fade_end(np.tanh(1.6 * x) / np.tanh(1.6), 30)


def impact(dur=2.0, rng=None):
    """The drop hit: a big kick, a sub boom and a dark noise burst."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    k = np.zeros(len(t))
    kk = kick(0.8, 210, 42, 0.45, 0.5, 2.2, rng)
    k[:len(kk)] += kk
    b = sub_boom(dur, 64, 30, 0.8)
    nz = lp(rng.standard_normal(len(t)), 2600) * np.exp(-t / 0.22) * smooth(t / 0.002)
    nz /= np.max(np.abs(nz)) + 1e-9
    return _fade_end(0.8 * k + 0.6 * b + 0.35 * nz, 40)


def reverse_swell(x):
    """A reversed copy (cymbal / note) so it swells into the downbeat."""
    return x[::-1].copy()


def tom(f0=160, f1=95, dur=0.45, decay=0.18, rng=None):
    """A floor / rack tom: a pitched body falling from f0 to f1, a stick click, a little skin noise."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    f = f1 + (f0 - f1) * np.exp(-t / 0.05)
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / decay) + 0.25 * np.sin(2 * np.pi * np.cumsum(f * 1.5) / SR) * np.exp(-t / (decay * .5))
    m = int(0.01 * SR)
    body[:m] += 0.4 * hp(rng.standard_normal(m), 1500) * np.exp(-np.arange(m) / (0.002 * SR))
    nz = bp(rng.standard_normal(len(t)), 300, 2500) * np.exp(-t / 0.05) * 0.15
    return _fade_end(np.tanh(1.3 * (body + nz)) / np.tanh(1.3))


def heartbeat(g2=0.6, gap=0.14, rng=None):
    """A heartbeat 'lub-dub': two soft, low, muffled thumps."""
    rng = rng or np.random.default_rng(0)
    one = lambda f0: lp(kick(0.32, f0, 38, 0.13, 0.0, 1.4, rng), 260)
    a, b = one(85), one(72)
    x = np.zeros(int((gap + 0.34) * SR))
    x[:len(a)] += a
    i = int(gap * SR)
    x[i:i + len(b)] += g2 * b[:len(x) - i]
    return x
