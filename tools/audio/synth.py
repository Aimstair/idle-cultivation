"""Small physical-modelling synth for Idle Cultivation's audio (numpy + scipy only).

Instruments are additive / modal models of Chinese instruments:
  pluck()  guqin, guzheng, pipa (harmonic series with per-partial decay, pluck position, slides, vibrato)
  flute()  xiao, dizi (harmonics + breath noise, scoop, delayed vibrato, dizi membrane buzz)
  bowl(), bell(), gong()  modal metal (inharmonic partials with beating)
  pad()    soft string pad
  drums    tanggu (low drum), xiaogu (small drum), muyu (wood block), small cymbal
Everything renders at 44.1 kHz float64; write_wav() normalises and writes 16-bit PCM.
"""
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt, fftconvolve

SR = 44100


def midi(m):
    return 440.0 * 2 ** ((m - 69) / 12)


def tvec(dur):
    return np.arange(int(round(dur * SR))) / SR


def smooth(x):
    x = np.clip(x, 0, 1)
    return x * x * (3 - 2 * x)


def _sos(kind, f, order=2):
    nyq = SR / 2
    if kind == "band":
        lo, hi = max(20, f[0]), min(nyq * 0.95, f[1])
        return butter(order, [lo / nyq, hi / nyq], btype="band", output="sos")
    return butter(order, min(f, nyq * 0.95) / nyq, btype=kind, output="sos")


def lp(x, f, order=2):
    return sosfilt(_sos("low", f, order), x, axis=-1)


def hp(x, f, order=2):
    return sosfilt(_sos("high", f, order), x, axis=-1)


def bp(x, lo, hi, order=2):
    return sosfilt(_sos("band", (lo, hi), order), x, axis=-1)


# ------------------------------------------------------------------ instruments

