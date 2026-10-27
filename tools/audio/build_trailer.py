"""Builds the trailer's audio (store/trailer/SCRIPT.md, storyboard): new synthesised ids and the final mixes.

  node tools/trailer/video.js cues        (writes store/trailer/video/_work/cues_30.json / cues_15.json)
  py tools/audio/build_trailer.py         (needs the game sounds built: build_sfx, build_stingers, build_ambience, build_calm)

New ids (audio/trailer/, WAV 44.1 kHz like the rest of the set):
  trl_guqin_open   one deep guqin note and a low choir swell (the hook)
  trl_breath       a soft breath in (waking in the weak body)
  trl_wind         a low breath of wind (the betrayal)
  trl_whoosh       a brush-ink whoosh (ink wipes, whip pans, the lunge)
  trl_guqin_end    the final guqin chord ringing out (end card)
  trl_plate_hit    the headline-plate impact: a low drum, a crack of noise and a sub drop (CULTIVATE, BREAK THROUGH ...)
  trl_swish        a short bright swoosh (text slams, punch-ins, glints)
  trl_whoosh_in    a reversed whoosh that swells into a cut (place it so it ends on the cut: 0.7 s long)
  trl_brush        a brush-ink stroke on paper (the calligraphy)
  trl_sparkle      a glint of high bells and shimmer (damage and Qi number pops)
  trl_ticks        a ripple of coin ticks speeding up (numbers counting up)
  trl_qi_hum       a soft qi hum: low voices, a bowl and a shimmer (the cultivation bed)
  trl_rumble       distant rolling thunder, no crack (the breakthrough bed)
  trl_crickets     night crickets (the offline night)
  trl_dawn_chime   a soft rising bell chime (dawn)
  trl_hawk_screech the Thunder Hawk's raptor scream as it bursts into colour
  trl_score_30s    the 30 s score cut to the storyboard's beats (120 bpm, D: yu mode for the fall and the fight,
                   gong mode for the lift and the end)
  trl_score_15s    the same score cut to the 15 s timeline
  trl_score_up_30s the upbeat score (the default since 2026-10-27): trap / EDM drums and an 808 under dizi, erhu and
  trl_score_up_15s guzheng, same 120 bpm grid (tools/audio/trailer_upbeat.py; drums and 808 in tools/audio/edm.py)
Then a score and the game's own sound effects are mixed at the storyboard's cue times (the cues come from
tools/trailer/timeline.js), limited, and written to store/trailer/video/audio/ (<score> = upbeat | orchestral):
  trailer_<cut>s_score_<score>.wav, _sfx_<score>.wav   the two stems (48 kHz)
  trailer_<cut>s_mix_<score>.wav                       the summed, limited mix before loudness normalisation
  trailer_<cut>s_master_<score>.wav                    -14 LUFS integrated, true peak <= -1 dBTP (ffmpeg loudnorm, 2 passes)
  trailer_<cut>s_master.wav                            a copy of the chosen score's master: what the MP4s mux

  py tools/audio/build_trailer.py [30|15 ...] [--score upbeat|orchestral|both] [--mix]
     --score   which score(s) to build and mix (default upbeat); with both, the upbeat master is the one muxed
     --mix     reuse the scores already in audio/trailer/, only remix
     --vo F    also mix a voiceover (a WAV, placed at 0 s; --vo-at T to offset it): the music and the ambience duck
               ~7 dB and the effects ~3 dB under speech -> trailer_<cut>s_master_vo.wav (the plain master is unchanged)
Every mix also writes trailer_<cut>s_me_<score>.wav: the music + effects stem (no VO) at -16 LUFS with -3 dBTP of
headroom, so a VO pass can be laid over it later; and trailer_<cut>s_amb_<score>.wav, the ambience-bed stem.
Cues marked {amb: 1} in timeline.js are ambience beds: they go to their own bus, which does not key the music's
duck (so the music keeps moving under them).
"""
import json, os, re, shutil, subprocess, sys, glob
import numpy as np
import soundfile as sf
from scipy.signal import resample_poly
from synth import *

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
A = os.path.join(ROOT, "audio")
TRL = os.path.join(A, "trailer")
WORK = os.path.join(ROOT, "store", "trailer", "video", "_work")
OUT = os.path.join(ROOT, "store", "trailer", "video", "audio")
os.makedirs(TRL, exist_ok=True)
os.makedirs(OUT, exist_ok=True)
rng = np.random.default_rng(3030)
BEAT = 0.5  # 120 bpm


def ffmpeg():
    if os.environ.get("FFMPEG"):
        return os.environ["FFMPEG"]
    base = os.path.join(os.environ.get("LOCALAPPDATA", ""), "Microsoft", "WinGet", "Packages")
    for f in glob.glob(os.path.join(base, "Gyan.FFmpeg*", "*", "bin", "ffmpeg.exe")):
        return f
    return "ffmpeg"


def save_id(name, x, peak_db=-1.0):
    p = os.path.join(TRL, name + ".wav")
    write_wav(p, x, peak_db=peak_db)
    print("  wrote", os.path.relpath(p, ROOT), f"{x.shape[-1] / SR:.2f}s")


def stereo(sig, pan=0.0):
    a = (pan + 1) * np.pi / 4
    return np.array([sig * np.cos(a), sig * np.sin(a)])


def env_fade(x, fin=0.0, fout=0.0):
    n = x.shape[-1]
    if fin > 0:
        k = min(n, int(fin * SR))
        x[..., :k] *= np.linspace(0, 1, k)
    if fout > 0:
        k = min(n, int(fout * SR))
        x[..., n - k:] *= np.linspace(1, 0, k)
    return x


# =================================================================== the new one-shots
def guqin(m, dur, **k):
    kw = dict(bright=0.32, tau=4.2, pos=0.2, noise=0.2, rng=rng)
    kw.update(k)
    return pluck(midi(m), dur, **kw)


def make_guqin_open(dur=4.0, swell_peak=2.3):
    b = Bus(dur)
    b.add(guqin(38, dur, glide=(-0.6, 0.5, 0.35), vib=(9, 4.4, 0.9)), 0.0, 0.85, -0.05)
    b.add(guqin(50, dur, bright=0.25, tau=3.5), 0.012, 0.35, 0.1)
    b.add(bowl(midi(62), dur, rng), 0.0, 0.06, 0.2)
    for m, g in ((50, 0.24), (57, 0.2), (62, 0.12)):
        c = choir(midi(m), dur, rng, voices=5, att=swell_peak, rel=1.2, vowel="o")
        b.add(c, 0.15, g, 0.0)
    x = add_reverb(b.x, reverb_ir(rt60=4.0, damp=3000), wet=0.45)
    return master(x, lp_hz=9000)


