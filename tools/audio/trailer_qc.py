"""Dead-air and balance check for the trailer audio (store/trailer/video/audio/).

  py tools/audio/trailer_qc.py [30|15 ...] [--dir DIR] [--tag NAME] [--plot PNG] [--vs DIR]

For each cut it reads trailer_<cut>s_master.wav (and, when present, the score and sfx stems of the upbeat mix)
and reports:
  - short-term loudness (BS.1770 K-weighting, 400 ms windows, 100 ms hop) against the integrated level; every
    stretch more than 10 LU under it is listed
  - onsets (spectral flux on each stem; on the master when the stems are missing) and every gap with no onset for
    more than 0.75 s
  - "hit over music": for each SFX onset, the SFX stem's level over the score's in the 120 ms after it (median)
--vs DIR also loads an earlier set (e.g. a copy of the old masters) and draws both on the plot.
"""
import os, sys
import numpy as np
import soundfile as sf
from scipy.signal import lfilter

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
OUT = os.path.join(ROOT, "store", "trailer", "video", "audio")


def kweight(x, sr):
    """The BS.1770 K-weighting pre-filter (shelf + high-pass), coefficients for 48 kHz (re-derived otherwise)."""
    import math
    f0, G, Q = 1681.974450955533, 3.999843853973347, 0.7071752369554196
    K = math.tan(math.pi * f0 / sr)
    Vh = 10 ** (G / 20)
    Vb = Vh ** 0.4996667741545416
    a0 = 1 + K / Q + K * K
    b1 = [(Vh + Vb * K / Q + K * K) / a0, 2 * (K * K - Vh) / a0, (Vh - Vb * K / Q + K * K) / a0]
    a1 = [1, 2 * (K * K - 1) / a0, (1 - K / Q + K * K) / a0]
    f0, Q = 38.13547087602444, 0.5003270373238773
    K = math.tan(math.pi * f0 / sr)
    a2 = [1, 2 * (K * K - 1) / (1 + K / Q + K * K), (1 - K / Q + K * K) / (1 + K / Q + K * K)]
    b2 = [1, -2, 1]
    return lfilter(b2, a2, lfilter(b1, a1, x, axis=-1), axis=-1)


def short_term(x, sr, win=0.4, hop=0.1):
    y = kweight(x, sr) ** 2
    ms = y.sum(axis=0)
    w, h = int(win * sr), int(hop * sr)
    c = np.concatenate([[0], np.cumsum(ms)])
    starts = np.arange(0, len(ms) - w + 1, h)
    p = (c[starts + w] - c[starts]) / w
    lk = -0.691 + 10 * np.log10(p + 1e-12)
    return starts / sr + win / 2, lk, p


def integrated(p, lk):
    """Gated integrated loudness from 400 ms block powers (absolute -70, relative -10)."""
    g = p[lk > -70]
    rel = -0.691 + 10 * np.log10(g.mean()) - 10
    g2 = p[(lk > -70) & (lk > rel)]
    return -0.691 + 10 * np.log10(g2.mean())


def onsets(x, sr, rise_db=7.0, floor_db=-36.0, min_gap=0.08, ref=None):
    """Onset times: in each of three bands (lows, mids, highs) the level in 5 ms frames rises by more than rise_db
    over the quietest of the 40 ms before it, while loud enough to hear (above the mix's loudest frame
    + floor_db, and above -60 dBFS)."""
    from scipy.signal import butter, sosfilt
    m = x.mean(axis=0)
    hop = int(0.005 * sr)
    n = len(m) // hop
    strength = np.zeros(n)
    loud = np.zeros(n, bool)
    for kind, f in (("lowpass", 180), ("bandpass", (180, 2500)), ("highpass", 2500)):
        y = sosfilt(butter(2, f, kind, fs=sr, output="sos"), m)
        e = 10 * np.log10((y[:n * hop].reshape(n, hop) ** 2).mean(axis=1) + 1e-12)
        e = np.convolve(e, np.ones(3) / 3, mode="same")
        back = np.lib.stride_tricks.sliding_window_view(np.concatenate([np.full(8, e[0]), e]), 8)[:n].min(axis=1)
        r = e - back
        ok = (e > max((e.max() if ref is None else ref) + floor_db, -60))
        strength = np.maximum(strength, np.where(ok, r, 0))
        loud |= ok
    out, last = [], -1.0
    for i in range(1, n - 1):
        if strength[i] > rise_db and strength[i] >= strength[i - 1] and strength[i] >= strength[i + 1]:
            t = i * hop / sr
            if t - last > min_gap:
                out.append(t)
                last = t
    return np.array(out)


def runs(mask, times, min_len):
    out, start = [], None
    for i, m in enumerate(mask):
        if m and start is None:
            start = i
        if (not m or i == len(mask) - 1) and start is not None:
            end = i if not m else i + 1
            if times[end - 1] - times[start] + 0.1 >= min_len:
                out.append((times[start] - 0.05, times[end - 1] + 0.05))
            start = None
    return out