def pluck(f, dur, bright=0.6, tau=2.0, pos=0.15, inharm=8e-5, glide=None, vib=None,
          noise=0.12, rng=None):
    """Plucked string. glide=(semitone_offset, time, delay): starts offset and slides to f.
    vib=(cents, rate_hz, start_s)."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    n = len(t)
    semis = np.zeros(n)
    if glide:
        off, gt, gd = glide
        semis += off * (1 - smooth((t - gd) / max(gt, 1e-3)))
    if vib:
        c, r, s0 = vib
        semis += (c / 100) * np.sin(2 * np.pi * r * t) * smooth((t - s0) / 0.25)
    ph = 2 * np.pi * np.cumsum(f * 2 ** (semis / 12)) / SR
    out = np.zeros(n)
    K = max(1, min(30, int(11000 / f)))
    edge = 900 + 2600 * bright
    for k in range(1, K + 1):
        a = abs(np.sin(np.pi * k * pos)) / k ** (2.1 - 1.2 * bright)
        if a < 2e-4:
            continue
        tk = tau / (1 + (k * f / edge) ** 1.5)
        out += a * np.sin(k * np.sqrt(1 + inharm * k * k) * ph) * np.exp(-t / tk)
    out *= np.clip(t / 0.0025, 0, 1)
    m = min(n, int(0.025 * SR))
    if m > 10 and noise:
        nz = rng.standard_normal(m) * np.exp(-np.arange(m) / (0.004 * SR))
        out[:m] += noise * hp(nz, 1800) * np.max(np.abs(out[:m]) + 1e-9)
    fo = min(n, int(0.03 * SR))
    out[-fo:] *= np.linspace(1, 0, fo)
    return out


def flute(f, dur, kind="xiao", rng=None, swell=0.15):
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    n = len(t)
    att, rel = (0.14, 0.22) if kind == "xiao" else (0.07, 0.15)
    env = smooth(t / att) * smooth((dur - t) / rel) * (1 + swell * smooth(t / max(dur, 0.1)))
    depth, rate = (16, 5.0) if kind == "xiao" else (24, 5.6)
    rate += rng.uniform(-0.3, 0.3)
    semis = -0.4 * np.exp(-t / 0.05)
    semis += (depth / 100) * np.sin(2 * np.pi * rate * t) * smooth((t - 0.35) / 0.6)
    ph = 2 * np.pi * np.cumsum(f * 2 ** (semis / 12)) / SR
    amps = [1, .22, .07, .025] if kind == "xiao" else [1, .45, .26, .14, .07, .035]
    tone = sum(a * np.sin((k + 1) * ph) for k, a in enumerate(amps))
    nz = rng.standard_normal(n)
    breath = bp(nz, f * 0.9, min(f * 3.5, 9000), order=3)
    breath /= np.std(breath) + 1e-9
    blev = 0.045 if kind == "xiao" else 0.025
    out = tone + blev * breath * (1 + 0.3 * np.sin(2 * np.pi * rate * t))
    if kind == "dizi":
        buzz = bp(np.tanh(2.5 * tone), 2400, 5200)
        out += 0.22 * buzz
    return out * env


def _formant_weight(fk, formants):
    w = np.zeros_like(fk, dtype=float) + 0.08
    for fc, bw, g in formants:
        w += g * np.exp(-0.5 * ((fk - fc) / bw) ** 2)
    return w


def erhu(f, dur, rng=None, glide=None, vib_cents=38, vib_rate=5.8, att=0.09, rel=0.18, swell=0.25):
    """Bowed two-string fiddle: bright bowed harmonic series, nasal body formants, bow noise,
    wide expressive vibrato and slides (glide=(semitone_offset, time, delay))."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    n = len(t)
    semis = -0.25 * np.exp(-t / 0.07)
    if glide:
        off, gt, gd = glide
        semis += off * (1 - smooth((t - gd) / max(gt, 1e-3)))
    vr = vib_rate + rng.uniform(-0.3, 0.3)
    semis += (vib_cents / 100) * np.sin(2 * np.pi * vr * t) * smooth((t - 0.18) / 0.5)
    ph = 2 * np.pi * np.cumsum(f * 2 ** (semis / 12)) / SR
    K = max(1, min(18, int(7000 / f)))
    ks = np.arange(1, K + 1)
    w = _formant_weight(ks * f, [(520, 180, 1.0), (1500, 400, 0.7), (3000, 600, 0.35)]) / ks ** 0.9
    tone = sum(w[i] * np.sin(ks[i] * ph) for i in range(K))
    bow = bp(rng.standard_normal(n), 1200, 6000)
    bow = bow / (np.std(bow) + 1e-9) * 0.016 * (1 + 1.2 * np.exp(-t / 0.06))
    env = smooth(t / att) * smooth((dur - t) / rel) * (1 + swell * np.sin(np.pi * np.clip(t / max(dur, .1), 0, 1)))
    return (tone / (np.max(np.abs(tone)) + 1e-9) + bow) * env


def choir(f, dur, rng=None, voices=6, att=0.8, rel=1.2, vowel="a"):
    """Wordless choir 'ah'/'oo': detuned voices with formant-shaped harmonics, vibrato, breath."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    fm = {"a": [(800, 120, 1.0), (1150, 140, 0.55), (2900, 260, 0.2)],
          "o": [(450, 100, 1.0), (800, 120, 0.45), (2830, 260, 0.12)]}[vowel]
    out = np.zeros(len(t))
    for v in range(voices):
        cents = rng.uniform(-12, 12)
        vr = rng.uniform(4.6, 5.6)
        semis = cents / 100 + 0.2 * np.sin(2 * np.pi * vr * t + rng.uniform(0, 6)) * smooth((t - 0.4) / 0.8)
        ph = 2 * np.pi * np.cumsum(f * 2 ** (semis / 12)) / SR
        K = max(1, min(30, int(6000 / f)))
        ks = np.arange(1, K + 1)
        w = _formant_weight(ks * f, fm) / ks ** 0.6
        out += sum(w[i] * np.sin(ks[i] * ph + rng.uniform(0, 6)) for i in range(K))
    out /= np.max(np.abs(out)) + 1e-9
    br = bp(rng.standard_normal(len(t)), 600, 3500)
    out += 0.01 * br / (np.std(br) + 1e-9)
    return out * smooth(t / att) * smooth((dur - t) / rel)


def taiko(dur=1.4, f0=95, f1=42, decay=0.55, rng=None):
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    f = f1 + (f0 - f1) * np.exp(-t / 0.06)
    body = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / decay)
    body += 0.35 * np.sin(2 * np.pi * np.cumsum(f * 1.6) / SR) * np.exp(-t / (decay * 0.4))
    m = int(0.04 * SR)
    body[:m] += 0.7 * lp(rng.standard_normal(m) * np.exp(-np.arange(m) / (0.006 * SR)), 1800)
    return body


def thunder(dur=4.0, rng=None, crack=1.0, distance=0.0):
    """Thunder: a broadband crack (skipped when distant) then a long rolling low rumble."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    n = len(t)
    rumble = lp(rng.standard_normal(n), 220 - 120 * distance, order=3)
    roll = np.abs(lp(rng.standard_normal(n), 6)) * 6 + 0.3
    env = smooth(t / (0.05 + 0.4 * distance)) * np.exp(-t / (dur * 0.35))
    out = rumble / (np.std(rumble) + 1e-9) * roll * env
    if crack and distance < 0.5:
        m = int(0.35 * SR)
        c = rng.standard_normal(m) * np.exp(-np.arange(m) / (0.06 * SR))
        c = lp(c, 6000)
        out[:m] += crack * 2.5 * c
    return out