def make_breath():
    t = tvec(1.1)
    nz = noise_burst(1.1, 350, 2600, att=0.62, decay=0.22, rng=rng, sweep=(600, 3800))
    nz *= 0.75 + 0.25 * np.sin(2 * np.pi * 3.1 * t)
    x = add_reverb(stereo(lp(nz, 5000)), reverb_ir(rt60=1.2, damp=4000), wet=0.18)
    return master(x, lp_hz=6000)


def make_wind():
    d = 1.6
    w = wind(d, rng, lo=120, hi=800, gust=0.05) * smooth(tvec(d) / 0.45) * smooth((d - tvec(d)) / 0.9)
    return master(add_reverb(stereo(w), reverb_ir(rt60=1.5, damp=2500), wet=0.25), lp_hz=2500)


def make_whoosh():
    d = 0.6
    x = noise_burst(d, 250, 1400, att=0.24, decay=0.14, rng=rng, sweep=(900, 5200))
    x = np.array([np.concatenate([np.zeros(int(0.004 * SR)), x])[:len(x)], x])  # a touch of width
    return master(add_reverb(x, reverb_ir(rt60=0.9, damp=5000), wet=0.15), lp_hz=9000)


def make_guqin_end(dur=6.0):
    b = Bus(dur)
    for j, m in enumerate((38, 45, 50, 54, 57, 62)):  # D gong-mode chord, strummed low to high
        b.add(guqin(m, dur - j * 0.04, tau=4.5, bright=0.36, vib=(6, 4.2, 1.2) if j == 0 else None), j * 0.045, 0.62 - j * 0.05, -0.3 + j * 0.12)
    b.add(bell(midi(86), 4.0, rng, bright=0.5), 0.34, 0.12, 0.25)  # a flageolet harmonic over it
    b.add(bell(midi(81), 4.0, rng, bright=0.5), 0.6, 0.08, -0.2)
    for m in (50, 57, 62, 66):
        b.add(choir(midi(m), dur - 0.3, rng, voices=4, att=1.0, rel=3.0, vowel="a"), 0.2, 0.08, 0.0)
    x = add_reverb(b.x, reverb_ir(rt60=4.5, damp=3200), wet=0.45)
    return env_fade(master(x, lp_hz=10000), 0, 1.2)


rng2 = np.random.default_rng(2710)  # the livelier set draws from its own stream, so the older ids and the orchestral score stay identical


def make_plate_hit():
    """The headline plate landing: a low drum thud, a short dark crack of noise, a sub drop from 70 to 30 Hz and a
    short room. Stereo, 1.6 s."""
    d = 1.6
    t = tvec(d)
    f = 30 + 42 * np.exp(-t / 0.22)
    sub = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t / 0.55) * smooth(t / 0.003)
    thud = taiko(0.9, 120, 48, 0.25, rng2)
    crack = lp(rng2.standard_normal(len(t)), 3800) * np.exp(-t / 0.035) * smooth(t / 0.001)
    crack /= np.max(np.abs(crack)) + 1e-9
    x = 0.8 * np.tanh(1.5 * sub) + np.pad(0.55 * thud, (0, len(t) - len(thud))) + 0.38 * crack
    x = np.array([x, np.concatenate([np.zeros(int(0.003 * SR)), x])[:len(x)]])
    x = add_reverb(x, reverb_ir(rt60=0.8, damp=3500), wet=0.14)
    return master(x, hp_hz=22, lp_hz=12000)


def make_swish():
    d = 0.32
    x = noise_burst(d, 1200, 4500, att=0.1, decay=0.06, rng=rng2, sweep=(3000, 11000))
    x = np.array([x, np.concatenate([np.zeros(int(0.003 * SR)), x])[:len(x)]])
    return master(add_reverb(x, reverb_ir(rt60=0.6, damp=7000), wet=0.12), lp_hz=14000)


def make_whoosh_in():
    """A reversed whoosh: it swells over 0.7 s and stops dead (put its end on the cut)."""
    d = 0.7
    x = noise_burst(d, 300, 2200, att=0.02, decay=0.22, rng=rng2, sweep=(1200, 7000))
    x = add_reverb(np.array([x, x]), reverb_ir(rt60=1.0, damp=5000), wet=0.3)[:, :int(d * SR)]
    x = x[:, ::-1].copy()
    x[:, -int(0.004 * SR):] *= np.linspace(1, 0, int(0.004 * SR))
    return master(x, lp_hz=12000)


def make_brush():
    """A loaded brush dragged across paper: a band of noise with a fibrous flutter, swelling then lifting off."""
    d = 0.42
    t = tvec(d)
    nz = rng2.standard_normal(len(t))
    fib = 1 + 0.6 * lp(rng2.standard_normal(len(t)), 90) / 0.1
    x = bp(nz, 700, 5200) * np.clip(fib, 0.2, 2.2)
    env = smooth(t / 0.04) * np.exp(-np.maximum(t - 0.12, 0) / 0.12)
    x = x / (np.std(x) + 1e-9) * env
    x = np.array([x, np.concatenate([np.zeros(int(0.002 * SR)), x])[:len(x)]])
    return master(add_reverb(x, reverb_ir(rt60=0.5, damp=6000), wet=0.1), lp_hz=11000)


def make_sparkle():
    d = 0.9
    b = Bus(d)
    for j, m in enumerate((96, 103, 100, 108)):
        b.add(bell(midi(m), 0.8, rng2, bright=0.7), j * 0.035, 0.32 - j * 0.04, -0.4 + j * 0.27)
    sh = hp(rng2.standard_normal(int(d * SR)), 7000) * np.exp(-tvec(d) / 0.15) * smooth(tvec(d) / 0.01)
    b.add(sh / (np.std(sh) + 1e-9) * 0.05, 0.0, 1.0, 0.0)
    return master(add_reverb(b.x, reverb_ir(rt60=1.0, damp=9000), wet=0.25), lp_hz=16000)


