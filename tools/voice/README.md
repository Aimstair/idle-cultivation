# Local TTS for the trailer voiceover

Free, commercially licensed text-to-speech that runs on this PC (RTX 4060, CUDA). Used for the trailer narrator
(`store/trailer/voice/`). Everything lives in this folder; the global Python is untouched.

## Engines and licences

| Engine | Package | Code licence | Weights licence | Notes |
|---|---|---|---|---|
| **Chatterbox** (Resemble AI), main | `chatterbox-tts` 0.1.7 | MIT | MIT (`ResembleAI/chatterbox` on Hugging Face) | `exaggeration` (intensity) and `cfg_weight` (lower = slower, more deliberate). Built-in voice only. The output carries Resemble's inaudible Perth watermark |
| **Kokoro-82M** (hexgrad), fallback | `kokoro` 0.9.4 (+ `misaki`, spaCy `en_core_web_sm`, MIT) | Apache-2.0 | Apache-2.0 (`hexgrad/Kokoro-82M`) | Deep male voices: `am_onyx`, `am_fenrir`, `am_michael`, `bm_george`, `bm_lewis`, `bm_daniel` |

Not used, on purpose: XTTS-v2 and F5-TTS weights (non-commercial licences), Edge TTS (a Microsoft online service),
and any cloning of a commercial voice (the auditions only use the engines' built-in voices).

## Setup (once)

From `tools/voice/`, in Git Bash. `uv` is at `C:\Users\Eric\.local\bin\uv.exe`.

```sh
export UV_PYTHON_INSTALL_DIR="$PWD/.python" UV_CACHE_DIR="$PWD/.uvcache"
uv python install 3.11                     # Chatterbox needs 3.10/3.11; installs into tools/voice/.python
uv venv .venv --python 3.11
uv pip install --python .venv/Scripts/python.exe --no-cache torch==2.6.0 torchaudio==2.6.0 --index-url https://download.pytorch.org/whl/cu124
uv pip install --python .venv/Scripts/python.exe --no-cache chatterbox-tts kokoro soundfile scipy "setuptools<81"
```

- `setuptools<81`: Chatterbox's watermarker (`resemble-perth`) still imports `pkg_resources`, which setuptools 81+
  removed. Without the pin, `ChatterboxTTS.from_pretrained` fails with `'NoneType' object is not callable`.
- Model weights download on first use into `tools/voice/.hf/` (the scripts set `HF_HOME`): Chatterbox ~3.0 GB,
  Kokoro ~0.3 GB. Kokoro also installs spaCy's `en_core_web_sm` into the venv on its first run.

Disk use (2026-10-27, `du`): `.venv` 5.4 GB (CUDA torch is most of it), `.hf` 3.3 GB (models), `.python` 81 MB,
`_takes` 59 MB, the audition WAVs 102 MB. Free space on C: went from 15.1 GB to 9.4 GB. To remove everything,
delete `.venv`, `.python`, `.hf` and `_takes`.

## Auditions

```sh
.venv/Scripts/python.exe gen_auditions.py            # raw takes -> _takes/ (Chatterbox: 3 settings x 6 seeds x 2 lines; Kokoro: 6 voices)
.venv/Scripts/python.exe process_auditions.py prep   # metrics + 16 kHz copies + _takes/_16k/list.txt
```

Then the rough transcript check with the Windows built-in recogniser (no install). Paste this into PowerShell from
the repo root. `sapi_transcribe.ps1` holds the same loop, if the execution policy lets you run scripts:

```powershell
Add-Type -AssemblyName System.Speech
$culture = New-Object System.Globalization.CultureInfo 'en-US'
& { foreach ($f in Get-Content "tools\voice\_takes\_16k\list.txt") {
    $e = New-Object System.Speech.Recognition.SpeechRecognitionEngine $culture
    $e.LoadGrammar((New-Object System.Speech.Recognition.DictationGrammar)); $e.SetInputToWaveFile($f)
    $w = @(); $c = @()
    try { while ($true) { $r = $e.Recognize(); if ($null -eq $r) { break }; $w += $r.Text; $c += $r.Confidence } } catch { }
    $e.Dispose(); $m = 0; if ($c.Count) { $m = ($c | Measure-Object -Average).Average }
    "{0}`t{1}`t{2:N3}" -f $f, ($w -join ' '), $m } } | Out-File -Encoding utf8 "tools\voice\_takes\_16k\transcripts.tsv"
```

```sh
.venv/Scripts/python.exe process_auditions.py build  # pick the best seed, trailer chain, in-context mixes, page
```

Output: `store/trailer/voice/auditions/index.html` and its WAVs (48 kHz, git-ignored, rebuilt by the steps above).
The in-context mixes read the upbeat stems in `store/trailer/video/audio/` (rebuild with `py tools/audio/build_trailer.py`).

## The trailer voice chain (`process_auditions.py`)

1. Trim, normalise speech to −20 dBFS RMS, 60 Hz high-pass.
2. Pitch −1 semitone: a tape-style resample, WSOLA back to the original length, then a cepstral-envelope
   correction so the formants only drop a quarter as far (no chipmunk-in-reverse).
3. EQ: +3 dB low shelf at 120 Hz, −1.5 dB at 300 Hz, +2.5 dB presence at 4 kHz, +1 dB air at 11 kHz.
4. Split-band de-esser (5–9 kHz detector, up to 8 dB off above 4.5 kHz).
5. Compressor: −24 dB threshold, 3.5:1, 4 ms / 100 ms, soft knee.
6. Short hall from `tools/audio/synth.py` (`reverb_ir`, RT60 1.3 s, 10% wet), then a −1 dBFS peak limiter.

For the final VO: `py tools/audio/build_trailer.py 30 --mix --vo <vo_30.wav>` ducks the music under it.