def wind(dur, rng=None, lo=250, hi=1400, gust=0.12, howl=False):
    """Wind: noise through a slowly moving band, with gusts; howl adds a whistling resonance."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    n = len(t)
    nz = rng.standard_normal(n)
    a = bp(nz, lo, (lo + hi) / 2)
    b = bp(nz, (lo + hi) / 2, hi)
    mv = smooth(0.5 + 0.5 * lp(rng.standard_normal(n), 0.15) * 40)
    out = a * (1 - mv) + b * mv
    out /= np.std(out) + 1e-9
    g = 0.6 + gust * 8 * np.abs(lp(rng.standard_normal(n), 0.25))
    out *= g
    if howl:
        hf = 520 + 160 * lp(rng.standard_normal(n), 0.2) * 40
        h = np.sin(2 * np.pi * np.cumsum(hf) / SR) * (0.5 + 0.5 * mv)
        out += 0.15 * h
    return out


def modal(f, dur, ratios, amps, taus, beat=0.6, strike=0.25, rng=None):
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    out = np.zeros(len(t))
    for i, (r, a, tk) in enumerate(zip(ratios, amps, taus)):
        d = beat * (i + 1) * 0.5
        for s in (-1, 1):
            out += 0.5 * a * np.sin(2 * np.pi * (f * r + s * d) * t + rng.uniform(0, 6.28)) * np.exp(-t / tk)
    out *= np.clip(t / 0.001, 0, 1)
    m = min(len(t), int(0.05 * SR))
    if strike:
        nz = rng.standard_normal(m) * np.exp(-np.arange(m) / (0.008 * SR))
        out[:m] += strike * lp(nz, min(f * 6, 9000))
    fo = min(len(t), int(0.05 * SR))
    out[-fo:] *= np.linspace(1, 0, fo)
    return out


def bowl(f, dur=10, rng=None):
    return modal(f, dur, [1, 2.78, 5.41, 8.9], [1, .5, .26, .12], [9, 5, 2.6, 1.3], beat=0.7, strike=0.15, rng=rng)


def bell(f, dur=2.5, rng=None, bright=1.0):
    return modal(f, dur, [1, 2.0, 2.76, 4.07, 5.43], [1, .6 * bright, .4 * bright, .2 * bright, .1 * bright],
                 [dur * .55, dur * .35, dur * .25, dur * .15, dur * .1], beat=1.2, strike=0.1, rng=rng)


def gong(f=110, dur=6, rng=None, rise=0.03):
    """Chinese opera gong style: dense inharmonic partials, slight upward pitch bend."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    out = np.zeros(len(t))
    bend = 1 + rise * smooth(t / 0.6)
    for i in range(18):
        r = 1 + i * 0.73 + rng.uniform(-0.08, 0.08)
        a = 1 / (1 + i * 0.6)
        tk = dur * 0.5 / (1 + i * 0.25)
        ph = 2 * np.pi * np.cumsum(f * r * bend) / SR
        out += a * np.sin(ph + rng.uniform(0, 6.28)) * np.exp(-t / tk)
    out *= np.clip(t / 0.004, 0, 1)
    m = int(0.08 * SR)
    out[:m] += 0.6 * lp(rng.standard_normal(m) * np.exp(-np.arange(m) / (0.015 * SR)), 2500)
    return out


