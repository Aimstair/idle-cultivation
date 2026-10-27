"""The upbeat trailer score ("Zhengtronic": trap / EDM drums and an 808 under dizi, erhu and guzheng), cut to the
storyboard timeline (tools/trailer/timeline.js). Built by tools/audio/build_trailer.py (--score upbeat, the default).

120 bpm like the orchestral score, so every cut and hit stays on the beat grid; the drums run double time (16th
hats with 32nd / triplet rolls, claps on 2 and 4, four-on-the-floor in the peaks) and pump the bass and pads by
sidechain. The story intro has no beat (2026-10-27, user): glory (erhu, low strings, guqin), horror on the
betrayal, a sad waking, then the build from the smirk into the first drop on CULTIVATE. The hook is a 2-bar
phrase in D minor pentatonic (D F G A C, the yu mode), stated at half speed on erhu in the opening,
dropped at 7.0, varied in the battle, brightened into the gong mode (D E F# A B) for the lift and reprised on the
end card, where it resolves home to D.
"""
import numpy as np
from synth import SR, Bus, tvec, smooth, lp, hp, bp, midi, pluck, flute, erhu, choir, pad, cymbal, taiko, bell, \
    reverb_ir, add_reverb, master, _formant_weight
from edm import kick, clap, snare, hat, bass808, saws, tv_filter, sweep, tape_stop, sidechain, riser, impact, \
    sub_boom, reverse_swell, tom, heartbeat

BEAT = 0.5
S16 = BEAT / 4  # 0.125 s
rng = np.random.default_rng(8008)

# 808 root, chord tones (for pads and arpeggios)
CH = {
    "Dm": (38, (62, 65, 69)), "Bb": (34, (58, 62, 65)), "C": (36, (60, 64, 67)), "Am": (33, (57, 60, 64)),
    "Eb": (39, (63, 67, 70)), "D": (38, (62, 66, 69)), "G": (31, (59, 62, 67)), "A": (33, (61, 64, 69)),
    "Bm": (35, (59, 62, 66)), "D5": (38, (62, 69, 74)), "Asus": (33, (62, 64, 69)), "Gm": (31, (55, 58, 62)),
}
# the hook: (start 16th, length 16ths, midi) over two bars; the last note resolves home (D) or stays open (A)
HOOK = [(0, 3, 81), (3, 3, 79), (6, 2, 81), (8, 2, 84), (10, 2, 81), (12, 2, 79), (14, 2, 77),
        (16, 3, 79), (19, 3, 77), (22, 2, 74), (24, 2, 77), (26, 2, 79), (28, 4, 74)]
GONG_OF = {0: 0, 3: 2, 5: 4, 7: 7, 10: 9}  # yu -> gong mode, by semitones above D: F->E, G->F#, C->B


def to_gong(m):
    o, pc = divmod(m - 62, 12)
    return 62 + 12 * o + GONG_OF[pc]


VOWELS = {"a": [(780, 110, 1.0), (1180, 130, 0.6), (2700, 240, 0.22)],   # "ha"
          "e": [(520, 90, 1.0), (1850, 170, 0.62), (2550, 230, 0.28)],    # "hey"
          "o": [(470, 90, 1.0), (820, 120, 0.5), (2800, 260, 0.12)]}


def shout(m, dur=0.32, vowel="a", rng=None, voices=7):
    """A gang-vocal chant shot ("ha!", "hey!") from the choir model's formant voice: several detuned, slightly
    late voices with a breathy 'h' onset, a quick attack and a falling shout inflection."""
    rng = rng or np.random.default_rng(0)
    pre = 0.03
    t = tvec(dur + pre)
    n = len(t)
    out = np.zeros(n)
    f0 = midi(m)
    for v in range(voices):
        d = int((pre + rng.uniform(0, 0.018)) * SR)
        tt = t[:n - d]
        semis = rng.uniform(-0.18, 0.18) + 0.8 * np.exp(-tt / 0.03) - 1.6 * smooth((tt - dur * 0.45) / (dur * 0.55))
        ph = 2 * np.pi * np.cumsum(f0 * 2 ** (semis / 12)) / SR
        K = max(1, min(40, int(7000 / f0)))
        ks = np.arange(1, K + 1)
        w = _formant_weight(ks * f0, VOWELS[vowel]) / ks ** 0.5
        voice = sum(w[i] * np.sin(ks[i] * ph + rng.uniform(0, 6)) for i in range(K))
        env = smooth(tt / 0.012) * np.exp(-np.maximum(tt - 0.05, 0) / (dur * 0.45)) * smooth((dur - tt) / 0.04)
        out[d:] += voice * env
    out /= np.max(np.abs(out)) + 1e-9
    h = bp(rng.standard_normal(n), 700, 4500) * np.exp(-np.maximum(t - 0.0, 0) / 0.02) * smooth(t / 0.004) * (t < pre + 0.03)
    out += 0.35 * h / (np.std(h[: int(0.05 * SR)]) + 1e-9) * 0.25
    return np.tanh(1.5 * out) / np.tanh(1.5)