def make_ticks(n=12, d=0.75):
    """A ripple of coin ticks that speeds up and rises a little (a number counting up)."""
    b = Bus(d + 0.2)
    ts = d * (np.linspace(0, 1, n) ** 0.75)
    for j, at in enumerate(ts):
        f = 2600 * 2 ** (j / n * 0.5)
        w_, b_ = woodblock(f, 0.06, rng2), bell(f * 1.5, 0.12, rng2, bright=0.5)
        tk = np.pad(w_ * 0.5, (0, max(0, len(b_) - len(w_)))) + np.pad(b_ * 0.25, (0, max(0, len(w_) - len(b_))))
        b.add(tk, at, 0.4 + 0.3 * j / n, -0.3 if j % 2 else 0.3)
    return master(b.x, lp_hz=14000)


def make_qi_hum(d=3.2):
    b = Bus(d)
    for m, g in ((38, 0.5), (45, 0.35), (50, 0.25)):
        b.add(choir(midi(m), d, rng2, voices=4, att=0.6, rel=0.8, vowel="o"), 0.0, g * 0.5, 0.0)
    b.add(bowl(midi(62), d, rng2), 0.05, 0.05, 0.2)
    t = tvec(d)
    sh = sum(np.sin(2 * np.pi * f * t + rng2.uniform(0, 6)) * (0.5 + 0.5 * np.sin(2 * np.pi * r * t)) for f, r in ((1760, 0.7), (2217, 0.9), (2637, 1.3))) / 3
    b.add(sh * smooth(t / 0.5) * smooth((d - t) / 0.6) * 0.04, 0.0, 1.0, 0.0)
    return master(add_reverb(b.x, reverb_ir(rt60=2.5, damp=4000), wet=0.35), lp_hz=9000)


def make_rumble(d=3.2):
    x = thunder(d, rng2, crack=0.0, distance=0.8)
    x *= smooth(tvec(d) / 0.4) * smooth((d - tvec(d)) / 0.6)
    y = thunder(d, rng2, crack=0.0, distance=0.9)
    return master(np.array([x, 0.7 * x + 0.3 * y]), hp_hz=25, lp_hz=1500)


def make_crickets(d=1.8):
    t = tvec(d)
    out = np.zeros((2, len(t)))
    for c, (f, rate, ph, pan) in enumerate(((4400, 2.6, 0.0, -0.5), (4700, 3.1, 0.4, 0.45), (4100, 2.2, 0.7, 0.1))):
        gate = (np.sin(2 * np.pi * rate * t + ph * 6) > 0.35).astype(float)
        gate = lp(gate, 40)
        pulse = 0.5 + 0.5 * np.sin(2 * np.pi * 32 * t)
        s = np.sin(2 * np.pi * f * t) * pulse * np.clip(gate, 0, 1)
        out += stereo(s * 0.3, pan)
    out *= smooth(t / 0.3) * smooth((d - t) / 0.4)
    return master(add_reverb(out, reverb_ir(rt60=1.2, damp=7000), wet=0.3), lp_hz=12000)


def make_dawn_chime():
    b = Bus(2.2)
    for j, m in enumerate((74, 78, 81, 86, 90)):  # D major pentatonic rising (the gong mode)
        b.add(bell(midi(m), 1.8, rng2, bright=0.6), j * 0.09, 0.3, -0.4 + 0.2 * j)
    return master(add_reverb(b.x, reverb_ir(rt60=2.0, damp=7000), wet=0.35), lp_hz=15000)


def make_hawk_screech():
    """A raptor's scream: a harsh harmonic tone that jumps up and slides down (keee-arr), with a rasp, doubled an
    octave below for size, in a big room."""
    d = 1.15
    t = tvec(d)
    f = 2300 + 900 * smooth(t / 0.06) - 1500 * smooth((t - 0.18) / 0.8)
    f *= 1 + 0.02 * np.sin(2 * np.pi * 37 * t)
    ph = 2 * np.pi * np.cumsum(f) / SR
    tone = sum((0.8 ** k) * np.sin((k + 1) * ph) for k in range(6))
    rasp = 1 + 0.5 * np.sin(2 * np.pi * 95 * t) * (0.5 + 0.5 * np.sin(2 * np.pi * 7 * t))
    nz = bp(rng2.standard_normal(len(t)), 1800, 6000) * 0.25
    env = smooth(t / 0.025) * np.exp(-np.maximum(t - 0.25, 0) / 0.35) * smooth((d - t) / 0.08)
    hi = (tone * rasp / 3 + nz) * env
    ph2 = 2 * np.pi * np.cumsum(f / 2) / SR
    lo = sum((0.7 ** k) * np.sin((k + 1) * ph2) for k in range(5)) / 3 * env * rasp
    x = np.tanh(1.4 * (hi + 0.55 * lo))
    x = np.array([x, np.concatenate([np.zeros(int(0.007 * SR)), x])[:len(x)]])
    return master(add_reverb(x, reverb_ir(rt60=1.8, damp=5000), wet=0.3), hp_hz=200, lp_hz=11000)


# =================================================================== the score
YU = [38, 41, 43, 45, 48, 50, 53, 55, 57, 60, 62, 65, 67, 69, 72, 74, 77, 79, 81, 84, 86]  # D F G A C
GONG = [38, 40, 42, 45, 47, 50, 52, 54, 57, 59, 62, 64, 66, 69, 71, 74, 76, 78, 81, 83, 86]  # D E F# A B


