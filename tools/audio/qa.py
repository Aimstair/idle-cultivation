"""Audio QA without ears: levels, clipping, loop-seam check and a spectrogram strip per file.

  py tools/audio/qa.py audio/music [out.png]
"""
import sys, glob, os
import numpy as np
from scipy.io import wavfile
from scipy.signal import spectrogram, butter, sosfilt
from PIL import Image, ImageDraw


def check(path):
    sr, x = wavfile.read(path)
    x = x.astype(float) / 32768
    m = x if x.ndim == 1 else x.mean(1)
    rms = 20 * np.log10(np.sqrt(np.mean(m ** 2)) + 1e-12)
    pk = 20 * np.log10(np.max(np.abs(x)) + 1e-12)
    two = np.concatenate([m, m])
    d = np.abs(np.diff(two))
    L = len(m)
    line = f"{os.path.basename(path):24s} {L / sr:6.1f}s  peak {pk:5.1f} dB  rms {rms:5.1f} dB  clip {int(np.sum(np.abs(x) > 0.999))}"
    if os.path.basename(path).startswith("mus_") or os.path.basename(path).startswith("amb_"):
        line += f"  seam step {d[L - 1]:.4f} (median {np.median(d):.4f})"
    print(line)
    return sr, m


def strip(sr, m, w=1400, h=150):
    f, t, S = spectrogram(m, sr, nperseg=2048, noverlap=1024)
    k = f < 9000
    S = 10 * np.log10(S[k] + 1e-10)
    S = np.clip((S - S.max() + 80) / 80, 0, 1)
    return Image.fromarray((S[::-1] * 255).astype(np.uint8)).resize((w, h)).convert("RGB")


if __name__ == "__main__":
    folder = sys.argv[1]
    out = sys.argv[2] if len(sys.argv) > 2 else None
    tiles = []
    for p in sorted(glob.glob(os.path.join(folder, "*.wav"))):
        sr, m = check(p)
        if out:
            tiles.append((os.path.basename(p), strip(sr, m)))
    if out and tiles:
        img = Image.new("RGB", (1400, len(tiles) * 170), "black")
        d = ImageDraw.Draw(img)
        for i, (n, s) in enumerate(tiles):
            d.text((4, i * 170 + 2), n + "  (0-9 kHz, full length)", fill="yellow")
            img.paste(s, (0, i * 170 + 18))
        img.save(out)