class Up:
    def __init__(self, dur):
        self.dur = dur
        self.n = int(round(dur * SR))
        L = dur + 4
        self.b = {k: Bus(L) for k in ("kick", "snare", "hats", "perc", "lead", "pluck", "arp", "pad", "fx", "drone")}
        self.kicks = []
        self.bass = []

    def add(self, bus, sig, at, g, pan=0.0):
        if 0 <= at < self.dur + 4:
            self.b[bus].add(sig, at, g, pan)

    # ---- drums
    def k(self, at, g=0.9, duck=True):
        self.add("kick", kick(rng=rng), at, g)
        if duck:
            self.kicks.append(at)

    def cl(self, at, g=0.5):
        self.add("snare", clap(rng=rng), at, g, rng.uniform(-.08, .08))
        self.add("snare", snare(0.25, rng, 200, 0.1, 0.7), at, g * 0.45, 0.0)

    def hh(self, at, g=0.2, open_=False, pan=None):
        h = hat(0.35, 0.16, rng) if open_ else hat(0.08, 0.028 + rng.uniform(0, .008), rng)
        self.add("hats", h, at, g, 0.22 if pan is None else pan)

    def roll(self, t0, t1, step, g0, g1, kind="snare", tone0=180, tone1=330):
        n = max(1, int(round((t1 - t0) / step)))
        for i in range(n):
            u = i / max(1, n - 1)
            at = t0 + i * step
            if kind == "snare":
                self.add("snare", snare(0.2, rng, tone0 + (tone1 - tone0) * u, 0.07, 1.0), at, g0 + (g1 - g0) * u, (-.15 if i % 2 else .15))
            else:
                self.hh(at, g0 + (g1 - g0) * u, pan=0.3 if i % 2 else 0.1)

    def crash(self, at, g=0.22):
        self.add("fx", cymbal(2.6, rng, decay=1.0), at, g, -0.2)
        self.add("fx", cymbal(2.6, rng, decay=0.9), at + 0.003, g * 0.8, 0.25)

    def hit(self, at, g=0.75):
        """The drop hit: impact, crash, and the sidechain pumps from it."""
        self.add("kick", impact(2.0, rng), at, g)
        self.kicks.append(at)
        self.crash(at, 0.2)

    def rcym(self, t_end, dur=1.0, g=0.2):
        self.add("fx", reverse_swell(cymbal(dur, rng, decay=dur * 0.45)), t_end - dur, g, 0.0)

    def rise(self, t0, t1, g=0.22, tone=(50, 74)):
        self.add("fx", riser(t1 - t0, rng, tone=tone), t0, g, 0.0)

    def tk(self, at, g=0.6):
        """A taiko accent (the cultivation colour inside the beat)."""
        self.add("perc", taiko(1.0, 95, 40, 0.35, rng), at, g, rng.uniform(-.1, .1))

    def tm(self, at, g=0.5, high=False, pan=0.0):
        """A tom (fills and turnarounds)."""
        self.add("perc", tom(220 if high else 150, 130 if high else 85, 0.4, 0.15 if high else 0.2, rng), at, g, pan)

    def fill(self, t0, t1, g=0.45, step=S16):
        """A tom turnaround from high to low between t0 and t1, a snare under the last notes."""
        n = max(1, int(round((t1 - t0) / step)))
        for i in range(n):
            u = i / max(1, n - 1)
            self.add("perc", tom(240 - 120 * u, 150 - 70 * u, 0.4, 0.16, rng), t0 + i * step, g * (0.8 + 0.3 * u), 0.3 - 0.6 * u)

    def war(self, at, g=0.55):
        """A war-drum double: two big taiko strokes a 16th apart (flam), the second lower."""
        self.add("perc", taiko(1.2, 85, 36, 0.45, rng), at, g, -0.12)
        self.add("perc", taiko(1.2, 78, 34, 0.45, rng), at + S16, g * 0.8, 0.12)

    def chant(self, at, vowel="e", g=0.2, m=50):
        """A gang chant shot ("hey" e, "ha" a), the low voice and its fifth; onto the fx bus so it rings through
        the breaths before the drops."""
        for mm, gg, pan in ((m, 1.0, -0.15), (m + 7, 0.6, 0.15), (m + 12, 0.35, 0.0)):
            self.add("fx", add_reverb(np.array([shout(mm, 0.34, vowel, rng)] * 2), reverb_ir(rt60=0.9, damp=4000, seed=5), wet=0.2)[0], at - 0.03, g * gg, pan)

    def sparkle(self, at, g=0.05, top=93, n=4, step=0.045):
        """Bell sparkles: a short run of high bell glints."""
        for j in range(n):
            self.add("fx", bell(midi(top - 3 * (j % 2) + 2 * j), 1.2, rng, bright=0.6), at + j * step, g * (1 - 0.12 * j), -0.4 + 0.27 * j)

    def run(self, at, notes, step=S16 / 2, g=0.12, pan=-0.25):
        """A guzheng run (32nds)."""
        for j, m in enumerate(notes):
            self.add("pluck", pluck(midi(m), 0.7, bright=0.85, tau=0.45, pos=0.12, noise=0.22, rng=rng), at + j * step, g * (0.8 + 0.4 * j / max(1, len(notes) - 1)), pan)

    def trill(self, at, m, dur, g=0.12, mode="yu"):
        """A dizi trill between m and the next note of the mode, 32nds."""
        up = {"yu": {74: 77, 77: 79, 79: 81, 81: 84, 84: 86, 86: 89, 69: 72, 72: 74}, "gong": {74: 76, 76: 78, 78: 81, 81: 83, 83: 86, 86: 88}}[mode]
        k, t = 0, at
        while t < at + dur - 1e-6:
            self.add("lead", lp(flute(midi(m if k % 2 == 0 else up[m]), S16 / 2 + 0.03, "dizi", rng, swell=0.0), 9000), t, g, 0.3)
            t += S16 / 2
            k += 1

    # ---- the story intro (2026-10-27, user): glory -> horror -> sad, then the build into the first drop. No beat
    # until the build; erhu, low strings and a sparse guqin carry it, horror sound design takes the betrayal.
    def guqin(self, at, m, g=0.2, pan=0.0, harmonic=False, dur=3.0):
        """A guqin pluck: dark, long-ringing; harmonic=True is the bell-like flageolet an octave up."""
        if harmonic:
            self.add("pluck", pluck(midi(m + 12), dur, bright=0.95, tau=1.6, pos=0.5, noise=0.05, rng=rng), at, g * 0.8, pan)
        else:
            self.add("pluck", pluck(midi(m), dur, bright=0.35, tau=2.2, pos=0.2, noise=0.12, glide=None, rng=rng), at, g, pan)

    def strings(self, chords, t1, g=0.1, lo=True):
        """The low string bed: a soft bowed pad per chord, root an octave down; [(t, name)]."""
        for j, (t, name) in enumerate(chords):
            te = chords[j + 1][0] if j + 1 < len(chords) else t1
            r, tones = CH[name]
            fs = [midi(r + 12)] + [midi(m - 12) for m in tones] if lo else [midi(m) for m in tones]
            self.add("pad", pad(fs, te - t + 0.35, att=0.12 if j else 0.25, rel=0.35, bright=0.35, rng=rng), t, g, 0.0)

    def glory(self, t0, t1, chords, line, booms):
        """The past life: solemn and majestic with a sad edge. The hook's first bar at half speed on erhu (an
        octave down) over low strings and a soft low choir, guqin on the chord changes, slow taiko booms."""
        self.strings(chords, t1, 0.11)
        for m in (50, 57, 62):
            self.add("pad", choir(midi(m), t1 - t0 + 0.3, rng, voices=4, att=0.5, rel=0.3, vowel="o"), t0, 0.035, 0.0)
        for j, (at, m, d) in enumerate(line):
            gl = (-1.0, 0.12, 0.0) if j else (-2.0, 0.25, 0.0)
            self.add("lead", lp(erhu(midi(m), d + 0.08, rng, glide=gl, vib_cents=32, vib_rate=5.6, att=0.08, rel=0.1, swell=0.35), 7000), at, 0.26, 0.15)
        for (t, name) in chords:
            r = CH[name][0]
            self.guqin(t, r + 12, 0.24, -0.25)
            self.guqin(t + BEAT / 2, r + 19, 0.13, 0.25)
        for (at, g) in booms:
            self.add("perc", taiko(1.8, 80, 34, 0.7, rng), at, g, 0.0)

    def horror(self, t0, crack, hush=0.25):
        """The betrayal: the glory is sucked into a reversed swell, a dissonant string stab on the shadow, dread
        (a tritone drone, a high bowed screech crawling up, heartbeats quickening) into the crack, a second, bigger
        stab on the crack, then hush seconds of silence."""
        d = crack - t0
        self.add("fx", reverse_swell(cymbal(0.6, rng, decay=0.3)), t0 - 0.6, 0.22, 0.0)
        self.add("fx", reverse_swell(lp(erhu(midi(57), 0.6, rng, vib_cents=0, att=0.01, rel=0.05, swell=0), 3000)), t0 - 0.6, 0.12, 0.0)

        def stab(at, g):
            self.add("drone", sub_boom(1.4, 60, 27, 0.65), at + 0.01, 0.55 * g)
            for m, pan in ((38, 0.0), (50, -0.35), (51, 0.35), (56, -0.2), (57, 0.2), (63, 0.0)):
                self.add("fx", lp(erhu(midi(m), 0.9, rng, vib_cents=6, vib_rate=8, att=0.006, rel=0.5, swell=0.0), 5000), at, 0.07 * g, pan)
            self.add("fx", lp(cymbal(1.4, rng, decay=0.5), 5000), at, 0.12 * g, 0.0)
        stab(t0, 1.0)
        self.add("drone", lp(pad([midi(26), midi(32), midi(38)], d + 0.2, att=0.2, rel=0.08, bright=0.3, rng=rng), 600), t0 + 0.05, 0.3, 0.0)
        for m, pan in ((86, -0.4), (87, 0.4), (92, 0.0)):
            e = erhu(midi(m), d, rng, glide=(-4, d, 0.0), vib_cents=22, vib_rate=9.5, att=d * 0.75, rel=0.02, swell=0.0)
            self.add("fx", lp(hp(e, 900), 9000), t0 + 0.05, 0.035, pan)
        t, gap = t0 + 0.3, 0.42
        while t < crack - 0.18:
            self.add("drone", heartbeat(rng=rng), t, 0.9)
            t += gap
            gap = max(0.2, gap * 0.7)
        self.add("fx", reverse_swell(cymbal(d - 0.2, rng, decay=d * 0.45)), t0 + 0.2, 0.18, 0.0)
        stab(crack, 1.35)

    def shatter(self, t0, t1):
        """After the crack: the soul's shards fall (a slow descending bell run), one low guqin note, an erhu sigh."""
        for j, m in enumerate((93, 89, 86, 81, 77, 74, 69)):
            self.add("fx", bell(midi(m), 1.6, rng, bright=0.5), t0 + j * 0.085, 0.04 * (1 - 0.08 * j), 0.5 - 0.16 * j)
        self.guqin(t0, 38, 0.3, 0.0)
        self.strings([(t0, "Dm")], t1, 0.07)
        dd = t1 - t0 - 0.05
        self.add("lead", lp(erhu(midi(65), dd, rng, glide=(4, 0.3, dd * 0.35), vib_cents=36, vib_rate=5.2, att=0.12, rel=0.15, swell=0.2), 6500), t0 + 0.08, 0.2, 0.15)

    def lament(self, t0, t1):
        """The waking, sad and eerie: an open fifth on guqin, a harmonic, a held erhu note falling a step."""
        self.guqin(t0, 38, 0.26, -0.2)
        self.guqin(t0 + 0.02, 45, 0.18, 0.2)
        self.guqin(t0 + 0.45, 62, 0.14, 0.3, harmonic=True)
        self.strings([(t0, "Dm")], t1, 0.08)
        dd = t1 - t0
        self.add("lead", lp(erhu(midi(67), dd, rng, glide=(2, 0.3, dd * 0.5), vib_cents=40, vib_rate=5.4, att=0.15, rel=0.12, swell=0.25), 6500), t0, 0.22, 0.15)

    def build(self, t0, drop, kicks, rolls_from):
        """The turn ("But I remember everything"): a riser and a bowed cluster climbing to the drop, the heartbeat
        turning into kicks, snare rolls tightening from rolls_from, the hook's first notes on guzheng, a reversed
        cymbal and the "hey!" in the breath before the drop."""
        d = drop - t0
        self.add("fx", riser(d - S16, rng, lo=200, hi=7000, tone=(45, 62), tone_g=0.45), t0, 0.17, 0.0)
        for m0, pan in ((50, -0.3), (57, 0.3), (62, 0.0)):
            e = erhu(midi(m0), d - S16 + 0.05, rng, glide=(-5, (d - S16) * 0.9, 0.0), vib_cents=12, vib_rate=7.0, att=0.15, rel=0.03, swell=0.6)
            self.add("drone", lp(e, 4000), t0, 0.08, pan)
        self.add("drone", heartbeat(rng=rng), t0, 0.9)
        for j, at in enumerate(kicks):
            self.k(at, 0.6 + 0.05 * j)
        r = rolls_from
        self.roll(r, r + 0.5, BEAT / 2, 0.14, 0.22)
        self.roll(r + 0.5, r + 0.75, S16, 0.26, 0.34)
        self.roll(r + 0.75, drop - S16, S16 / 2, 0.36, 0.44)
        for i in range(int(round((drop - S16 - r) / S16))):
            self.hh(r + i * S16, 0.08 + 0.01 * i)
        self.lead(r, HOOK, 0.0, 0.0, 0.22, b=int(round((drop - S16 - r) / S16)))
        bassline(self, r, drop - S16, [(r, "Bb")], "long")
        self.rcym(drop, 1.2, 0.22)
        self.chant(drop - S16, "e", 0.22, 50)

    # ---- pitched
    def b808(self, at, ln, m, glide=None):
        self.bass.append((at, ln, m, glide))

    def lead(self, t0, notes, g_dizi=0.3, g_erhu=0.2, g_zheng=0.26, mode="yu", oct_=0, a=0, b=32, end=None):
        """The hook from 16th a to b, starting at t0 (16th a lands on t0): dizi on the line, erhu an octave below,
        guzheng plucks doubling the attacks. end: replace the last note's pitch (e.g. 81 for an open ending)."""
        prev = None
        for (s, ln, m) in notes:
            if s < a or s >= b:
                continue
            if end is not None and (s, ln, m) == notes[-1]:
                m = end
            if mode == "gong":
                m = to_gong(m)
            m += 12 * oct_
            at = t0 + (s - a) * S16
            ln = min(ln, b - s)
            d = ln * S16
            if g_dizi:
                self.add("lead", lp(flute(midi(m), d + 0.07, "dizi", rng, swell=0.1), 9000), at, g_dizi, 0.05)
            if g_erhu:
                gl = (-1.5, 0.08, 0.0) if (prev is not None and ln >= 3) else None
                self.add("lead", lp(erhu(midi(m - 12), d + 0.06, rng, glide=gl, vib_cents=30, vib_rate=6.2, att=0.025, rel=0.06, swell=0.15), 7500), at, g_erhu, 0.22)
            if g_zheng:
                self.add("pluck", pluck(midi(m), 1.2, bright=0.8, tau=0.9, pos=0.12, noise=0.25, rng=rng), at, g_zheng, -0.2)
            prev = m

    def arp(self, t0, t1, chords, g=0.13, step=S16, pat=(0, 1, 2, 3, 4, 3, 2, 1), mode=None):
        """Guzheng 16th arpeggio over the chord tones (two octaves); chords = [(t, name)]."""
        t, i = t0, 0
        while t < t1 - 1e-6:
            name = [c for (tc, c) in chords if tc <= t + 1e-6][-1]
            tones = CH[name][1]
            ext = list(tones) + [x + 12 for x in tones]
            m = ext[pat[i % len(pat)]]
            self.add("arp", pluck(midi(m), 0.6, bright=0.75, tau=0.35, pos=0.12, noise=0.2, rng=rng), t, g * (1.0 if i % 4 == 0 else 0.72), -0.35 if i % 2 else 0.35)
            t += step
            i += 1

    def pads(self, chords, t1, g=0.12, soft=False):
        """A detuned saw pad (sidechained) per chord; soft=True uses the string pad instead."""
        for j, (t, name) in enumerate(chords):
            te = chords[j + 1][0] if j + 1 < len(chords) else t1
            tones = CH[name][1]
            if soft:
                self.add("pad", pad([midi(m) for m in tones], te - t + 0.3, att=0.08, rel=0.3, bright=0.5, rng=rng), t, g * 2.2, 0.0)
            else:
                for pan, sd in ((-0.6, 1), (0.6, 2)):
                    self.add("pad", saws([midi(m) for m in tones], te - t + 0.05, att=0.01, rel=0.06, lp_hz=3200, rng=np.random.default_rng(sd + int(t * 100))), t, g, pan)

    def gliss(self, notes, t0, step=0.03, g=0.18, pan=-0.1):
        for j, m in enumerate(notes):
            self.add("pluck", pluck(midi(m), 1.0, bright=0.8, tau=0.7, pos=0.12, rng=rng), t0 + j * step, g, pan)

    def tremolo(self, m, t0, t1, g=0.12):
        """Pipa tremolo (32nds)."""
        t, i = t0, 0
        while t < t1 - 1e-6:
            self.add("pluck", pluck(midi(m), 0.18, bright=0.95, tau=0.1, pos=0.09, noise=0.25, rng=rng), t, g * (1 if i % 2 == 0 else .7), 0.35)
            t += S16 / 2
            i += 1


