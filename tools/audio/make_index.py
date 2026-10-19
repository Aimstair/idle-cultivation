"""Collects the M0 pilot files into the final folders (level-matched) and writes audio/index.html,
a listening page for every file.

  py tools/audio/make_index.py
"""
import os, re, glob
import numpy as np
from scipy.io import wavfile
from synth import loudness, write_wav

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
A = os.path.join(ROOT, "audio")

# 1. copy the M0 pilot into the final folders, level-matched to their category
SFX_CAT = {"ui_": -24, "prg_": -19, "hit_": -19, "enemy_": -18, "loot_": -20}
for p in glob.glob(os.path.join(A, "m0", "*.wav")):
    name = os.path.basename(p)[:-4]
    sr, x = wavfile.read(p)
    x = x.astype(float).T / 32768
    if name.startswith("mus_"):
        dest, data = "music", x * 1.0
        write_wav(os.path.join(A, dest, name + ".wav"), data)
        continue
    if name.startswith("stg_"):
        dest, data = "stingers", loudness(x, -17.0)
    else:
        tgt = next(v for k, v in SFX_CAT.items() if name.startswith(k))
        dest, data = "sfx", loudness(x, tgt)
    write_wav(os.path.join(A, dest, name + ".wav"), data, normalise=False)

# 2. descriptions from 11-Audio.md
doc = open(os.path.join(ROOT, "11-Audio.md"), encoding="utf-8").read()
desc = {}
for m in re.finditer(r"`([a-z0-9_]+)` ([^·`\n|]+)", doc):
    desc.setdefault(m.group(1), m.group(2).strip(" ·"))
for m in re.finditer(r"^\| `([a-z0-9_]+)` \| ([^|]+)\| ([^|]+)\|", doc, re.M):
    desc[m.group(1)] = (m.group(2).strip() + " · " + m.group(3).strip())

groups = [("Music loops", "music", True), ("Stingers", "stingers", False), ("Ambience beds", "ambience", True), ("Sound effects", "sfx", False)]
rows = []
total = 0
for title, folder, loop in groups:
    files = sorted(glob.glob(os.path.join(A, folder, "*.wav")))
    total += len(files)
    rows.append(f'<h2>{title} <small>{len(files)}</small></h2>')
    for p in files:
        n = os.path.basename(p)[:-4]
        sr, x = wavfile.read(p)
        dur = len(x) / sr
        rows.append(f'<div class="r"><b>{n}</b><span>{desc.get(n, "")} <i>{dur:.1f} s</i></span>'
                    f'<audio controls preload="none"{" loop" if loop else ""} src="{folder}/{n}.wav"></audio></div>')

html = f"""<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>Idle Cultivation · audio</title>
<style>
body{{margin:0;padding:24px 16px;background:#1A0804;color:#FFF3D6;font:15px/1.45 "Segoe UI",system-ui,sans-serif}}
h1{{font-size:22px;margin:0 0 4px;color:#FFE7A0}} p{{margin:0 0 10px;color:#E9D9C0;max-width:820px}}
h2{{font-size:15px;margin:26px 0 8px;color:#FFD45A;text-transform:uppercase;letter-spacing:.06em}} h2 small{{color:#C9B49A;font-weight:400}}
.r{{display:grid;grid-template-columns:190px 1fr 320px;gap:12px;align-items:center;padding:7px 10px;border-radius:8px;background:#2A1008;margin-bottom:5px}}
.r b{{color:#FFE7A0;font-weight:600}} .r span{{color:#C9B49A;font-size:13px}} .r i{{color:#8A7A6A;font-style:normal}} audio{{width:320px}}
@media (max-width:760px){{.r{{grid-template-columns:1fr}}audio{{width:100%}}}}
</style></head><body>
<h1>Idle Cultivation · audio library ({total} files)</h1>
<p>Synthesised in code (<code>tools/audio/</code>): physical models of guqin, guzheng, pipa, xiao, dizi, erhu, choir, bowls, bells, gongs and Chinese drums. Music and ambience loop seamlessly (loop is on). Rebuild this page with <code>py tools/audio/make_index.py</code>.</p>
{''.join(rows)}
</body></html>"""
open(os.path.join(A, "index.html"), "w", encoding="utf-8").write(html)
print("index:", total, "files")
