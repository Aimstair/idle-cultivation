"""WAV -> OGG Vorbis for the game: audio/**/*.wav into the mirror tree audio_ogg/ (git-ignored).

  py tools/audio/encode.py [--force] [filters...]

Music, ambience and stingers stay stereo at Vorbis q0.4 (~128 kbps); SFX go mono at q0.3.
Loudness follows 11-Audio §7: music -18 LUFS and ambience -26 LUFS (BS.1770 K-weighted, gated);
stingers and SFX keep the per-category levels the build scripts gave them. Every file is held to a
true peak of -1 dBTP. The gain is one constant per file and the decoded frame count is checked against
the WAV, so seamless loops stay seamless (Vorbis in OGG trims to the exact length, no padding).
Up-to-date files (OGG newer than its WAV) are skipped. Filters match path substrings.
"""
import os, sys, glob
import numpy as np
import soundfile as sf
from scipy.signal import lfilter, resample_poly

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
SRC = os.path.join(ROOT, "audio")
OUT = os.path.join(ROOT, "audio_ogg")
QUALITY = {"music": 0.4, "ambience": 0.4, "stinger": 0.4, "sfx": 0.3}
LUFS = {"music": -18.0, "ambience": -26.0}
CEILING = -1.0


def category(name):
    return {"mus": "music", "amb": "ambience", "stg": "stinger"}.get(name.split("_")[0], "sfx")


def k_filter(x, sr):
    # BS.1770 K-weighting (high shelf + RLB high pass), coefficients derived for any sample rate
    w = 2 * np.pi * 1500 / sr
    A, al = 10 ** (4 / 40), np.sin(w) / (2 / np.sqrt(2))
    c, s = np.cos(w), 2 * np.sqrt(A) * al
    b1 = [A * ((A + 1) + (A - 1) * c + s), -2 * A * ((A - 1) + (A + 1) * c), A * ((A + 1) + (A - 1) * c - s)]
    a1 = [(A + 1) - (A - 1) * c + s, 2 * ((A - 1) - (A + 1) * c), (A + 1) - (A - 1) * c - s]
    w = 2 * np.pi * 38 / sr
    al, c = np.sin(w) / (2 * 0.5), np.cos(w)
    b2 = [(1 + c) / 2, -(1 + c), (1 + c) / 2]
    a2 = [1 + al, -2 * c, 1 - al]
    return lfilter(b2, a2, lfilter(b1, a1, x, axis=0), axis=0)


def lufs(x, sr):
    y = k_filter(x.reshape(len(x), -1), sr)
    n, hop = int(0.4 * sr), int(0.1 * sr)
    if len(y) < n:
        return -0.691 + 10 * np.log10(np.sum(np.mean(y ** 2, 0)) + 1e-12)
    z = np.array([np.sum(np.mean(y[i:i + n] ** 2, 0)) for i in range(0, len(y) - n + 1, hop)])
    l = -0.691 + 10 * np.log10(z + 1e-12)
    z = z[l > -70]
    if not len(z):
        return -70.0
    rel = -0.691 + 10 * np.log10(np.mean(z)) - 10
    z = z[-0.691 + 10 * np.log10(z) > rel]
    return -0.691 + 10 * np.log10(np.mean(z))


def true_peak(x):
    return 20 * np.log10(np.max(np.abs(resample_poly(x, 4, 1, axis=0))) + 1e-12)


def write_ogg(path, y, sr, q):
    tmp = path + ".tmp"
    with sf.SoundFile(tmp, "w", sr, y.shape[1] if y.ndim > 1 else 1, format="OGG", subtype="VORBIS",
                      compression_level=1 - q) as f:
        for i in range(0, len(y), 65536):
            f.write(y[i:i + 65536])
    os.replace(tmp, path)


def encode(wav, ogg):
    x, sr = sf.read(wav, dtype="float64", always_2d=True)
    name = os.path.splitext(os.path.basename(wav))[0]
    cat = category(name)
    if cat == "sfx":
        x = x.mean(1, keepdims=True)
    loud = lufs(x, sr)
    tp = true_peak(x)
    gain = (LUFS[cat] - loud) if cat in LUFS else 0.0
    gain = min(gain, CEILING - tp)
    y = (x * 10 ** (gain / 20)).astype(np.float32)
    y = y[:, 0] if y.shape[1] == 1 else y
    write_ogg(ogg, y, sr, QUALITY[cat])
    d, _ = sf.read(ogg, dtype="float32", always_2d=True)
    if len(d) != len(x):
        raise SystemExit(f"{name}: decoded {len(d)} frames, WAV has {len(x)} (loop would drift)")
    over = 20 * np.log10(np.max(np.abs(d)) + 1e-12) - CEILING
    if over > 0.3:   # codec overshoot: take it off and encode again
        gain -= over
        y = (x * 10 ** (gain / 20)).astype(np.float32)
        y = y[:, 0] if y.shape[1] == 1 else y
        write_ogg(ogg, y, sr, QUALITY[cat])
        d, _ = sf.read(ogg, dtype="float32", always_2d=True)
    line = f"  {name:24s} {cat:8s} {len(x) / sr:6.1f}s  {loud:6.1f} LUFS  gain {gain:+5.1f} dB  " \
           f"{os.path.getsize(ogg) / 1024:7.0f} kB  {os.path.getsize(ogg) * 8 / 1000 / (len(x) / sr):4.0f} kbps"
    if cat in ("music", "ambience"):
        m = d.mean(1)
        step, med = abs(m[0] - m[-1]), np.median(np.abs(np.diff(m)))
        line += f"  seam {step:.4f} (median step {med:.4f})"
    print(line)


if __name__ == "__main__":
    force = "--force" in sys.argv
    filters = [a for a in sys.argv[1:] if not a.startswith("--")]
    wavs = sorted(glob.glob(os.path.join(SRC, "**", "*.wav"), recursive=True))
    if filters:
        wavs = [w for w in wavs if any(q in w.replace("\\", "/") for q in filters)]
    made = skipped = 0
    for wav in wavs:
        ogg = os.path.join(OUT, os.path.relpath(wav, SRC))[:-4] + ".ogg"
        if not force and os.path.exists(ogg) and os.path.getmtime(ogg) > os.path.getmtime(wav):
            skipped += 1
            continue
        os.makedirs(os.path.dirname(ogg), exist_ok=True)
        encode(wav, ogg)
        made += 1
    total = sum(os.path.getsize(p) for p in glob.glob(os.path.join(OUT, "**", "*.ogg"), recursive=True))
    print(f"{len(wavs)} WAVs, {made} encoded, {skipped} up to date, audio_ogg/ {total / 1e6:.1f} MB")