def beat(U, t0, t1, style, g=1.0, rolls=(), clap_g=0.75, hat_g=0.16):
    """Drums from t0 to t1 on the 16th grid (bar = 16 sixteenths from t0). Styles:
    four  kick on every beat, clap on 2 and 4, 16th hats, open hats on the off-beats
    trap  kick on 0, 6, 10 (and 3, 8, 14 in the second bar), clap on 2 and 4, 16th hats
    half  half time: kick on 1, snare on 3, 8th hats
    pulse kick on 1 and 3 only, no hats"""
    n = int(round((t1 - t0) / S16))
    for i in range(n):
        at = t0 + i * S16
        p, bar = i % 16, (i // 16) % 2
        if any(a - 1e-6 <= at < b - 1e-6 for (a, b, _) in rolls):
            continue
        if style == "four":
            if p % 4 == 0:
                U.k(at, 0.92 * g)
            if p in (4, 12):
                U.cl(at, clap_g * g)
            U.hh(at, hat_g * g * (1.0 if p % 2 == 0 else 0.6))
            if p % 4 == 2:
                U.hh(at, 0.1 * g, open_=True, pan=-0.25)
        elif style == "trap":
            if p in ((0, 6, 10) if bar == 0 else (0, 3, 8, 10, 14)):
                U.k(at, 0.92 * g)
            if p in (4, 12):
                U.cl(at, clap_g * g)
            U.hh(at, hat_g * g * (1.0 if p % 2 == 0 else 0.55))
        elif style == "half":
            if p in (0, 10):
                U.k(at, 0.9 * g)
            if p == 8:
                U.cl(at, clap_g * g)
            if p % 2 == 0:
                U.hh(at, hat_g * g * 0.8)
        elif style == "pulse":
            if p in (0, 8):
                U.k(at, 0.85 * g)
    for (a, b, step) in rolls:
        U.roll(a, b, step, hat_g * g * 0.5, hat_g * g * 1.1, kind="hat")


def bassline(U, t0, t1, chords, style):
    """The 808 under the chords ([(t, name)]): trap = root, octave bounce with glides; roll = 3-3-2 rolling;
    long = one held note per chord; half = root and a glide down."""
    for j, (t, name) in enumerate(chords):
        te = chords[j + 1][0] if j + 1 < len(chords) else t1
        r = CH[name][0]
        if style == "long":
            U.b808(t, te - t, r, None)
            continue
        if style == "half":
            U.b808(t, (te - t) * 0.7, r, r + 5 if j else None)
            U.b808(t + (te - t) * 0.7, (te - t) * 0.3, r - 2, r)
            continue
        pat = {"trap": [(0, 6, 0), (6, 4, 0), (10, 2, 12), (12, 4, 0)],
               "roll": [(0, 3, 0), (3, 3, 0), (6, 2, 12), (8, 3, 0), (11, 3, 0), (14, 2, 12)]}[style]
        steps = int(round((te - t) / S16))
        base = 0
        last = None
        while base < steps:
            for (s, ln, o) in pat:
                if base + s >= steps:
                    break
                m = r + o
                U.b808(t + (base + s) * S16, min(ln, steps - base - s) * S16, m, last if (last is not None and last != m) else None)
                last = m
            base += 16


def mixdown(U, gates=(), beds_lp=None, beds_hp=None, lead_lp=None, tapestop=None, duck=None, fade_out=(29.2, 30.0), hush=()):
    """Sum the buses: sidechain on bass, pads and arps; reverb on the melodic buses; then the section automation
    (filter sweeps on the beds, the tape stop, ducks, gates) and the final fade."""
    n = U.n + int(4 * SR)
    sc = sidechain(n, U.kicks, depth=0.62, rel=0.2)
    sc_soft = 1 - 0.45 * (1 - sc)
    bass = np.zeros(n)
    bl = bass808(U.bass, n / SR)
    bass[:len(bl)] = bl[:n]
    bass = np.array([bass, bass]) * sc * 0.36
    B = {k: v.x[:, :n] for k, v in U.b.items()}
    ir_s, ir_l = reverb_ir(rt60=1.1, damp=5000, seed=11), reverb_ir(rt60=2.2, damp=4500, seed=12)
    drums = B["kick"] + add_reverb(B["snare"], ir_s, wet=0.18) + 2.8 * B["hats"] + add_reverb(B["perc"], ir_s, wet=0.2)
    music = add_reverb(2.4 * B["pad"] * sc + 2.2 * B["arp"] * sc_soft, ir_l, wet=0.22)
    pluck_ = add_reverb(B["pluck"] * sc_soft, ir_l, wet=0.25)
    lead = add_reverb(B["lead"], ir_l, wet=0.26)
    beds = drums + bass + music + pluck_
    U.stems = {"kick": B["kick"], "snare": B["snare"], "hats": 2.8 * B["hats"], "perc": B["perc"], "bass": bass, "pads+arps": music,
               "pluck": pluck_, "lead": lead, "fx": B["fx"]}  # for the balance printout
    t = np.arange(n) / SR
    if beds_lp:
        beds = tv_filter(beds, "low", sweep(n, beds_lp))
    if beds_hp:
        beds = tv_filter(beds, "high", sweep(n, beds_hp))
    if lead_lp:
        lead = tv_filter(lead, "low", sweep(n, lead_lp))
    x = beds + lead
    if tapestop:
        x = tape_stop(x, *tapestop)

    def window(spec):
        g = np.ones(n)
        for (a, b, lvl, fi, fo) in spec:  # (t0, t1, level inside, fade in, fade out)
            inside = smooth((t - a) / max(fi, 1e-3)) * (1 - smooth((t - b) / max(fo, 1e-3)))
            g *= 1 - (1 - lvl) * inside
        return g
    x = x * window(gates)  # the silences cut the beat and the lead; risers, cymbals and the drone ring through
    x = (x + B["fx"] + B["drone"]) * window(duck or ()) * window(hush)  # hush: true silence (all buses) after a crack
    x = x[:, :U.n]
    f0, f1 = fade_out
    fo = 1 - smooth((t[:U.n] - f0) / (f1 - f0))
    x = x * fo
    return master(x, lp_hz=16000)


# =================================================================== 30 s
def score30_up():
    U = Up(30.0)
    # A · 0-3 the past life (glory, a sad edge): no beat; the hook's first bar at half speed on erhu over low
    # strings, a low choir and guqin; slow taiko booms on the opening, the cut to the close-up and 天下第一
    U.glory(0.0, 3.0, [(0.0, "Dm"), (1.5, "Bb"), (2.5, "Asus")],
            [(0.0, 69, 0.75), (0.75, 67, 0.75), (1.5, 69, 0.5), (2.0, 72, 0.5), (2.5, 69, 0.5)],
            [(0.0, 0.7), (1.5, 0.45), (2.25, 0.6)])
    U.sparkle(0.05, 0.035)                       # the sword's glint
    U.sparkle(2.25, 0.045, 98)                   # 天下第一 lands
    U.guqin(2.25, 74, 0.12, 0.3, harmonic=True)
    # B · 3-5 the betrayal (horror): sucked into the stab at 3.0, dread into the crack at 4.0, 0.25 s of silence;
    # the shards fall to an erhu sigh
    U.horror(3.0, 4.0, hush=0.25)
    U.shatter(4.25, 5.0)
    # C · 5-7 the waking (sad), then the turn: the riser from 5.5, the heartbeat becomes kicks on the smirk (5.875),
    # rolls tighten from 6.0 under "But I remember everything", the "hey!" in the breath, the drop at 7.0
    U.lament(5.0, 5.875)
    U.build(5.5, 7.0, [5.875, 6.0, 6.25, 6.5, 6.625, 6.75], 6.0)
    U.tk(5.875, 0.5)
    U.tk(6.36, 0.45)                             # "everything" slams
    # D · 7.0 THE DROP: full beat, 808, the hook on dizi + erhu + guzheng, saw pads pumping
    U.hit(7.0)
    beat(U, 7.0, 10.0, "trap", 1.0, rolls=[(8.75, 9.0, S16 / 2), (9.75, 10.0, S16 * 2 / 3)])
    bassline(U, 7.0, 10.0, [(7.0, "Dm"), (9.0, "Bb")], "trap")
    U.lead(7.0, HOOK, 0.32, 0.2, 0.22, end=81)
    U.arp(7.0, 10.0, [(7.0, "Dm"), (9.0, "Bb")], 0.1)
    U.pads([(7.0, "Dm"), (9.0, "Bb")], 10.0, 0.07)
    U.crash(8.5, 0.16)                           # the time-lapse
    U.sparkle(8.5, 0.04, 96)
    U.chant(8.0, "a", 0.1, 50)
    U.chant(9.0, "a", 0.1, 50)
    U.trill(8.75, 81, 0.25, 0.1)
    U.run(9.5, [62, 65, 67, 69, 72, 74, 77, 79], g=0.11)
    U.fill(9.5, 9.75, 0.32)
    # E · 10-12.25 BREAK THROUGH: four on the floor, taiko accents under the thunder seals, the riser into 金丹
    U.crash(10.0, 0.25)
    beat(U, 10.0, 12.0, "four", 1.0, rolls=[(10.875, 11.0, S16 / 2)])
    for at in (10.25, 10.75, 11.25, 11.47):
        U.tk(at, 0.55)
    bassline(U, 10.0, 12.25, [(10.0, "C"), (11.0, "Am"), (11.5, "Bb"), (12.0, "C")], "roll")
    U.lead(10.0, HOOK, 0.3, 0.2, 0.22, b=16)
    U.arp(10.0, 12.0, [(10.0, "C"), (11.0, "Am"), (11.5, "Bb")], 0.1)
    U.pads([(10.0, "C"), (11.0, "Am"), (11.5, "Bb"), (12.0, "C")], 12.25, 0.07)
    U.sparkle(11.47, 0.05, 98)                   # the white-out
    U.run(11.0, [64, 67, 69, 72, 76, 79, 81, 84], g=0.09, pan=0.25)
    U.roll(11.75, 12.0, S16, 0.3, 0.42)
    U.roll(12.0, 12.19, S16 / 2, 0.44, 0.52)
    U.rise(11.0, 12.2, 0.15, (55, 79))
    U.rcym(12.25, 0.9, 0.22)
    # 12.25 金丹: the hit, a guzheng gliss up, held D over the 808; hats and a tom fill carry it into the battle
    U.hit(12.25, 0.8)
    U.tk(12.25, 0.8)
    U.chant(12.25, "a", 0.18, 50)
    U.gliss([62, 65, 67, 69, 72, 74, 77, 79, 81, 84, 86], 12.3, 0.028, 0.16)
    U.b808(12.25, 0.75, 38, 50)
    U.pads([(12.25, "Dm")], 13.0, 0.08)
    U.add("lead", lp(flute(midi(86), 0.7, "dizi", rng, swell=0.1), 9000), 12.27, 0.22, 0.05)
    for i in range(2, 6):
        U.hh(12.25 + i * S16, 0.12)
    U.k(12.75, 0.6)
    U.fill(12.75, 13.0, 0.36, S16 / 2)
    U.roll(12.75, 13.0, S16 / 2, 0.18, 0.32)
    # F · 13-17 THE BATTLE (peak): four on the floor, rolling 808, the hook on erhu (an octave up) + dizi,
    # pipa tremolo, taiko on the downbeats; a crash, a chant and a guzheng run into the second fight at 15.0
    U.hit(13.0, 0.6)
    beat(U, 13.0, 16.875, "four", 1.05, rolls=[(14.75, 15.0, S16 * 2 / 3), (16.5, 16.875, S16 / 2)], clap_g=0.83)
    battle = [(13.0, "Dm"), (14.0, "C"), (15.0, "Bb"), (16.0, "C")]
    bassline(U, 13.0, 17.0, battle, "roll")
    U.lead(13.0, HOOK, 0.3, 0.26, 0.2)
    U.arp(13.0, 16.875, battle, 0.09)
    U.pads(battle, 17.0, 0.07)
    for at, m in ((13.0, 69), (14.0, 67), (15.0, 65), (16.0, 67)):
        U.tremolo(m + 12, at + 0.5, at + 1.0, 0.07)
    for at in (13.0, 15.0):
        U.tk(at, 0.6)
    U.crash(15.0, 0.16)
    U.chant(15.0, "e", 0.12, 50)
    U.run(14.5, [69, 72, 74, 77, 79, 81, 84, 86], g=0.09, pan=0.3)
    U.fill(14.75, 15.0, 0.3, S16 / 2)
    U.sparkle(15.72, 0.04, 96)                   # the loot
    U.trill(16.0, 79, 0.5, 0.08)
    U.fill(16.625, 16.875, 0.34, S16 / 2)
    U.rise(16.0, 16.9, 0.16, (55, 74))
    # G · 17-21.1 THE BOSS: a clear half-time groove under the stinger (full-range kick and 808, war-drum doubles,
    # toms), only lightly ducked; then the build: 16th hats, rolling taiko, chants, the riser, a 1/10 s breath and
    # the big drop on the clash at 21.1
    U.hit(17.0, 0.5)
    beat(U, 17.0, 19.5, "half", 1.05, clap_g=0.68, hat_g=0.17)
    bassline(U, 17.0, 19.5, [(17.0, "Eb"), (18.0, "Eb"), (19.0, "Dm")], "half")
    U.pads([(17.0, "Eb"), (19.0, "Dm")], 19.5, 0.05)
    for at in (17.0, 18.0, 19.0):
        U.war(at, 0.55)
    for at in (17.75, 18.75):
        U.tm(at, 0.42, high=True)
        U.tm(at + S16, 0.36)
    U.war(18.5, 0.5)                             # the hawk bursts into colour
    for k in range(5):
        U.tk(17.25 + k * BEAT, 0.32)               # the march: a taiko on the off-beats of the half-time
    U.add("drone", lp(pad([midi(27), midi(39), midi(46)], 2.6, att=0.3, rel=0.3, bright=0.3, rng=rng), 900), 17.0, 0.2, 0.0)
    beat(U, 19.5, 21.0, "half", 1.0, clap_g=0.72, rolls=[(20.5, 21.0, S16 / 2)])
    for i in range(12):
        U.hh(19.5 + i * S16, 0.12, pan=0.3 if i % 2 else 0.1)
    bassline(U, 19.5, 21.0, [(19.5, "Dm"), (20.0, "Eb"), (20.5, "Dm")], "trap")
    U.tremolo(75, 19.5, 20.5, 0.06)
    for at in (19.5, 20.0):
        U.war(at, 0.6)
    for i in range(8):
        U.tk(20.5 + i * S16 / 2, 0.3 + 0.04 * i)
    U.chant(20.0, "e", 0.14, 50)
    U.chant(20.5, "e", 0.17, 52)
    U.roll(20.0, 20.5, S16 * 2, 0.14, 0.2)
    U.roll(20.5, 20.75, S16, 0.24, 0.3)
    U.roll(20.75, 21.0, S16 / 2, 0.32, 0.4)
    U.fill(20.75, 21.0, 0.4, S16 / 2)
    U.rise(19.5, 21.0, 0.18, (50, 77))
    U.rcym(21.1, 1.0, 0.24)
    U.chant(21.0, "a", 0.2, 50)                  # "ha!" in the breath
    U.hit(21.1, 0.85)
    U.tk(21.1, 0.8)
    beat(U, 21.5, 22.0, "four", 1.0)
    U.b808(21.1, 0.9, 38, 50)
    U.pads([(21.1, "Dm")], 22.0, 0.08)
    U.lead(21.1, [(0, 7, 81)], 0.3, 0.24, 0.24)
    U.gliss([86, 84, 81, 79, 77, 74, 72, 69], 21.15, 0.03, 0.14)
    U.fill(21.75, 22.0, 0.3, S16 / 2)
    # H · 22-25 GROW: the hook again in the bright gong mode, four on the floor, bells; the build to the end card
    U.crash(22.0, 0.26)
    grow = [(22.0, "D"), (23.0, "G"), (24.0, "Asus")]
    beat(U, 22.0, 24.0, "four", 0.9, rolls=[(23.75, 24.0, S16 / 2)], clap_g=0.68)
    beat(U, 24.0, 24.5, "four", 0.8)
    bassline(U, 22.0, 24.9, grow, "trap")
    U.lead(22.0, HOOK, 0.32, 0.18, 0.24, mode="gong", b=24)
    U.arp(22.0, 24.5, grow, 0.1, mode="gong")
    U.pads(grow, 24.94, 0.065)
    for j, m in enumerate((86, 90, 93, 98)):
        U.add("fx", bell(midi(m), 1.6, rng), 22.0 + j * 0.06, 0.05, -0.3 + j * 0.2)
    U.chant(22.0, "e", 0.12, 50)
    U.crash(23.5, 0.14)                          # the night sky
    U.sparkle(23.5, 0.045, 98, 5)
    U.trill(23.25, 78, 0.25, 0.08, mode="gong")
    U.run(24.0, [62, 64, 66, 69, 71, 74, 76, 78], g=0.1)
    U.roll(24.5, 24.75, S16, 0.3, 0.38)
    U.roll(24.75, 24.94, S16 / 2, 0.4, 0.5)
    U.fill(24.5, 24.94, 0.3, S16 / 2)
    U.rise(24.0, 24.94, 0.2, (57, 81))
    U.rcym(25.0, 0.9, 0.2)
    # I · 25-30 END CARD: the hit under the gong, the hook reprised (the signature minor form) resolving home to
    # D at 28.5; a crash and a chant on the call to action; the button at 29.0 rings into the fade
    U.hit(25.0, 0.8)
    end = [(25.0, "Dm"), (27.0, "Bb"), (28.0, "C"), (28.5, "Dm")]
    beat(U, 25.0, 28.875, "trap", 0.9, rolls=[(26.75, 27.0, S16 / 2), (28.75, 28.875, S16 / 2)], clap_g=0.68)
    bassline(U, 25.0, 29.0, end, "trap")
    U.lead(25.0, HOOK, 0.32, 0.22, 0.24)
    U.arp(25.0, 28.875, end, 0.09)
    U.pads(end, 29.0, 0.065)
    U.crash(27.0, 0.16)
    U.chant(27.0, "e", 0.12, 50)
    U.fill(26.75, 27.0, 0.3, S16 / 2)
    U.sparkle(27.3, 0.04, 96)
    U.fill(28.625, 28.875, 0.3, S16 / 2)
    U.hit(29.0, 0.8)
    U.crash(29.0, 0.26)
    U.b808(29.0, 1.0, 38, None)
    U.add("pad", saws([midi(m) for m in (50, 57, 62, 69)], 0.9, att=0.005, rel=0.7, lp_hz=3000, rng=rng), 29.0, 0.12, 0.0)
    U.gliss([62, 64, 66, 69, 71, 74, 76, 78, 81, 86], 29.0, 0.025, 0.15)
    U.add("lead", lp(flute(midi(74), 0.9, "dizi", rng, swell=0.0), 9000), 29.0, 0.2, 0.05)
    U.chant(29.0, "a", 0.14, 50)
    return mixdown(
        U,
        gates=[(2.98, 4.24, 0.0, 0.01, 0.005), (6.875, 7.0, 0.0, 0.006, 0.004),
               (13.0, 16.875, 1.2, 0.01, 0.05), (21.0, 21.1, 0.0, 0.006, 0.004), (24.94, 25.0, 0.0, 0.006, 0.004)],
        beds_lp=[(0, 20000), (2.4, 20000), (2.98, 900), (2.99, 20000), (5.86, 20000), (5.875, 1800), (6.875, 12000),
                 (6.99, 20000), (16.875, 20000), (17.0, 6500), (18.4, 6500), (18.6, 20000), (30, 20000)],
        beds_hp=[(0, 20), (24.0, 20), (24.94, 600), (25.0, 20), (30, 20)],
        lead_lp=[(0, 9000), (2.4, 9000), (2.98, 1200), (2.99, 9000), (30, 9000)],
        duck=[(17.0, 18.6, 1.55, 0.05, 0.3), (27.9, 29.4, 1.4, 0.4, 0.15)],
        hush=[(4.0, 4.25, 0.0, 0.004, 0.03)],
        fade_out=(29.25, 30.0),
    )


# =================================================================== 15 s
def score15_up():
    U = Up(15.0)
    # 0-1.6 the past life (glory), 1.6-2.3 the betrayal (horror), the crack at 2.3, 0.25 s of silence, the shards
    U.glory(0.0, 1.6, [(0.0, "Dm"), (0.8, "Bb"), (1.3, "Asus")],
            [(0.0, 69, 0.5), (0.5, 67, 0.4), (0.9, 69, 0.35), (1.25, 72, 0.35)], [(0.0, 0.7), (1.18, 0.6)])
    U.sparkle(1.18, 0.045, 98)
    U.horror(1.6, 2.3, hush=0.25)
    U.shatter(2.55, 3.0)
    # 3-5 the waking (sad), then the turn on the smirk (3.375): kicks, rolls from 4.0, the "hey!", the drop at 5.0
    U.lament(3.0, 3.375)
    U.build(3.0, 5.0, [3.375, 3.5, 3.75, 4.0, 4.25, 4.5, 4.625, 4.75], 4.0)
    U.tk(3.375, 0.5)
    U.tk(3.86, 0.45)
    # 5.0 the drop through the breakthrough seals (5.22 5.56 5.9, 筑基 6.37); 7.0 金丹
    U.hit(5.0)
    beat(U, 5.0, 6.5, "four", 1.0)
    for at in (5.22, 5.56, 5.9, 6.37):
        U.tk(at, 0.55)
    bassline(U, 5.0, 7.0, [(5.0, "Dm"), (6.0, "Bb")], "trap")
    U.lead(5.0, HOOK, 0.32, 0.2, 0.22, b=16)
    U.arp(5.0, 6.5, [(5.0, "Dm"), (6.0, "Bb")], 0.1)
    U.pads([(5.0, "Dm"), (6.0, "Bb"), (6.5, "C")], 7.0, 0.07)
    U.sparkle(6.37, 0.05, 98)
    U.run(6.0, [64, 67, 69, 72, 76, 79, 81, 84], g=0.09, pan=0.25)
    U.roll(6.5, 6.75, S16, 0.3, 0.42)
    U.roll(6.75, 6.94, S16 / 2, 0.44, 0.52)
    U.fill(6.5, 6.75, 0.3)
    U.rise(6.0, 6.94, 0.2, (55, 79))
    U.hit(7.0, 0.8)
    U.tk(7.0, 0.8)
    U.chant(7.0, "a", 0.18, 50)
    U.gliss([62, 65, 67, 69, 72, 74, 77, 79, 81, 84, 86], 7.05, 0.028, 0.16)
    beat(U, 7.0, 7.875, "four", 1.0)
    bassline(U, 7.0, 8.0, [(7.0, "Dm")], "roll")
    U.lead(7.0, HOOK, 0.3, 0.22, 0.2, a=16, b=24)
    U.pads([(7.0, "Dm")], 8.0, 0.07)
    U.fill(7.75, 8.0, 0.34, S16 / 2)
    # 8-11 the boss: a clear half-time groove under the stinger, the build back, the drop on the clash at 11.0
    U.hit(8.0, 0.5)
    beat(U, 8.0, 9.5, "half", 1.05, clap_g=0.68, hat_g=0.17)
    for k in range(3):
        U.tk(8.25 + k * BEAT, 0.32)
    bassline(U, 8.0, 9.5, [(8.0, "Eb"), (9.0, "Dm")], "half")
    U.pads([(8.0, "Eb")], 9.5, 0.05)
    for at in (8.0, 9.0):
        U.war(at, 0.55)
    U.war(8.85, 0.5)
    U.tm(8.75, 0.42, high=True)
    U.add("drone", lp(pad([midi(27), midi(39), midi(46)], 1.7, att=0.3, rel=0.3, bright=0.3, rng=rng), 900), 8.0, 0.2, 0.0)
    beat(U, 9.5, 10.9, "half", 1.0, clap_g=0.72, rolls=[(10.5, 10.9, S16 / 2)])
    for i in range(8):
        U.hh(9.5 + i * S16, 0.12, pan=0.3 if i % 2 else 0.1)
    bassline(U, 9.5, 10.9, [(9.5, "Dm"), (10.0, "Eb"), (10.5, "Dm")], "trap")
    for at in (9.5, 10.0):
        U.war(at, 0.6)
    U.chant(10.0, "e", 0.14, 50)
    U.chant(10.5, "e", 0.17, 52)
    U.roll(10.0, 10.5, S16, 0.18, 0.25)
    U.roll(10.5, 10.9, S16 / 2, 0.28, 0.38)
    U.fill(10.65, 10.9, 0.4, S16 / 2)
    U.rise(9.5, 10.9, 0.18, (50, 77))
    U.rcym(11.0, 1.0, 0.24)
    U.chant(10.9, "a", 0.2, 50)
    U.hit(11.0, 0.85)
    U.tk(11.0, 0.8)
    beat(U, 11.0, 11.875, "four", 1.0)
    bassline(U, 11.0, 12.0, [(11.0, "Dm")], "roll")
    U.lead(11.0, [(0, 7, 81)], 0.3, 0.24, 0.24)
    U.gliss([86, 84, 81, 79, 77, 74, 72, 69], 11.05, 0.03, 0.14)
    U.pads([(11.0, "Dm")], 12.0, 0.08)
    U.roll(11.75, 11.95, S16 / 2, 0.3, 0.45)
    U.fill(11.7, 11.95, 0.3, S16 / 2)
    # 12-15 the end card: the hit, the hook's first bar, home to D at 14.0, the fade
    U.hit(12.0, 0.8)
    end = [(12.0, "Dm"), (13.0, "Bb"), (13.5, "C")]
    beat(U, 12.0, 13.875, "trap", 0.9, rolls=[(13.75, 13.875, S16 / 2)], clap_g=0.68)
    bassline(U, 12.0, 14.0, end, "trap")
    U.lead(12.0, HOOK, 0.32, 0.22, 0.24, b=16)
    U.arp(12.0, 13.875, end, 0.09)
    U.pads(end, 14.0, 0.065)
    U.crash(13.0, 0.14)
    U.chant(13.0, "e", 0.12, 50)
    U.sparkle(13.2, 0.04, 96)
    U.hit(14.0, 0.8)
    U.crash(14.0, 0.26)
    U.b808(14.0, 1.0, 38, None)
    U.add("pad", saws([midi(m) for m in (50, 57, 62, 69)], 0.8, att=0.005, rel=0.6, lp_hz=3000, rng=rng), 14.0, 0.12, 0.0)
    U.gliss([62, 64, 66, 69, 71, 74, 76, 78, 81, 86], 14.0, 0.022, 0.15)
    U.add("lead", lp(flute(midi(74), 0.8, "dizi", rng, swell=0.0), 9000), 14.0, 0.2, 0.05)
    U.chant(14.0, "a", 0.14, 50)
    return mixdown(
        U,
        gates=[(1.58, 2.54, 0.0, 0.01, 0.005), (4.875, 5.0, 0.0, 0.006, 0.004), (6.94, 7.0, 0.0, 0.006, 0.004),
               (10.9, 11.0, 0.0, 0.006, 0.004)],
        beds_lp=[(0, 20000), (1.1, 20000), (1.58, 900), (1.59, 20000), (3.36, 20000), (3.375, 1800), (4.875, 12000), (4.99, 20000),
                 (7.875, 20000), (8.0, 6500), (8.75, 6500), (8.95, 20000), (15, 20000)],
        lead_lp=[(0, 9000), (1.1, 9000), (1.58, 1200), (1.59, 9000), (15, 9000)],
        duck=[(8.0, 8.95, 1.45, 0.05, 0.25), (13.4, 14.4, 1.3, 0.3, 0.15)],
        hush=[(2.3, 2.55, 0.0, 0.004, 0.03)],
        fade_out=(14.25, 15.0),
    )