class Score:
    def __init__(self, dur):
        self.dur = dur
        self.b = {k: Bus(dur + 6) for k in ("drum", "tone", "choir", "fx", "open", "end")}

    def add(self, bus, sig, at, gain, pan=0.0):
        if at < self.dur + 6:
            self.b[bus].add(sig, at, gain, pan)

    # instruments
    def taiko(self, at, g=0.8, big=False, pan=0.0):
        self.add("drum", taiko(2.0 if big else 1.2, 90 if not big else 82, 38 if not big else 32, 0.9 if big else 0.45, rng), at, g, pan)

    def small(self, at, g=0.25, pan=0.15):
        self.add("drum", drum_small(0.25, rng), at, g, pan)

    def roll(self, t0, t1, g0=0.08, g1=0.35, step=1 / 16):
        n = int((t1 - t0) / step)
        for k in range(n):
            self.small(t0 + k * step, g0 + (g1 - g0) * k / max(1, n - 1), 0.25 if k % 2 else -0.25)

    def cymbal_swell(self, t_end, dur, g=0.18):
        c = cymbal(dur, rng, decay=dur * 0.5)[::-1].copy()
        self.add("fx", c, t_end - dur, g, 0.0)

    def crash(self, at, g=0.3):
        self.add("drum", cymbal(2.2, rng, decay=0.8), at, g, -0.15)

    def gongh(self, at, g=0.45, f=72):
        self.add("drum", gong(f, 5.0, rng, rise=0.03), at, g, 0.0)

    def zheng(self, m, at, g=0.35, pan=-0.2, dur=1.8, bright=0.7):
        self.add("tone", pluck(midi(m), dur, bright=bright, tau=1.4, pos=0.13, rng=rng), at, g, pan)

    def pipa(self, m, at, g=0.25, pan=0.3):
        self.add("tone", pluck(midi(m), 0.35, bright=0.9, tau=0.16, pos=0.09, noise=0.2, rng=rng), at, g, pan)

    def bass(self, m, at, g=0.55, dur=0.7):
        self.add("tone", lp(pluck(midi(m), dur, bright=0.45, tau=0.45, pos=0.2, rng=rng), 900), at, g, 0.0)

    def chord(self, ms, at, dur, g=0.1, vowel="a", att=0.4, rel=0.8):
        for m in ms:
            self.add("choir", choir(midi(m), dur, rng, voices=4, att=att, rel=rel, vowel=vowel), at, g, 0.0)

    def padc(self, ms, at, dur, g=0.3, att=0.6, rel=0.8, bright=0.4):
        self.add("choir", pad([midi(m) for m in ms], dur, att=att, rel=rel, bright=bright, rng=rng), at, g, 0.0)

    def erhu(self, m, at, dur, g=0.3, glide=None, pan=0.15):
        self.add("tone", lp(erhu(midi(m), dur, rng, glide=glide, vib_cents=36, vib_rate=6.0, att=0.06, swell=0.3), 7000), at, g, pan)

    def dizi(self, m, at, dur, g=0.3, pan=0.2):
        self.add("tone", lp(flute(midi(m), dur, "dizi", rng, swell=0.15), 8500), at, g, pan)

    def gliss(self, notes, t_end, g=0.3, step=0.035, pan=-0.1):
        for j, m in enumerate(notes):
            self.zheng(m, t_end - len(notes) * step + j * step, g + j * 0.015, pan, 1.6, 0.75)

    def mix(self, cuts=()):
        d = self.b["drum"].x
        t = self.b["tone"].x
        c = self.b["choir"].x
        f = self.b["fx"].x
        o = self.b["open"].x + self.b["end"].x
        tone = add_reverb(t + c * 1.0, reverb_ir(rt60=2.6, damp=4200), wet=0.3)
        drum = add_reverb(d, reverb_ir(rt60=1.6, damp=3000), wet=0.18)
        x = tone + drum + f + o
        return x


def groove(S, t0, t1, heavy=True, g=0.75):
    """The battle groove: taiko on the beat pattern (0, .75, 1.5, 2, 3, 3.5 of a 4-beat bar), small drums on 2 and 4."""
    bar = 4 * BEAT
    t = t0
    while t < t1 - 1e-6:
        for b in ((0, 0.75, 1.5, 2, 3, 3.5) if heavy else (0, 2)):
            at = t + b * BEAT
            if at < t1 - 1e-6:
                S.taiko(at, g if b in (0, 2) else g * 0.62, pan=rng.uniform(-.15, .15))
        for b in (1, 3):
            if t + b * BEAT < t1 - 1e-6:
                S.small(t + b * BEAT, 0.42 if heavy else 0.22)
        t += bar


