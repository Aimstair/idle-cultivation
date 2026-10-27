"""Generate the raw voice-audition takes for the trailer narrator (run with the venv's Python, see README.md).

    .venv\\Scripts\\python.exe gen_auditions.py [chatterbox] [kokoro]

Writes every take (several seeds per Chatterbox setting, every Kokoro deep voice) at the engine's native rate to
tools/voice/_takes/<engine>/<candidate>_<line>_s<seed>.wav plus takes.json. pick_and_process.py then measures them,
keeps the best seed per candidate and builds the audition page.
"""
import json, os, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
os.environ.setdefault("HF_HOME", os.path.join(HERE, ".hf"))  # model caches stay inside tools/voice/
os.environ.setdefault("HF_HUB_DISABLE_SYMLINKS_WARNING", "1")
import numpy as np
import soundfile as sf
import torch

TAKES = os.path.join(HERE, "_takes")

# the two audition lines (ASCII ellipses: both engines read "..." as a held pause)
LINES = {
    "a": "She once stood above all under heaven... until the one she trusted most struck her down.",
    "b": "Idle Cultivation. Become the strongest again.",
}

# Chatterbox (built-in voice only, no cloning): exaggeration raises intensity, a lower cfg_weight slows the pace
# cbo_*: Chatterbox voice-prompted with REF_ONYX, a clip of Kokoro's own built-in am_onyx voice (synthetic, Apache-2.0),
# for a deeper timbre than Chatterbox's built-in voice (median F0 ~140 Hz, rising to 170-250 Hz with exaggeration)
CHATTERBOX = {
    "cb_measured":  dict(exaggeration=0.45, cfg_weight=0.30, temperature=0.70),
    "cb_weighty":   dict(exaggeration=0.65, cfg_weight=0.30, temperature=0.75),
    "cb_intense":   dict(exaggeration=0.90, cfg_weight=0.25, temperature=0.80),
    "cbo_measured": dict(exaggeration=0.50, cfg_weight=0.30, temperature=0.70, ref="onyx"),
    "cbo_dramatic": dict(exaggeration=0.70, cfg_weight=0.25, temperature=0.75, ref="onyx"),
}
REF_TEXT = ("In the age of the nine heavens, the sects rose and fell like the tides. Mountains were carved by a single "
            "sword, and the old masters spoke of a power that could outlast the stars themselves.")
CB_SEEDS = [11, 23, 37, 52, 68, 85]

# Kokoro-82M deep male voices, slightly slowed
KOKORO = ["am_onyx", "am_fenrir", "am_michael", "bm_george", "bm_lewis", "bm_daniel"]
KOKORO_SPEED = 0.88


def make_ref(name):
    """A ~12 s reference clip of a Kokoro built-in voice, for Chatterbox's voice prompt."""
    p = os.path.join(TAKES, f"ref_{name}.wav")
    if not os.path.exists(p):
        from kokoro import KPipeline
        pipe = KPipeline(lang_code="a", repo_id="hexgrad/Kokoro-82M")
        x = np.concatenate([np.asarray(a.detach().cpu() if hasattr(a, "detach") else a)
                            for _, _, a in pipe(REF_TEXT, voice=f"am_{name}", speed=0.85) if a is not None])
        sf.write(p, x.astype(np.float32), 24000, subtype="FLOAT")
        print(f"reference {p}: {len(x) / 24000:.1f} s", flush=True)
    return p


def run_chatterbox(meta):
    from chatterbox.tts import ChatterboxTTS
    model = ChatterboxTTS.from_pretrained(device="cuda")
    out = os.path.join(TAKES, "chatterbox")
    os.makedirs(out, exist_ok=True)
    for cand, kw in CHATTERBOX.items():
        for line, text in LINES.items():
            for seed in CB_SEEDS:
                torch.manual_seed(seed)
                np.random.seed(seed)
                t0 = time.time()
                gk = {k: v for k, v in kw.items() if k != "ref"}
                if kw.get("ref"):
                    gk["audio_prompt_path"] = make_ref(kw["ref"])
                wav = model.generate(text, **gk)
                x = wav.squeeze(0).detach().cpu().numpy().astype(np.float32)
                p = os.path.join(out, f"{cand}_{line}_s{seed}.wav")
                sf.write(p, x, model.sr, subtype="FLOAT")  # float: Chatterbox peaks can pass 1.0
                meta.append(dict(engine="chatterbox", cand=cand, line=line, seed=seed, path=os.path.relpath(p, HERE),
                                 sr=model.sr, settings=kw, gen_s=round(time.time() - t0, 2)))
                print(f"{cand} {line} s{seed}: {len(x) / model.sr:.2f} s ({time.time() - t0:.1f} s)", flush=True)


def run_kokoro(meta):
    from kokoro import KPipeline
    out = os.path.join(TAKES, "kokoro")
    os.makedirs(out, exist_ok=True)
    pipes = {}
    for v in KOKORO:
        lang = v[0]  # 'a' American, 'b' British
        if lang not in pipes:
            pipes[lang] = KPipeline(lang_code=lang, repo_id="hexgrad/Kokoro-82M")
        for line, text in LINES.items():
            chunks = [a.detach().cpu().numpy() if hasattr(a, "detach") else np.asarray(a)
                      for _, _, a in pipes[lang](text, voice=v, speed=KOKORO_SPEED) if a is not None]
            x = np.concatenate(chunks).astype(np.float32)
            p = os.path.join(out, f"ko_{v}_{line}_s0.wav")
            sf.write(p, x, 24000, subtype="FLOAT")
            meta.append(dict(engine="kokoro", cand=f"ko_{v}", line=line, seed=0, path=os.path.relpath(p, HERE), sr=24000,
                             settings=dict(voice=v, speed=KOKORO_SPEED)))
            print(f"ko_{v} {line}: {len(x) / 24000:.2f} s", flush=True)


if __name__ == "__main__":
    which = [a for a in sys.argv[1:] if a in ("chatterbox", "kokoro")] or ["kokoro", "chatterbox"]
    mp = os.path.join(TAKES, "takes.json")
    os.makedirs(TAKES, exist_ok=True)
    meta = [m for m in (json.load(open(mp)) if os.path.exists(mp) else []) if m["engine"] not in which]
    for w in which:
        {"chatterbox": run_chatterbox, "kokoro": run_kokoro}[w](meta)
        json.dump(meta, open(mp, "w"), indent=1)
    print("wrote", mp)