def pad(freqs, dur, att=3.0, rel=3.0, bright=0.5, rng=None):
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    out = np.zeros(len(t))
    for f in freqs:
        for c in (-7, 0, 6):
            ff = f * 2 ** (c / 1200)
            lfo = 1 + 0.15 * np.sin(2 * np.pi * rng.uniform(0.05, 0.12) * t + rng.uniform(0, 6))
            for k in range(1, 9):
                a = 1 / k ** (2.2 - bright)
                if ff * k > 6000:
                    break
                out += a * lfo * np.sin(2 * np.pi * ff * k * t + rng.uniform(0, 6.28))
    env = smooth(t / att) * smooth((dur - t) / rel)
    return out * env / (len(freqs) * 3)


def drum_low(dur=0.7, f0=115, f1=50, decay=0.32, rng=None):
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    f = f1 + (f0 - f1) * np.exp(-t / 0.04)
    out = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / decay)
    m = int(0.02 * SR)
    out[:m] += 0.5 * lp(rng.standard_normal(m) * np.exp(-np.arange(m) / (0.003 * SR)), 2500)
    return out


def drum_small(dur=0.25, rng=None):
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    tone = np.sin(2 * np.pi * 360 * t) * np.exp(-t / 0.06) + 0.5 * np.sin(2 * np.pi * 610 * t) * np.exp(-t / 0.04)
    nz = bp(rng.standard_normal(len(t)), 900, 5000) * np.exp(-t / 0.045)
    return 0.6 * tone + 0.8 * nz


def woodblock(f=920, dur=0.15, rng=None):
    t = tvec(dur)
    return (np.sin(2 * np.pi * f * t) * np.exp(-t / 0.03) + 0.4 * np.sin(2 * np.pi * f * 2.31 * t) * np.exp(-t / 0.015))


def cymbal(dur=1.2, rng=None, decay=0.35):
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    nz = hp(rng.standard_normal(len(t)), 4500) * np.exp(-t / decay)
    met = sum(np.sin(2 * np.pi * rng.uniform(3200, 9000) * t) * np.exp(-t / (decay * rng.uniform(.5, 1.2))) for _ in range(10)) / 10
    return 0.5 * nz + 0.5 * met


def noise_burst(dur, lo, hi, att=0.005, decay=0.1, rng=None, sweep=None):
    """Band-limited noise with an envelope; sweep=(lo2, hi2) moves the band over the duration."""
    rng = rng or np.random.default_rng(0)
    t = tvec(dur)
    nz = rng.standard_normal(len(t))
    if sweep:
        half = len(t) // 2
        a = bp(nz, lo, hi)
        b = bp(nz, sweep[0], sweep[1])
        w = smooth(t / dur)
        out = a * (1 - w) + b * w
    else:
        out = bp(nz, lo, hi)
    env = smooth(t / max(att, 1e-4)) * np.exp(-np.maximum(t - att, 0) / decay)
    return out / (np.std(out) + 1e-9) * env


# ------------------------------------------------------------------ mixing

class Bus:
    """Stereo bus of fixed length; add() places a mono sound at a time with gain and pan."""

    def __init__(self, dur, loop=None):
        self.x = np.zeros((2, int(round(dur * SR))))
        self.loop = loop  # loop length in s: sounds placed before 0 wrap to the end

    def add(self, sig, at, gain=1.0, pan=0.0):
        if at < 0 and self.loop:
            at += self.loop
        i = int(round(at * SR))
        if i >= self.x.shape[1] or i < 0:
            return
        j = min(self.x.shape[1], i + len(sig))
        s = sig[: j - i] * gain
        a = (pan + 1) * np.pi / 4
        self.x[0, i:j] += s * np.cos(a)
        self.x[1, i:j] += s * np.sin(a)

    def filt(self, fn, *a, **k):
        self.x = fn(self.x, *a, **k)
        return self