def analyse(d, cut, tag):
    x, sr = sf.read(os.path.join(d, f"trailer_{cut}s_master.wav"), always_2d=True)
    x = x.T
    t, lk, p = short_term(x, sr)
    I = integrated(p, lk)
    quiet = runs(lk < I - 10, t, 0.3)
    soft = runs(lk < I - 6, t, 0.5)
    sp, xp = os.path.join(d, f"trailer_{cut}s_score_upbeat.wav"), os.path.join(d, f"trailer_{cut}s_sfx_upbeat.wav")
    res = dict(t=t, lk=lk, I=I, quiet=quiet, soft=soft, dur=x.shape[1] / sr)
    if os.path.exists(sp) and os.path.exists(xp):
        s = sf.read(sp, always_2d=True)[0].T
        f = sf.read(xp, always_2d=True)[0].T
        mm = (s + f).mean(axis=0)
        hop = int(0.005 * sr)
        ref = 10 * np.log10((mm[:len(mm) // hop * hop].reshape(-1, hop) ** 2).mean(axis=1).max() + 1e-12) - 6  # a band's share
        on_m, on_s = onsets(s, sr, ref=ref), onsets(f, sr, ref=ref)
        allon = np.sort(np.concatenate([on_m, on_s]))
        # hit over music: sfx vs score RMS in the 120 ms after each sfx onset
        w = int(0.12 * sr)
        hom = []
        for o in on_s:
            i = int(o * sr)
            a = np.sqrt(np.mean(f[:, i:i + w] ** 2)) + 1e-9
            b = np.sqrt(np.mean(s[:, i:i + w] ** 2)) + 1e-9
            if 20 * np.log10(a) > -45:
                hom.append(20 * np.log10(a / b))
        res.update(on_m=on_m, on_s=on_s, hom=np.median(hom) if hom else float("nan"), nhits=len(hom))
    else:
        allon = onsets(x, sr)
    res["on"] = allon
    edges = np.concatenate([[0.0], allon, [res["dur"]]])
    if "on_s" in res:
        e2 = np.concatenate([[0.0], res["on_s"], [res["dur"]]])
        res["sgaps"] = [(a, b) for a, b in zip(e2[:-1], e2[1:]) if b - a > 0.75]
    res["gaps"] = [(a, b) for a, b in zip(edges[:-1], edges[1:]) if b - a > 0.75]
    return res


def report(r, cut, tag):
    print(f"\n== {tag} {cut}s: integrated {r['I']:.1f} LUFS (from 400 ms blocks), short-term min {r['lk'].min():.1f}, "
          f"{len(r['on'])} onsets" + (f" ({len(r['on_m'])} music, {len(r['on_s'])} sfx), hit over music median {r['hom']:+.1f} dB over {r['nhits']} hits" if "on_m" in r else ""))
    print("   quiet (> 10 LU under integrated, >= 0.3 s):", ", ".join(f"{a:.1f}-{b:.1f} ({b - a:.1f} s, min {r['lk'][(r['t'] >= a) & (r['t'] <= b)].min() - r['I']:+.0f} LU)" for a, b in r["quiet"]) or "none")
    print("   soft (> 6 LU under integrated, >= 0.5 s):", ", ".join(f"{a:.1f}-{b:.1f} ({b - a:.1f} s, min {r['lk'][(r['t'] >= a) & (r['t'] <= b)].min() - r['I']:+.0f} LU)" for a, b in r["soft"]) or "none")
    print("   no onset for > 0.75 s:", ", ".join(f"{a:.2f}-{b:.2f} ({b - a:.2f} s)" for a, b in r["gaps"]) or "none")
    if "sgaps" in r:
        print(f"   no SFX onset for > 0.75 s ({sum(b - a for a, b in r['sgaps']):.1f} s in all):", ", ".join(f"{a:.2f}-{b:.2f}" for a, b in r["sgaps"]) or "none")


if __name__ == "__main__":
    a = sys.argv[1:]
    cuts = [x for x in a if x.isdigit()] or ["30", "15"]
    d = a[a.index("--dir") + 1] if "--dir" in a else OUT
    tag = a[a.index("--tag") + 1] if "--tag" in a else "now"
    vs = a[a.index("--vs") + 1] if "--vs" in a else None
    plot = a[a.index("--plot") + 1] if "--plot" in a else None
    R, V = {}, {}
    for c in cuts:
        if vs:
            V[c] = analyse(vs, c, "before")
            report(V[c], c, "before")
        R[c] = analyse(d, c, tag)
        report(R[c], c, tag)
    if plot:
        import matplotlib
        matplotlib.use("Agg")
        import matplotlib.pyplot as plt
        fig, axs = plt.subplots(len(cuts), 1, figsize=(16, 4.2 * len(cuts)))
        axs = np.atleast_1d(axs)
        for ax, c in zip(axs, cuts):
            if c in V:
                ax.plot(V[c]["t"], V[c]["lk"], color="#c0392b", lw=1, alpha=.7, label=f"before (I {V[c]['I']:.1f})")
                ax.axhline(V[c]["I"] - 10, color="#c0392b", ls=":", lw=.8)
            ax.plot(R[c]["t"], R[c]["lk"], color="#1f5fa8", lw=1.4, label=f"{tag} (I {R[c]['I']:.1f})")
            ax.axhline(R[c]["I"] - 10, color="#1f5fa8", ls="--", lw=.8, label="integrated - 10 LU")
            for o in R[c]["on"]:
                ax.axvline(o, ymin=0, ymax=.04, color="#1f5fa8", lw=.6)
            for g0, g1 in R[c]["gaps"]:
                ax.axvspan(g0, g1, color="#f39c12", alpha=.15)
            ax.set_xlim(0, R[c]["dur"])
            ax.set_ylim(-60, -4)
            ax.set_xticks(np.arange(0, R[c]["dur"] + .01, 1))
            ax.grid(alpha=.25)
            ax.set_title(f"{c} s master: short-term loudness (400 ms / 100 ms hop), LUFS; ticks = onsets, orange = no onset > 0.75 s")
            ax.legend(loc="lower right")
        fig.tight_layout()
        fig.savefig(plot, dpi=90)
        print("plot ->", plot)