def ostinato(S, t0, t1, roots, g=0.24, top=None):
    """Pipa tremolo (16ths) on a chord tone over a plucked bass line; roots change every 2 beats."""
    k = 0
    t = t0
    while t < t1 - 1e-6:
        r = roots[(k // 4) % len(roots)]
        for e in range(4):
            at = t + e * BEAT / 4
            if at < t1 - 1e-6:
                S.pipa((top or r + 24) + (0 if e % 4 else 0), at, g * (1.0 if e == 0 else 0.6))
        if k % 2 == 0:
            S.bass(r, t, 0.6)
        t += BEAT
        k += 1


def score30():
    S = Score(30.0)
    # A · the hook: the guqin note, the choir swells to 2.3 and the music cuts out at 3.0
    op = make_guqin_open(3.6, 2.3)
    S.b["open"].x[:, :op.shape[1]] += op * 0.9
    S.add("fx", bowl(midi(74), 2.0, rng), 1.5, 0.05, 0.3)
    # B · silence after the shatter; a reversed swell pulls into the first drum at 6.0
    S.cymbal_swell(6.0, 1.2, 0.14)
    S.add("fx", choir(midi(50), 1.0, rng, voices=4, att=0.9, rel=0.05, vowel="o"), 5.0, 0.12, 0.0)
    # C · "But I remember everything": two great drums
    S.taiko(6.0, 1.0, big=True)
    S.add("tone", guqin(38, 3.0, bright=0.4), 6.0, 0.55, 0.0)
    S.padc([38, 45, 50, 53], 6.0, 2.2, 0.22, att=0.2, rel=1.0, bright=0.3)
    S.taiko(6.5, 0.8)
    # D · cultivate: a rising guzheng arpeggio, then the time-lapse doubles it
    arp = [50, 53, 55, 57, 60, 62, 65, 67]
    for k in range(12):
        S.zheng(arp[k % 8] + (12 if k >= 8 else 0), 7.0 + k * BEAT / 2, 0.3 + 0.01 * k, -0.25 + 0.05 * (k % 4))
    for b in range(3):
        S.taiko(7.0 + b * 2 * BEAT, 0.55)
        S.small(7.5 + b * 2 * BEAT, 0.16)
    S.padc([38, 45, 50, 57], 7.0, 1.7, 0.18, att=0.3, rel=0.5)
    up = [57, 60, 62, 65, 67, 69, 72, 74, 77, 79, 81, 84]
    for k in range(24):
        S.zheng(up[k % 12] - (12 if k < 12 else 0), 8.5 + k * BEAT / 4, 0.24 + 0.006 * k, 0.3 - 0.05 * (k % 4), 1.2, 0.8)
    for b in range(3):
        S.taiko(8.5 + b * 2 * BEAT, 0.6)
    S.chord([50, 57, 62], 8.5, 1.7, 0.08, att=1.2, rel=0.2)
    S.roll(9.25, 10.0, 0.06, 0.32)
    S.cymbal_swell(10.0, 0.9, 0.16)
    # F · the breakthrough: tribulation drums, rising choir, each seal a hit; resolve to gong mode at 金丹
    S.taiko(10.0, 0.9, big=True)
    S.crash(10.0, 0.22)
    for t in np.arange(10.0, 12.25, 2 * BEAT):
        for b in (0, 0.75, 1.5):
            if t + b * BEAT < 12.25:
                S.taiko(t + b * BEAT, 0.62 if b == 0 else 0.42)
    for i, (ch, at) in enumerate((([50, 53, 57], 10.0), ([48, 53, 57], 10.5), ([46, 50, 53], 11.0), ([48, 52, 55], 11.5))):
        S.chord(ch, at, 0.75 if i < 3 else 0.9, 0.1 + 0.02 * i, att=0.15, rel=0.3)
    for i, at in enumerate((10.25, 10.75, 11.25, 11.75)):
        S.taiko(at, 0.85 + 0.03 * i)
    S.erhu(57, 10.0, 1.2, 0.22, glide=(-2, 0.4, 0.0))
    S.erhu(62, 11.2, 1.1, 0.26, glide=(-2, 0.3, 0.0))
    S.roll(11.75, 12.25, 0.1, 0.4, 1 / 24)
    S.cymbal_swell(12.25, 1.0, 0.2)
    S.taiko(12.25, 1.0, big=True)
    S.gongh(12.25, 0.4, 78)
    S.crash(12.25, 0.3)
    S.chord([50, 54, 57, 62, 66], 12.25, 1.6, 0.11, att=0.08, rel=0.8)
    S.gliss(GONG[5:16], 12.6, 0.24)
    # H · the battle: the groove, pipa tremolo, bass, an erhu hook
    groove(S, 13.0, 17.0, True, 0.72)
    ostinato(S, 13.0, 17.0, [38, 38, 36, 36, 34, 34, 33, 33], 0.2, None)
    hook = [(69, 1), (72, 0.5), (74, 0.5), (72, 1), (69, 1), (67, 1.5), (65, 0.5), (67, 1), (69, 1)]
    t = 13.0
    for m, bt in hook:
        S.erhu(m, t, bt * BEAT + 0.08, 0.2)
        t += bt * BEAT
    S.crash(13.0, 0.25)
    S.chord([50, 57, 62], 15.0, 2.0, 0.07, att=0.3, rel=0.6)
    S.crash(15.0, 0.18)
    # I · the boss entrance: the stinger carries it; the score keeps a low drone at about 20 %
    S.padc([26, 38, 45], 16.9, 2.8, 0.16, att=0.25, rel=0.6, bright=0.2)
    # J · the boss: heavy drums from the gong tail to the clash at 21.1
    groove(S, 19.5, 21.1, True, 0.8)
    ostinato(S, 19.5, 21.1, [39, 39, 38, 38], 0.22, 63)
    S.erhu(63, 19.5, 0.8, 0.2, glide=(-2, 0.3, 0.0))
    S.erhu(62, 20.3, 0.75, 0.22)
    S.roll(20.6, 21.1, 0.1, 0.42, 1 / 24)
    S.cymbal_swell(21.1, 0.6, 0.2)
    S.taiko(21.1, 1.0, big=True)
    S.crash(21.1, 0.32)
    S.padc([38, 45, 50, 57], 21.25, 1.0, 0.16, att=0.25, rel=0.4, bright=0.35)
    # L · the lift: gong mode opens out, guzheng gliss, dizi melody, choir, lighter drums, bells at the dawn
    S.gliss(GONG[4:17], 22.0, 0.26)
    S.padc([38, 50, 54, 57, 62], 22.0, 3.1, 0.2, att=0.3, rel=0.8, bright=0.5)
    S.chord([62, 66, 69], 22.0, 3.0, 0.07, att=0.5, rel=0.6)
    groove(S, 22.0, 24.75, False, 0.55)
    for k, (m, bt) in enumerate([(74, 1), (76, 1), (78, 2), (81, 1.5), (78, 0.5)]):
        pass
    t = 22.0
    for m, bt in [(74, 1), (76, 1), (78, 2), (81, 1.5), (78, 0.5)]:
        S.dizi(m, t, bt * BEAT + 0.12, 0.22)
        t += bt * BEAT
    for j, m in enumerate((86, 90, 93)):
        S.add("fx", bell(midi(m), 2.0, rng), 23.5 + j * 0.08, 0.07, -0.3 + j * 0.3)
    for k in range(10):
        S.zheng(GONG[8 + (k % 6)], 23.5 + k * BEAT / 2, 0.2, 0.25)
    S.roll(24.5, 25.0, 0.08, 0.34, 1 / 24)
    S.cymbal_swell(25.15, 1.0, 0.2)
    # N · the end card: a great drum under the gong (map_gong), the final guqin chord rings out
    S.taiko(25.2, 1.0, big=True)
    end = make_guqin_end(5.2)
    i0 = int(25.25 * SR)
    S.b["end"].x[:, i0:i0 + end.shape[1]] += end * 0.95
    S.padc([38, 45, 50, 54, 57], 25.2, 4.8, 0.14, att=0.4, rel=2.2, bright=0.35)
    x = S.mix()
    x = x[:, :int(30.0 * SR)]
    # the music cuts out at 3.0 (tail and all), and comes back with the swell from ~4.8
    gate = np.ones(x.shape[1])
    a, b = int(3.0 * SR), int(4.8 * SR)
    gate[a:a + int(0.05 * SR)] = np.linspace(1, 0, int(0.05 * SR))
    gate[a + int(0.05 * SR):b] = 0
    # the boss entrance: duck to ~20 % from 17.0 to the gong tail, back up by 19.5
    tt = np.arange(x.shape[1]) / SR
    duck = 1 - 0.8 * smooth((tt - 16.95) / 0.15) * (1 - smooth((tt - 19.3) / 0.25))
    x = x * gate * duck
    x = env_fade(x, 0, 1.2)
    return master(x, lp_hz=15000)


def score15():
    S = Score(15.0)
    op = make_guqin_open(2.4, 1.2)
    S.b["open"].x[:, :op.shape[1]] += op * 0.9
    S.cymbal_swell(3.5, 0.9, 0.14)
    S.add("fx", choir(midi(50), 0.8, rng, voices=4, att=0.7, rel=0.05, vowel="o"), 2.7, 0.12, 0.0)
    S.taiko(3.5, 1.0, big=True)
    S.add("tone", guqin(38, 2.5, bright=0.4), 3.5, 0.55, 0.0)
    S.padc([38, 45, 50, 53], 3.5, 1.6, 0.22, att=0.2, rel=0.8, bright=0.3)
    S.taiko(4.0, 0.75)
    S.taiko(4.5, 0.8)
    S.roll(4.6, 5.0, 0.06, 0.3)
    # breakthrough: seals 5.22 5.56 5.9, 筑基 6.6, 金丹 7.0
    S.taiko(5.0, 0.9, big=True)
    for t in np.arange(5.0, 7.0, 2 * BEAT):
        for b in (0, 0.75, 1.5):
            if t + b * BEAT < 7.0:
                S.taiko(t + b * BEAT, 0.6 if b == 0 else 0.4)
    for i, (ch, at) in enumerate((([50, 53, 57], 5.0), ([48, 53, 57], 5.5), ([46, 50, 53], 6.0), ([48, 52, 55], 6.5))):
        S.chord(ch, at, 0.75 if i < 3 else 0.6, 0.1 + 0.02 * i, att=0.15, rel=0.3)
    for at in (5.22, 5.56, 5.9, 6.6):
        S.taiko(at, 0.85)
    S.erhu(57, 5.0, 1.2, 0.22, glide=(-2, 0.4, 0.0))
    S.erhu(62, 6.1, 0.9, 0.26, glide=(-2, 0.3, 0.0))
    S.roll(6.6, 7.0, 0.1, 0.4, 1 / 24)
    S.cymbal_swell(7.0, 0.9, 0.2)
    S.taiko(7.0, 1.0, big=True)
    S.gongh(7.0, 0.4, 78)
    S.crash(7.0, 0.3)
    S.chord([50, 54, 57, 62, 66], 7.0, 1.3, 0.11, att=0.08, rel=0.7)
    S.gliss(GONG[5:16], 7.35, 0.24)
    # boss: the stinger (trimmed to start 0.8 s in) carries 8.0-9.5; drums to the clash at 11.0
    S.padc([26, 38, 45], 7.9, 2.0, 0.16, att=0.25, rel=0.5, bright=0.2)
    groove(S, 9.5, 11.0, True, 0.8)
    ostinato(S, 9.5, 11.0, [39, 39, 38, 38], 0.22, 63)
    S.roll(10.5, 11.0, 0.1, 0.42, 1 / 24)
    S.cymbal_swell(11.0, 0.6, 0.2)
    S.taiko(11.0, 1.0, big=True)
    S.crash(11.0, 0.32)
    S.padc([38, 45, 50, 57], 11.15, 0.9, 0.16, att=0.2, rel=0.4, bright=0.35)
    S.roll(11.6, 12.0, 0.08, 0.3, 1 / 24)
    S.gliss(GONG[4:15], 12.1, 0.22)
    S.taiko(12.1, 1.0, big=True)
    end = make_guqin_end(4.0)
    i0 = int(12.15 * SR)
    S.b["end"].x[:, i0:i0 + end.shape[1]] += end * 0.95
    S.padc([38, 45, 50, 54, 57], 12.1, 2.9, 0.14, att=0.3, rel=1.6, bright=0.35)
    x = S.mix()[:, :int(15.0 * SR)]
    tt = np.arange(x.shape[1]) / SR
    gate = np.ones(x.shape[1])
    a, b = int(1.6 * SR), int(2.6 * SR)
    gate[a:a + int(0.05 * SR)] = np.linspace(1, 0, int(0.05 * SR))
    gate[a + int(0.05 * SR):b] = 0
    duck = 1 - 0.8 * smooth((tt - 7.95) / 0.12) * (1 - smooth((tt - 9.45) / 0.2))
    x = env_fade(x * gate * duck, 0, 0.9)
    return master(x, lp_hz=15000)


# =================================================================== the sfx mix
def load_id(name):
    if name.startswith("trl_"):
        p = os.path.join(TRL, name + ".wav")
    else:
        p = None
        for d in ("sfx", "stingers", "ambience", "music", "m0"):
            q = os.path.join(A, d, name + ".wav")
            if os.path.exists(q):
                p = q
                break
    if not p or not os.path.exists(p):
        raise FileNotFoundError(name)
    x, sr = sf.read(p, always_2d=True)
    x = x.T
    if sr != SR:
        x = resample_poly(x, SR, sr, axis=1)
    if x.shape[0] == 1:
        x = np.vstack([x, x])
    return x


def place(bus, x, at, db, pan, o):
    rate = o.get("rate", 1.0)
    if rate != 1.0:  # tape-style speed change (pitch and length together)
        n = x.shape[1]
        src = np.arange(0, n - 1, rate)
        x = np.array([np.interp(src, np.arange(n), ch) for ch in x])
    if o.get("from"):
        x = x[:, int(o["from"] * SR):]
    if o.get("len"):
        x = x[:, :int(o["len"] * SR)].copy()
    x = env_fade(x.copy(), o.get("fin", 0.0), o.get("fout", 0.0))
    g = 10 ** (db / 20)
    a = (pan + 1) * np.pi / 4
    m = np.array([np.cos(a), np.sin(a)]) * np.sqrt(2)  # equal power, 0 dB at centre
    i = int(round(at * SR))
    j = min(bus.shape[1], i + x.shape[1])
    if i < bus.shape[1]:
        bus[0, i:j] += x[0, :j - i] * g * m[0]
        bus[1, i:j] += x[1, :j - i] * g * m[1]


def limiter(x, ceil_db=-1.4, look=0.005, rel=0.12):
    """A smooth look-ahead peak limiter on true peaks (4x oversampled): the gain dips ahead of each peak (5 ms),
    recovers over the release, and is smoothed so it never clicks; a soft ceiling catches what is left."""
    c = 10 ** (ceil_db / 20)
    over = resample_poly(x, 4, 1, axis=1)
    peak = np.max(np.abs(over), axis=0)[: x.shape[1] * 4].reshape(-1, 4).max(axis=1)
    L = int(look * SR)
    pk = np.lib.stride_tricks.sliding_window_view(np.concatenate([peak, np.zeros(L)]), L + 1).max(axis=1)  # the peak ahead
    want = np.minimum(1.0, c / np.maximum(pk, 1e-9))
    g = np.empty_like(want)
    a = np.exp(-1 / (rel * SR))
    cur = 1.0
    for k in range(len(want)):  # instant attack (the window looks ahead), exponential release
        w = want[k]
        cur = w if w < cur else a * cur + (1 - a) * w
        g[k] = cur
    h = L // 2
    g = np.convolve(np.concatenate([np.full(h, g[0]), g, np.full(h, g[-1])]), np.ones(h * 2 + 1) / (h * 2 + 1), mode="valid")
    y = x * g
    return c * np.tanh(y / c * 0.98) / 0.98


def lufs(x):
    """Integrated loudness (EBU R128) of a 44.1 kHz stereo array, measured by ffmpeg."""
    p = os.path.join(WORK, "_lufs_tmp.wav")
    sf.write(p, x.T.astype(np.float32), SR, subtype="FLOAT")
    r = subprocess.run([ffmpeg(), "-hide_banner", "-nostats", "-i", p, "-af", "ebur128=peak=true", "-f", "null", "-"], capture_output=True, text=True)
    os.remove(p)
    return float(re.findall(r"I:\s+(-?[\d.]+) LUFS", r.stderr)[-1])


def to48(x):
    return resample_poly(x, 160, 147, axis=1)


def loudnorm(src, dst, target=-14.2, tp=-1.0):  # -14.2 lands at -14.0 on the final measure
    ff = ffmpeg()
    r = subprocess.run([ff, "-hide_banner", "-nostats", "-i", src, "-af", f"loudnorm=I={target}:TP={tp}:LRA=11:print_format=json", "-f", "null", "-"],
                       capture_output=True, text=True)
    m = json.loads(re.search(r"\{[^{}]*\"input_i\"[^{}]*\}", r.stderr, re.S).group(0))
    af = (f"loudnorm=I={target}:TP={tp}:LRA=11:measured_I={m['input_i']}:measured_TP={m['input_tp']}:measured_LRA={m['input_lra']}"
          f":measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true:print_format=json")
    r = subprocess.run([ff, "-hide_banner", "-nostats", "-y", "-i", src, "-af", af, "-ar", "48000", "-c:a", "pcm_s24le", dst], capture_output=True, text=True)
    m2 = json.loads(re.search(r"\{[^{}]*\"output_i\"[^{}]*\}", r.stderr, re.S).group(0))
    return m, m2


def _follow(key, att, rel):
    out = np.empty_like(key)
    a, r = np.exp(-1 / (att * SR)), np.exp(-1 / (rel * SR))
    cur = 0.0
    for i, v in enumerate(key):
        cur = a * cur + (1 - a) * v if v > cur else r * cur + (1 - r) * v
        out[i] = cur
    return out


def sfx_duck(sfx, thr_db=-26.0, max_db=8.0):
    """Gain for the music under the effects, so hits punch through the dense upbeat score. Keyed on the effects
    above 150 Hz (thunder rumbles do not hold it down): the attack of each hit (fast envelope over slow) pulls the
    music down by up to 6 dB for ~0.15 s; sustained effects (the gong, ambiences) only by up to 2.5 dB, so the
    music keeps moving under them."""
    key = np.max(np.abs(hp(sfx, 150)), axis=0)
    fast, slow = _follow(key, 0.001, 0.04), _follow(key, 0.06, 0.4)
    trans = _follow(np.maximum(fast - slow, 0), 0.002, 0.15)
    db = lambda e: 20 * np.log10(e + 1e-9)
    gr = np.clip((db(trans) - thr_db) * 0.6, 0, 6.0) + np.clip((db(slow) - thr_db) * 0.25, 0, 2.5)
    return 10 ** (-np.minimum(gr, max_db) / 20)


def vo_duck(vo, depth_db):
    """Gain for a bus under a voiceover: follows the speech envelope (20 ms attack, 350 ms release) and dips by up
    to depth_db while someone is speaking."""
    key = _follow(np.max(np.abs(vo), axis=0), 0.02, 0.35)
    on = np.clip((20 * np.log10(key + 1e-9) + 45) / 10, 0, 1)  # 0 below -45 dBFS, fully on from -35 dBFS
    return 10 ** (-depth_db * on / 20)


def build_mix(cut, score, kind="orchestral", vo=None):
    cfg = json.load(open(os.path.join(WORK, f"cues_{cut}.json"), encoding="utf-8"))
    n = int(cfg["dur"] * SR)
    sfx = np.zeros((2, n))
    amb = np.zeros((2, n))
    cache = {}
    for c in cfg["cues"]:
        if (c.get("up") or c.get("amb")) and kind != "upbeat":
            continue  # the livelier cues and ambience beds belong to the upbeat mix (the orchestral one is left as it was)
        if c.get("orch") and kind == "upbeat":
            continue
        if c["id"] not in cache:
            cache[c["id"]] = load_id(c["id"])
        trim = UP_SFX_TRIM.get(c["id"], 0.0) if kind == "upbeat" else 0.0
        place(amb if c.get("amb") else sfx, cache[c["id"]], c["t"], c["db"] + trim, c["pan"], c)
    sc = np.zeros((2, n))
    sc[:, :min(n, score.shape[1])] = score[:, :n]
    if kind == "upbeat":
        # the dense score sits lower and ducks under each hit; the effects ride on top
        sc *= 10 ** (UP_SCORE_DB / 20)
        sfx *= 10 ** (UP_SFX_DB / 20)
        amb *= 10 ** (UP_SFX_DB / 20)
        sc = sc * sfx_duck(sfx)
    else:
        # balance: the score sits about 6 dB under full scale, the effects on top of it
        sc *= 10 ** (-7.0 / 20)
        sfx *= 10 ** (-3.0 / 20)
    mix = env_fade(sc + sfx + amb, 0.004, 0.25)
    # bring the mix close to -14 LUFS here (the limiter holds the true peaks), so loudnorm's last step stays linear
    pre = -14.2 - lufs(limiter(mix, -1.4))
    for _ in range(2):
        lim = limiter(mix * 10 ** (pre / 20), -1.4)
        pre += -14.2 - lufs(lim)
    lim = limiter(mix * 10 ** (pre / 20), -1.4)
    # the M&E stem (music + effects, no VO) at about -16 LUFS with -3 dBTP of headroom, for a VO pass later
    me = limiter(mix * 10 ** ((pre - 2.0) / 20), -3.0)
    sf.write(os.path.join(OUT, f"trailer_{cut}s_me_{kind}.wav"), to48(me).T.astype(np.float32), 48000, subtype="FLOAT")
    for name, x in (("score", sc), ("sfx", sfx), ("amb", amb)):
        sf.write(os.path.join(OUT, f"trailer_{cut}s_{name}_{kind}.wav"), to48(x).T.astype(np.float32), 48000, subtype="FLOAT")
    mp = os.path.join(OUT, f"trailer_{cut}s_mix_{kind}.wav")
    sf.write(mp, to48(lim).T.astype(np.float32), 48000, subtype="FLOAT")
    print(f"  mix {cut}s {kind}: raw peak {20 * np.log10(np.max(np.abs(mix))):.1f} dBFS, gain {pre:+.1f} dB into the limiter")
    # the balance over time: score vs effects, 0.5 s windows (dB RMS)
    w = int(0.5 * SR)
    row = lambda x: [20 * np.log10(np.sqrt(np.mean(x[:, i:i + w] ** 2)) + 1e-9) for i in range(0, n - w + 1, w)]
    rs, rx = row(sc), row(sfx)
    print("   t   " + " ".join(f"{i * .5:5.1f}" for i in range(len(rs))))
    print("  score" + " ".join(f"{v:5.0f}" for v in rs))
    print("  sfx  " + " ".join(f"{v:5.0f}" for v in rx))
    target = -14.2  # -14.2 usually lands at -14.0; if it misses by more than 0.05 LU, aim again
    for _ in range(3):
        m, m2 = loudnorm(mp, os.path.join(OUT, f"trailer_{cut}s_master_{kind}.wav"), target)
        miss = -14.0 - float(m2["output_i"])
        if abs(miss) <= 0.05:
            break
        target += miss
    print(f"  master {cut}s {kind}: in {m['input_i']} LUFS / {m['input_tp']} dBTP -> out {m2['output_i']} LUFS / {m2['output_tp']} dBTP, LRA {m2['output_lra']} ({m2['normalization_type']})")
    if vo is not None:
        # the VO bus: music and ambience duck ~7 dB, effects ~3 dB under speech; the VO sits on top
        v = np.zeros((2, n))
        v[:, :min(n, vo.shape[1])] = vo[:, :n]
        vmix = env_fade(sc * vo_duck(v, 7.0) + amb * vo_duck(v, 7.0) + sfx * vo_duck(v, 3.0) + v * 10 ** (VO_DB / 20), 0.004, 0.25)
        pv = -14.2 - lufs(limiter(vmix, -1.4))
        lv = limiter(vmix * 10 ** (pv / 20), -1.4)
        vp = os.path.join(OUT, f"trailer_{cut}s_mix_vo.wav")
        sf.write(vp, to48(lv).T.astype(np.float32), 48000, subtype="FLOAT")
        m, m2 = loudnorm(vp, os.path.join(OUT, f"trailer_{cut}s_master_vo.wav"))
        print(f"  master {cut}s with VO: {m2['output_i']} LUFS / {m2['output_tp']} dBTP")


VO_DB = -2.0  # the voiceover's level against the effects (before the limiter and loudnorm)
UP_SCORE_DB, UP_SFX_DB = -8.0, -1.5  # the upbeat mix balance (before the limiter and loudnorm)
# per-sound lifts (dB) in the upbeat mix only: the short hits that the beat would otherwise mask (timeline.js keeps
# the shared cue gains)
UP_SFX_TRIM = {"atk_heavy": 3.0, "ui_stamp": 1.5, "tap_qi": 2.0, "hit_metal": 2.0, "cast_metal": 1.0}
SCORE_IDS = {"orchestral": ("trl_score_30s", "trl_score_15s"), "upbeat": ("trl_score_up_30s", "trl_score_up_15s")}


if __name__ == "__main__":
    # py build_trailer.py [30|15 ...] [--score upbeat|orchestral|both] [--mix]
    want = [a for a in sys.argv[1:] if a.isdigit()] or ["30", "15"]
    choice = sys.argv[sys.argv.index("--score") + 1] if "--score" in sys.argv else "upbeat"
    kinds = ["upbeat", "orchestral"] if choice == "both" else [choice]
    print("Building trailer audio ->", os.path.relpath(TRL, ROOT), "and", os.path.relpath(OUT, ROOT), "| scores:", ", ".join(kinds))
    scores = {}
    if "--mix" in sys.argv:
        rd = lambda n: sf.read(os.path.join(TRL, n + ".wav"), always_2d=True)[0].T
        for k in kinds:
            scores[k] = tuple(rd(i) for i in SCORE_IDS[k])
    else:
        # the one-shots first and then the orchestral score, in the original order (the same random draws)
        save_id("trl_guqin_open", make_guqin_open())
        save_id("trl_breath", make_breath())
        save_id("trl_wind", make_wind())
        save_id("trl_whoosh", make_whoosh())
        save_id("trl_guqin_end", make_guqin_end())
        if "upbeat" in kinds:  # the 2026-10-27 'livelier' set: transitions, number pops, beds, the hawk
            for name, fn in (("trl_plate_hit", make_plate_hit), ("trl_swish", make_swish), ("trl_whoosh_in", make_whoosh_in),
                             ("trl_brush", make_brush), ("trl_sparkle", make_sparkle), ("trl_ticks", make_ticks), ("trl_qi_hum", make_qi_hum),
                             ("trl_rumble", make_rumble), ("trl_crickets", make_crickets), ("trl_dawn_chime", make_dawn_chime),
                             ("trl_hawk_screech", make_hawk_screech)):
                save_id(name, fn())
        if "orchestral" in kinds:
            s30 = score30()
            save_id("trl_score_30s", s30)
            s15 = score15()
            save_id("trl_score_15s", s15)
            scores["orchestral"] = (s30, s15)
        if "upbeat" in kinds:
            from trailer_upbeat import score30_up, score15_up
            u30 = score30_up()
            save_id("trl_score_up_30s", u30)
            u15 = score15_up()
            save_id("trl_score_up_15s", u15)
            scores["upbeat"] = (u30, u15)
    vo = None
    if "--vo" in sys.argv:
        v, vsr = sf.read(sys.argv[sys.argv.index("--vo") + 1], always_2d=True)
        v = v.T if v.shape[1] <= 2 else v
        if vsr != SR:
            v = resample_poly(v, SR, vsr, axis=1)
        if v.shape[0] == 1:
            v = np.vstack([v, v])
        at = float(sys.argv[sys.argv.index("--vo-at") + 1]) if "--vo-at" in sys.argv else 0.0
        vo = np.concatenate([np.zeros((2, int(at * SR))), v], axis=1)
    for cut in want:
        for k in kinds:
            build_mix(cut, scores[k][0 if cut == "30" else 1], k, vo if k == kinds[0] else None)
        # the MP4s mux trailer_<cut>s_master.wav: the upbeat master when it was built, else the one built
        src = os.path.join(OUT, f"trailer_{cut}s_master_{kinds[0]}.wav")
        shutil.copyfile(src, os.path.join(OUT, f"trailer_{cut}s_master.wav"))
        print(f"  trailer_{cut}s_master.wav <- {os.path.basename(src)}")
