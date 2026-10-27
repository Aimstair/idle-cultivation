"""Measure the raw takes, keep the best seed per candidate, apply the trailer voice chain, mix each into the trailer
music, and build store/trailer/voice/auditions/index.html. Run with the venv's Python (see README.md):

    .venv\\Scripts\\python.exe process_auditions.py prep     # metrics + 16 kHz copies for the SAPI transcriber
    (PowerShell: the inline SAPI loop in README.md writes _takes/_16k/transcripts.tsv)
    .venv\\Scripts\\python.exe process_auditions.py build    # pick, process, mix, page

How a take is judged (nobody listens here): no clipping; no internal pause over 1.3 s (Chatterbox's failure mode is
a stall or babble); trimmed length within 0.8-1.3x the median of its candidate's seeds (repeats run long, dropped
words run short); then the SAPI word match against the script (catches garbled or missing words); then the
syllable-nucleus count against the median of the seeds; then closeness to the median length.
"""
import difflib, html, json, os, re, shutil, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, os.path.join(ROOT, "tools", "audio"))
import numpy as np
import soundfile as sf
from scipy.signal import resample_poly, butter, sosfilt, sosfiltfilt, stft, istft, lfilter

TAKES = os.path.join(HERE, "_takes")
K16 = os.path.join(TAKES, "_16k")
OUTD = os.path.join(ROOT, "store", "trailer", "voice", "auditions")
SR = 48000
SCRIPT = {
    "a": "She once stood above all under heaven until the one she trusted most struck her down",
    "b": "Idle Cultivation become the strongest again",
}
SYLL = {"a": 21, "b": 13}

# the candidates shown on the page (Kokoro: the three deepest-sounding voices by measured median F0 and the
# SAPI match; the other three are listed as extras)
CANDS = ["cb_measured", "cb_weighty", "cbo_measured", "cbo_dramatic"]
CB_EXTRA = ["cb_intense"]  # generated and measured, but shown with the extras (SAPI lost most of its words)
KOKORO_ALL = ["ko_am_onyx", "ko_am_fenrir", "ko_am_michael", "ko_bm_george", "ko_bm_lewis", "ko_bm_daniel"]

PITCH_ST = -1.0      # the trailer pitch drop (semitones)
FORMANT_KEEP = 0.25  # how much of that drop the formants follow (0 = fully formant-preserving)
VO_AT = 0.25         # where line A starts in the trailer (s)
CTX_LEN = 9.0        # seconds of the 30 s trailer rendered for the in-context mix (through the 7.0 s drop)


# ---------------------------------------------------------------- measuring