def reverb_ir(rt60=2.8, predelay=0.025, damp=3500, seed=7):
    rng = np.random.default_rng(seed)
    n = int(rt60 * 1.1 * SR)
    t = np.arange(n) / SR
    irs = []
    for ch in range(2):
        nz = rng.standard_normal(n)
        dark = lp(nz, damp)
        w = smooth(t / (rt60 * 0.5))
        ir = (nz * (1 - w) + dark * 1.4 * w) * np.exp(-6.91 * t / rt60)
        ir[: int(predelay * SR)] = 0
        for d, g in [(0.011, .5), (0.019, .4), (0.027, .35), (0.037, .3), (0.049, .22)]:
            k = int((predelay * 0.5 + d + ch * 0.003) * SR)
            ir[k] += g
        irs.append(ir / np.sqrt(np.sum(ir ** 2)))
    return np.array(irs)


def add_reverb(x, ir, wet=0.25):
    mono = x.mean(axis=0)
    n = x.shape[1]
    w = np.array([fftconvolve(mono, ir[c])[:n] for c in range(2)])
    return x + wet * w


def loop_wrap(x, loop_len_s):
    """Fold everything after the loop point back onto the start, so the loop is seamless."""
    L = int(round(loop_len_s * SR))
    tail = x[:, L:]
    out = x[:, :L].copy()
    m = min(tail.shape[1], L)
    out[:, :m] += tail[:, :m]
    return out


def loop_xfade(x, loop_len_s, fade_s=4.0):
    """For continuous beds rendered loop+fade long: equal-power crossfade the overrun into the start."""
    L = int(round(loop_len_s * SR))
    F = int(round(fade_s * SR))
    out = x[..., :L].copy()
    a = np.sin(np.linspace(0, np.pi / 2, F))
    out[..., :F] = out[..., :F] * a + x[..., L:L + F] * np.cos(np.linspace(0, np.pi / 2, F)) * 1.0
    return out


def chirp(f0, f1, dur, rng=None, harm=(1, .3, .1)):
    t = tvec(dur)
    f = f0 + (f1 - f0) * smooth(t / dur)
    ph = 2 * np.pi * np.cumsum(f) / SR
    s = sum(a * np.sin((k + 1) * ph) for k, a in enumerate(harm))
    return s * np.sin(np.pi * np.clip(t / dur, 0, 1)) ** 0.7


def master(x, peak_db=-1.0, hp_hz=30, lp_hz=15000, loop=False):
    """Clean master: high/low-pass and peak-normalise (no saturation). For loops the filters
    run on a circularly padded copy so the end flows into the start without a click."""
    pad_n = int(2 * SR) if loop else 0
    if loop:
        x = np.concatenate([x[:, -pad_n:], x, x[:, :pad_n]], axis=1)
    x = hp(x, hp_hz)
    x = lp(x, lp_hz)
    if loop:
        x = x[:, pad_n:-pad_n]
    return x * 10 ** (peak_db / 20) / (np.max(np.abs(x)) + 1e-9)


def loudness(x, target_rms_db=-16.0, ceiling_db=-1.0):
    """Match loudness (RMS) across a set; a soft tanh ceiling catches the peaks that rise above."""
    m = x.mean(axis=0) if x.ndim == 2 else x
    rms = np.sqrt(np.mean(m ** 2)) + 1e-12
    x = x * 10 ** (target_rms_db / 20) / rms
    c = 10 ** (ceiling_db / 20)
    return c * np.tanh(x / c)


def write_wav(path, x, peak_db=-1.0, mono=False, normalise=True):
    x = np.asarray(x, dtype=np.float64)
    if mono and x.ndim == 2:
        x = x.mean(axis=0)
    if normalise:
        x = x * 10 ** (peak_db / 20) / (np.max(np.abs(x)) + 1e-9)
    pcm = (np.clip(x, -1, 1) * 32767).astype(np.int16)
    wavfile.write(path, SR, pcm.T if pcm.ndim == 2 else pcm)