def load48(path):
    x, sr = sf.read(os.path.join(HERE, path) if not os.path.isabs(path) else path, always_2d=True)
    x = x.mean(axis=1)
    if sr != SR:
        from math import gcd
        g = gcd(SR, sr)
        x = resample_poly(x, SR // g, sr // g)
    return x


def frames_db(x, win=0.02):
    n = int(win * SR)
    m = len(x) // n
    e = np.sqrt(np.mean(x[: m * n].reshape(m, n) ** 2, axis=1))
    return 20 * np.log10(e + 1e-9)


def trim_bounds(x, rel_db=-42):
    d = frames_db(x)
    on = np.where(d > d.max() + rel_db)[0]
    n = int(0.02 * SR)
    if not len(on):
        return 0, len(x)
    return max(0, on[0] * n - int(0.04 * SR)), min(len(x), (on[-1] + 1) * n + int(0.08 * SR))


def max_gap(x, rel_db=-38):
    d = frames_db(x)
    on = d > d.max() + rel_db
    idx = np.where(on)[0]
    if len(idx) < 2:
        return 0.0
    return float(np.max(np.diff(idx)) - 1) * 0.02


def syllables(x):
    """Syllable nuclei: peaks of the 300-3000 Hz envelope smoothed to ~8 Hz, at least 6 dB above the dip before."""
    sos = butter(4, [300, 3000], "bandpass", fs=SR, output="sos")
    env = np.abs(sosfilt(sos, x))
    sos2 = butter(2, 8, "lowpass", fs=SR, output="sos")
    env = sosfiltfilt(sos2, env)[:: SR // 100]  # 100 Hz
    db = 20 * np.log10(np.maximum(env, 1e-9))
    top = db.max()
    n, lo, last = 0, db[0], -1
    for i in range(1, len(db) - 1):
        lo = min(lo, db[i])
        if db[i] >= db[i - 1] and db[i] > db[i + 1] and db[i] > top - 25 and db[i] - lo > 6 and i - last > 8:
            n, lo, last = n + 1, db[i], i
    return n


def f0_stats(x):
    import librosa
    y = resample_poly(x, 1, 3)  # 16 kHz
    f0, vflag, _ = librosa.pyin(y, fmin=55, fmax=300, sr=16000, frame_length=1024)
    f = f0[vflag & np.isfinite(f0)]
    if not len(f):
        return 0.0, 0.0
    st = 12 * np.log2(f / np.median(f))
    return float(np.median(f)), float(np.percentile(st, 90) - np.percentile(st, 10))


def word_match(hyp, line):
    norm = lambda s: re.sub(r"[^a-z ]", "", s.lower()).split()
    ref = norm(SCRIPT[line])
    return difflib.SequenceMatcher(None, ref, norm(hyp)).ratio()


def prep():
    meta = json.load(open(os.path.join(TAKES, "takes.json")))
    os.makedirs(K16, exist_ok=True)
    lst = []
    for m in meta:
        x = load48(m["path"])
        a, b = trim_bounds(x)
        y = x[a:b]
        r, _ = sf.read(os.path.join(HERE, m["path"]))  # flat tops at full scale in the native file = clipped
        flat = int(np.sum((np.abs(r[1:]) >= 0.98) & (np.abs(np.diff(r)) < 1e-5)))
        m.update(dur=round(len(y) / SR, 3), peak=round(float(np.max(np.abs(x))), 3), flat=flat, gap=round(max_gap(y), 2),
                 syll=syllables(y))
        m["f0"], m["f0_range"] = [round(v, 1) for v in f0_stats(y)]
        q = os.path.join(K16, os.path.basename(m["path"]))
        sf.write(q, resample_poly(y, 1, 3), 16000, subtype="PCM_16")
        lst.append(q)
        print(f"{m['cand']:13s} {m['line']} s{m['seed']:<3d} {m['dur']:5.2f}s gap {m['gap']:.2f} syl {m['syll']:2d} f0 {m['f0']:5.1f} pk {m['peak']}")
    json.dump(meta, open(os.path.join(TAKES, "metrics.json"), "w"), indent=1)
    open(os.path.join(K16, "list.txt"), "w").write("\n".join(lst))


# ---------------------------------------------------------------- the trailer voice chain

def biquad(kind, f, gain_db=0.0, q=0.707):
    """RBJ cookbook biquad as (b, a)."""
    A = 10 ** (gain_db / 40)
    w = 2 * np.pi * f / SR
    cw, sw = np.cos(w), np.sin(w)
    al = sw / (2 * q)
    if kind == "peak":
        b = [1 + al * A, -2 * cw, 1 - al * A]; a = [1 + al / A, -2 * cw, 1 - al / A]
    elif kind == "low":
        s = 2 * np.sqrt(A) * al
        b = [A * ((A + 1) - (A - 1) * cw + s), 2 * A * ((A - 1) - (A + 1) * cw), A * ((A + 1) - (A - 1) * cw - s)]
        a = [(A + 1) + (A - 1) * cw + s, -2 * ((A - 1) + (A + 1) * cw), (A + 1) + (A - 1) * cw - s]
    elif kind == "high":
        s = 2 * np.sqrt(A) * al
        b = [A * ((A + 1) + (A - 1) * cw + s), -2 * A * ((A - 1) + (A + 1) * cw), A * ((A + 1) + (A - 1) * cw - s)]
        a = [(A + 1) - (A - 1) * cw + s, 2 * ((A - 1) - (A + 1) * cw), (A + 1) - (A - 1) * cw - s]
    b, a = np.array(b) / a[0], np.array(a) / a[0]
    return b, a


def eq(x, bands):
    for band in bands:
        b, a = biquad(*band)
        x = lfilter(b, a, x)
    return x


def follow(key, att, rel):
    out = np.empty_like(key)
    a, r = np.exp(-1 / (att * SR)), np.exp(-1 / (rel * SR))
    cur = 0.0
    for i, v in enumerate(key):
        cur = a * cur + (1 - a) * v if v > cur else r * cur + (1 - r) * v
        out[i] = cur
    return out


def wsola(x, rate, win=1440, tol=480):
    """Time-scale by `rate` (>1 shortens) without changing pitch: waveform-similarity overlap-add, 30 ms windows."""
    hop = win // 2
    w = np.hanning(win)
    n_out = int(len(x) / rate)
    xp = np.concatenate([np.zeros(tol), x, np.zeros(win + tol * 2 + hop)])
    out = np.zeros(n_out + win)
    norm = np.zeros(n_out + win)
    prev = None
    for o in range(0, n_out, hop):
        nom = int(o * rate) + tol
        if prev is None:
            pos = nom
        else:
            tgt = xp[prev + hop: prev + hop + win]
            seg = xp[nom - tol: nom + tol + win]
            c = np.correlate(seg, tgt, mode="valid")
            pos = nom - tol + int(np.argmax(c))
        out[o: o + win] += xp[pos: pos + win] * w
        norm[o: o + win] += w
        prev = pos
    return (out / np.maximum(norm, 1e-3))[:n_out]


def cep_env(mag, lifter):
    lg = np.log(mag + 1e-7)
    c = np.fft.irfft(lg, axis=0)
    c[lifter: c.shape[0] - lifter + 1] = 0
    return np.exp(np.fft.rfft(c, axis=0).real)


def pitch_drop(x, st=PITCH_ST, keep=FORMANT_KEEP):
    """Tape-style drop (resample: pitch and formants fall together), WSOLA back to the original length, then a
    cepstral-envelope correction that lifts the formants back up so only `keep` of the drop remains on them."""
    if st == 0:
        return x
    ratio = 2 ** (-st / 12)  # >1: more samples -> lower
    from fractions import Fraction
    fr = Fraction(ratio).limit_denominator(200)
    y = resample_poly(x, fr.numerator, fr.denominator)
    y = wsola(y, len(y) / len(x))[: len(x)]
    nfft, hop = 2048, 256
    f, t, Z = stft(y, SR, nperseg=nfft, noverlap=nfft - hop)
    mag = np.abs(Z)
    env = cep_env(mag, lifter=int(SR * 0.0012))
    shift = 2 ** ((1 - keep) * st / 12)  # < 1: read the envelope lower down = move formants up
    tgt = np.array([np.interp(f * shift, f, env[:, k]) for k in range(env.shape[1])]).T
    g = np.clip(tgt / np.maximum(env, 1e-7), 10 ** (-9 / 20), 10 ** (9 / 20))
    g = sosfiltfilt(butter(1, 0.2, output="sos"), g, axis=0)  # smooth across frequency
    _, z = istft(Z * g, SR, nperseg=nfft, noverlap=nfft - hop)
    z = z[: len(x)]
    return np.pad(z, (0, len(x) - len(z)))


def deess(x, f_split=4500, max_db=8.0):
    """Split-band de-esser: when the 5-9 kHz band comes within 8 dB of the whole signal (an S or SH), the band above
    4.5 kHz dips by the excess, up to 8 dB."""
    lo = sosfiltfilt(butter(4, f_split, "lowpass", fs=SR, output="sos"), x)
    hi = x - lo
    sib = np.abs(sosfilt(butter(2, [5000, 9000], "bandpass", fs=SR, output="sos"), x))
    es, ef = follow(sib, 0.001, 0.06), follow(np.abs(x), 0.001, 0.06)
    over = 20 * np.log10(es + 1e-9) - (20 * np.log10(ef + 1e-9) - 8.0)
    g = 10 ** (-np.clip(over, 0, max_db) / 20)
    return lo + hi * g


def compress(x, thr_db=-24.0, ratio=3.5, att=0.004, rel=0.10, knee=6.0):
    rms = np.sqrt(follow(x ** 2, att, rel) + 1e-12)
    lvl = 20 * np.log10(rms)
    over = lvl - thr_db
    gr = np.where(over <= -knee / 2, 0.0, np.where(over >= knee / 2, over * (1 - 1 / ratio),
                  (1 - 1 / ratio) * (over + knee / 2) ** 2 / (2 * knee)))
    return x * 10 ** (-gr / 20)


def speech_rms_db(x):
    d = frames_db(x)
    return 10 * np.log10(np.mean(10 ** (d[d > d.max() - 30] / 10)))


def peak_limit(x, ceil_db=-1.0):
    c = 10 ** (ceil_db / 20)
    env = follow(np.max(np.abs(np.atleast_2d(x)), axis=0), 0.0005, 0.08)  # linked across channels
    g = np.minimum(1.0, c / np.maximum(env, 1e-9))
    y = x * g
    return c * np.tanh(y / c)


_IR = None


def hall():
    global _IR
    if _IR is None:
        import synth  # the project's hall reverb, at its own 44.1 kHz, resampled to 48 kHz
        ir = synth.reverb_ir(rt60=1.3, predelay=0.018, damp=4200, seed=21)
        _IR = resample_poly(ir, 160, 147, axis=1)
    return _IR


def pitch_for(cand):
    """Chatterbox's built-in voice sits higher (median F0 ~140 Hz), so it gets the full 2 semitones; the rest get 1."""
    return -2.0 if cand.startswith("cb_") else PITCH_ST


def trailer_chain(x, st=PITCH_ST):
    """The 'trailer narrator' chain on a trimmed 48 kHz mono take -> stereo."""
    x = x - np.mean(x)
    x = x * 10 ** ((-20 - speech_rms_db(x)) / 20)
    x = sosfilt(butter(2, 60, "highpass", fs=SR, output="sos"), x)
    x = pitch_drop(x, st)
    x = eq(x, [("low", 120, 3.0, 0.7), ("peak", 300, -1.5, 1.0), ("peak", 4000, 2.5, 0.9), ("high", 11000, 1.0, 0.7)])
    x = deess(x)
    x = compress(x)
    x = x * 10 ** ((-18 - speech_rms_db(x)) / 20)
    x = np.concatenate([x, np.zeros(int(1.2 * SR))])  # room for the tail
    from synth import add_reverb
    y = add_reverb(np.vstack([x, x]), hall(), wet=0.10)
    return peak_limit(y, -1.0)


def level_raw(x):
    """Raw takes for the page: trimmed, the same speech level as the processed ones, mono to stereo."""
    x = x - np.mean(x)
    x = x * 10 ** ((-18 - speech_rms_db(x)) / 20)
    x = peak_limit(x, -1.0)
    return np.vstack([x, x])


def join(a, b, gap=0.9):
    n = int(gap * SR)
    if a.ndim == 1:
        return np.concatenate([a, np.zeros(n), b])
    return np.concatenate([a, np.zeros((2, n)), b], axis=1)


def write(path, x):
    sf.write(path, (x.T if x.ndim == 2 else x).astype(np.float32), SR, subtype="PCM_24")


# ---------------------------------------------------------------- picking

def load_transcripts():
    p = os.path.join(K16, "transcripts.tsv")
    out = {}
    if os.path.exists(p):
        for ln in open(p, encoding="utf-8-sig"):
            parts = ln.rstrip("\n").split("\t")
            if len(parts) >= 3:
                out[os.path.basename(parts[0])] = (parts[1], float(parts[2] or 0))
    return out


def pick(meta, tr):
    best = {}
    groups = {}
    for m in meta:
        hyp, conf = tr.get(os.path.basename(m["path"]), ("", 0.0))
        m["hyp"], m["conf"], m["match"] = hyp, conf, round(word_match(hyp, m["line"]), 3)
        groups.setdefault((m["cand"], m["line"]), []).append(m)
    for key, ms in groups.items():
        med = float(np.median([m["dur"] for m in ms]))
        msyl = float(np.median([m["syll"] for m in ms]))  # the counter merges linked syllables, so compare within the set
        for m in ms:
            why = []
            if m.get("flat", 0) > 8:
                why.append("clipped")
            if m["gap"] > 1.3:
                why.append(f"{m['gap']:.1f} s stall")
            if not 0.8 <= m["dur"] / med <= 1.3:
                why.append(f"length {m['dur']:.2f} s vs median {med:.2f}")
            m["reject"] = why
            m["score"] = (len(why) > 0, -m["match"], abs(m["syll"] - msyl), abs(m["dur"] - med))
        ms.sort(key=lambda m: m["score"])
        best[key] = ms
    return best


# ---------------------------------------------------------------- mixing into the trailer

def context_mix(vo_st, name):
    """Equivalent of build_trailer.py --vo on the first CTX_LEN s: the music and ambience duck ~7 dB, the effects
    ~3 dB under speech, VO at VO_DB, limiter, then ffmpeg loudnorm to -14 LUFS (all at the mix's 44.1 kHz)."""
    import build_trailer as bt
    os.makedirs(bt.WORK, exist_ok=True)
    src = os.path.join(ROOT, "store", "trailer", "video", "audio")
    rd = lambda k: resample_poly(sf.read(os.path.join(src, f"trailer_30s_{k}_upbeat.wav"), always_2d=True)[0].T, 147, 160, axis=1)
    sc, sfx, amb = rd("score"), rd("sfx"), rd("amb")
    n = int(CTX_LEN * bt.SR)
    sc, sfx, amb = sc[:, :n], sfx[:, :n], amb[:, :n]
    v = np.zeros((2, n))
    if vo_st is not None:
        vv = resample_poly(vo_st, 147, 160, axis=1)
        i = int(VO_AT * bt.SR)
        m = min(n - i, vv.shape[1])
        v[:, i: i + m] = vv[:, :m]
    vmix = bt.env_fade(sc * bt.vo_duck(v, 7.0) + amb * bt.vo_duck(v, 7.0) + sfx * bt.vo_duck(v, 3.0) + v * 10 ** (bt.VO_DB / 20), 0.004, 0.6)
    pv = -14.2 - bt.lufs(bt.limiter(vmix, -1.4))
    lv = bt.limiter(vmix * 10 ** (pv / 20), -1.4)
    tmp = os.path.join(bt.WORK, f"_vo_ctx_{name}.wav")
    sf.write(tmp, lv.T.astype(np.float32), bt.SR, subtype="FLOAT")
    dst = os.path.join(OUTD, f"{name}.wav")
    bt.loudnorm(tmp, dst)
    os.remove(tmp)
    return dst


# ---------------------------------------------------------------- page

ENGINE = {
    "chatterbox": ("Chatterbox (Resemble AI)", "MIT", "chatterbox-tts 0.1.7"),
    "kokoro": ("Kokoro-82M (hexgrad)", "Apache-2.0", "kokoro 0.9.4"),
}
BLURB = {
    "cb_measured": "Chatterbox's own voice, calm and measured. Natural, but lighter than a classic trailer voice (median F0 ~140 Hz), so the trailer version drops it 2 semitones.",
    "cb_weighty": "More drama from the built-in voice. Exaggeration lifts its pitch (F0 140-215 Hz) and speeds it up: it reads more urgent than deep.",
    "cb_intense": "Too hot: rushed (line 1 in ~3.8 s), pitch up to 250 Hz, and SAPI lost words in most seeds. Kept for reference.",
    "cbo_measured": "Chatterbox's phrasing with a deep timbre (F0 ~95 Hz) from a synthetic Kokoro onyx prompt. Steady and grave; the clearest takes of all (SAPI caught almost every word in most seeds).",
    "cbo_dramatic": "The same deep voice with more exaggeration: more push and contour on the key words, still ~100 Hz.",
    "ko_am_onyx": "Kokoro's deepest voice (F0 ~85 Hz): dark and smooth, a little flat in delivery.",
    "ko_am_fenrir": "Kokoro American male with more edge; higher (F0 ~140 Hz).",
    "ko_am_michael": "Kokoro American male, warm and neutral (F0 ~115 Hz).",
    "ko_bm_george": "Kokoro British male, crisp and older-sounding (F0 ~140 Hz).",
    "ko_bm_lewis": "Kokoro British male, low and gravelly (F0 ~76-95 Hz).",
    "ko_bm_daniel": "Kokoro British male, clipped and quick (F0 ~123 Hz).",
}


def build():
    meta = json.load(open(os.path.join(TAKES, "metrics.json")))
    tr = load_transcripts()
    best = pick(meta, tr)
    os.makedirs(OUTD, exist_ok=True)
    # Kokoro: rank the six voices by SAPI match then depth, keep three as candidates
    # SAPI match in 10% buckets first (it is noisy), then the lower median F0
    ko = sorted(KOKORO_ALL, key=lambda c: (-round((best[(c, "a")][0]["match"] + best[(c, "b")][0]["match"]) / 0.2),
                                           best[(c, "a")][0]["f0"]))
    ko_main = ko[:3]
    cards = []
    for cand in CANDS + ko_main + CB_EXTRA + ko[3:]:
        ta, tb = best[(cand, "a")][0], best[(cand, "b")][0]
        xa, xb = load48(ta["path"]), load48(tb["path"])
        xa, xb = xa[slice(*trim_bounds(xa))], xb[slice(*trim_bounds(xb))]
        extra = cand in ko[3:] or cand in CB_EXTRA
        st = pitch_for(cand)
        raw = join(level_raw(xa), level_raw(xb))
        pa, pb = trailer_chain(xa, st), trailer_chain(xb, st)
        proc = join(pa, pb, gap=0.4)
        write(os.path.join(OUTD, f"{cand}_raw.wav"), raw)
        write(os.path.join(OUTD, f"{cand}_trailer.wav"), proc)
        files = dict(raw=f"{cand}_raw.wav", proc=f"{cand}_trailer.wav")
        if not extra:
            na, nb = trailer_chain(xa, 0.0), trailer_chain(xb, 0.0)
            write(os.path.join(OUTD, f"{cand}_trailer_nopitch.wav"), join(na, nb, gap=0.4))
            files["nopitch"] = f"{cand}_trailer_nopitch.wav"
            context_mix(pa, f"{cand}_in_trailer")
            files["ctx"] = f"{cand}_in_trailer.wav"
        cards.append(dict(cand=cand, st=st, engine=ta["engine"], settings=ta["settings"], extra=extra, files=files,
                          a=ta, b=tb, n_a=len(best[(cand, "a")]), n_b=len(best[(cand, "b")]),
                          rej_a=sum(1 for m in best[(cand, "a")] if m["reject"]), rej_b=sum(1 for m in best[(cand, "b")] if m["reject"])))
        print(f"{cand}: A s{ta['seed']} {ta['dur']}s match {ta['match']} | B s{tb['seed']} {tb['dur']}s match {tb['match']}")
    context_mix(None, "_music_only")
    json.dump([{k: v for k, v in c.items()} for c in cards], open(os.path.join(TAKES, "picks.json"), "w"), indent=1, default=str)
    page(cards)


def page(cards):
    def setting_txt(c):
        s = c["settings"]
        if c["engine"] == "chatterbox":
            ref = " · voice prompt: a 12 s clip of Kokoro's built-in am_onyx (synthetic, Apache-2.0)" if s.get("ref") else " · built-in voice"
            return f"exaggeration {s['exaggeration']} · cfg_weight {s['cfg_weight']} · temperature {s['temperature']}{ref}"
        return f"voice {s['voice']} · speed {s['speed']}"

    def take_txt(t, n, rej):
        seed = f"seed {t['seed']} (best of {n}, {rej} rejected)" if t["engine"] == "chatterbox" else "one take (deterministic)"
        return (f"{seed} · {t['dur']:.2f} s · median F0 {t['f0']:.0f} Hz · longest pause {t['gap']:.2f} s · "
                f"SAPI heard: “{html.escape(t['hyp'])}” ({t['match'] * 100:.0f}% word match)")

    def audio(label, f):
        return f'<div class="pl"><span>{label}</span><audio controls preload="none" src="{f}"></audio></div>'

    out = []
    for i, c in enumerate(cards):
        name, lic, ver = ENGINE[c["engine"]]
        title = c["cand"].replace("cbo_", "Chatterbox + onyx prompt · ").replace("cb_", "Chatterbox · ").replace("ko_", "Kokoro · ")
        players = audio("Raw", c["files"]["raw"]) + audio(f"Trailer (pitch {c['st']:+.0f} semitone{'s' if abs(c['st']) > 1 else ''})", c["files"]["proc"])
        if "nopitch" in c["files"]:
            players += audio("Trailer, no pitch drop", c["files"]["nopitch"])
        if "ctx" in c["files"]:
            players += audio("Line 1 in the trailer (0:00–0:09)", c["files"]["ctx"])
        blurb = BLURB.get(c["cand"], "")
        out.append(f"""<article class="card{' extra' if c['extra'] else ''}">
<header><span class="num">{'' if c['extra'] else f'{i + 1:02d}'}</span><h2>{html.escape(title)}</h2></header>
<p class="blurb">{html.escape(blurb)}</p>
<dl><dt>Engine</dt><dd>{html.escape(name)} · {html.escape(ver)}</dd>
<dt>Licence</dt><dd>{lic} (commercial use allowed)</dd>
<dt>Settings</dt><dd>{html.escape(setting_txt(c))}</dd>
<dt>Line 1</dt><dd class="m">{take_txt(c['a'], c['n_a'], c['rej_a'])}</dd>
<dt>Line 2</dt><dd class="m">{take_txt(c['b'], c['n_b'], c['rej_b'])}</dd></dl>
<div class="players">{players}</div></article>""")
    main = "\n".join(o for o, c in zip(out, cards) if not c["extra"])
    extra = "\n".join(o for o, c in zip(out, cards) if c["extra"])
    doc = f"""<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>Trailer Voice Auditions</title>
<style>
:root{{--bg:#f4efe4;--card:#fffaf0;--ink:#1d1a16;--mute:#6b6257;--line:#dcd2c0;--accent:#a3271c;--gold:#9a7428}}
@media (prefers-color-scheme:dark){{:root:not([data-theme="light"]){{--bg:#14120f;--card:#1f1b16;--ink:#efe7d8;--mute:#a59a88;--line:#3a332a;--accent:#e0614f;--gold:#d2a955}}}}
:root[data-theme="dark"]{{--bg:#14120f;--card:#1f1b16;--ink:#efe7d8;--mute:#a59a88;--line:#3a332a;--accent:#e0614f;--gold:#d2a955}}
*{{box-sizing:border-box}}body{{margin:0;background:var(--bg);color:var(--ink);font:15px/1.5 system-ui,Segoe UI,sans-serif}}
main{{max-width:1080px;margin:0 auto;padding:28px 16px 60px}}h1{{font:600 28px/1.2 Georgia,serif;margin:0 0 6px}}
.lead{{color:var(--mute);max-width:760px}}.lines{{border-left:3px solid var(--accent);padding:4px 14px;margin:18px 0;font-family:Georgia,serif;font-size:17px}}
.grid{{display:grid;grid-template-columns:repeat(auto-fill,minmax(320px,1fr));gap:16px;margin-top:18px}}
.card{{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:16px}}
.card header{{display:flex;gap:10px;align-items:baseline}}.num{{color:var(--accent);font:700 14px monospace}}
h2{{font:600 18px/1.3 Georgia,serif;margin:0}}.blurb{{margin:6px 0 10px;color:var(--mute)}}
dl{{display:grid;grid-template-columns:76px 1fr;gap:4px 10px;margin:0 0 12px;font-size:13px}}dt{{color:var(--gold);font-weight:600}}dd{{margin:0}}.m{{color:var(--mute)}}
.pl{{display:flex;flex-direction:column;gap:2px;margin-top:8px}}.pl span{{font-size:12px;font-weight:600;letter-spacing:.03em;text-transform:uppercase;color:var(--mute)}}
audio{{width:100%;height:36px}}h3{{font:600 18px Georgia,serif;margin:36px 0 0}}.extra{{opacity:.92}}
.ref{{background:var(--card);border:1px solid var(--line);border-radius:10px;padding:12px 16px;margin-top:14px;max-width:520px}}
ul{{padding-left:18px}}code{{font-size:13px}}
</style></head><body><main>
<h1>Trailer narrator · voice auditions</h1>
<p class="lead">Free, commercially licensed TTS running locally on the RTX 4060. Only the engines' own voices: no real or commercial voice was cloned. Cards 03 and 04 prompt Chatterbox with a clip of Kokoro's built-in, synthetic am_onyx voice for a deeper timbre. Pick one (or say what to change: pace, intensity, pitch drop, reverb) and the full voiceover follows.</p>
<div class="lines">“She once stood above all under heaven… until the one she trusted most struck her down.”<br>“Idle Cultivation. Become the strongest again.”</div>
<ul class="lead">
<li><b>Raw</b>: the engine's output, trimmed and level-matched, nothing else.</li>
<li><b>Trailer</b>: pitch down 1 semitone (2 for Chatterbox's built-in voice, which sits higher), with the formants kept close to natural, warmth at 120 Hz, presence at 4 kHz, de-essing, firm compression, a short hall (1.3 s, 10% wet).</li>
<li><b>Trailer, no pitch drop</b>: the same chain without the pitch drop, in case the drop sounds unnatural.</li>
<li><b>In the trailer</b>: line 1 from 0:00.25 over the first 9 s of the 30 s upbeat mix, ducked the way <code>build_trailer.py --vo</code> ducks it, at −14 LUFS. In the storyboard this line spans 0:00–0:05, so a take longer than ~5 s would need a faster read.</li>
</ul>
<div class="ref">{audio("Reference: the same 9 s, music only", "_music_only.wav")}</div>
<div class="grid">{main}</div>
<h3>Also generated (the other Kokoro voices)</h3><div class="grid">{extra}</div>
</main></body></html>"""
    open(os.path.join(OUTD, "index.html"), "w", encoding="utf-8").write(doc)
    print("wrote", os.path.join(OUTD, "index.html"))


if __name__ == "__main__":
    {"prep": prep, "build": build}[sys.argv[1]]()
