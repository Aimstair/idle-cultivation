# Trailer video

The animated trailer from the approved storyboard (`store/trailer/storyboard/storyboard.html`, script in `store/trailer/SCRIPT.md`). Every frame is drawn in code from the game's own art, and the sound is the project's synthesised score plus the game's sound effects.

| File | What |
|---|---|
| `idle_cultivation_trailer_30s_16x9.mp4` | 30 s hero cut, 1920×1080, for YouTube and the Google Play promo video. End card: PRE-REGISTER NOW |
| `idle_cultivation_trailer_30s_9x16.mp4` | 30 s, 1080×1920, for TikTok, Reels, Shorts and ads |
| `idle_cultivation_trailer_15s_16x9.mp4`, `_15s_9x16.mp4` | the 15 s cutdown |
| `idle_cultivation_trailer_30s_16x9_playfree.mp4`, `_30s_9x16_playfree.mp4` | the launch end card: PLAY FREE NOW |
| `*_poster.png` | one poster frame per video (the end card, full size) |
| `*_contact.jpg` | a contact sheet of one frame per second, for review |
| `audio/trailer_<cut>s_master.wav` | the final mix: −14 LUFS integrated, true peak ≤ −1 dBTP, 48 kHz (git-ignored, rebuilt) |
| `audio/trailer_<cut>s_score.wav`, `_sfx.wav`, `_mix.wav` | the two stems, and the limited mix before loudness normalisation (git-ignored) |

**Specs (all MP4s):**
- 30 fps, H.264 High, yuv420p, BT.709;
- AAC-LC 48 kHz stereo, 192 kb/s;
- `+faststart`, one keyframe a second.

## Rebuild

From the repo root. Needs Node with puppeteer-core in `tools/export/node_modules` (`npm install` there once), Chrome, Python 3 with numpy, scipy and soundfile, and ffmpeg. `ffmpeg` is found on PATH, through the `FFMPEG` env var, or in the WinGet Gyan build.

```sh
# 1. sound cues from the timeline, then the trailer audio (new trl_* ids, both scores, mixes, masters)
node tools/trailer/video.js cues
py tools/audio/build_trailer.py              # add --mix to only remix with the scores already built

# 2. frames -> segments (headless Chromes in parallel; with 12 GB RAM use --workers 3: ~9 min per 30 s cut.
#    Segments are 5 s chunks; a finished chunk leaves a .done marker, so an interrupted run resumes)
node tools/trailer/video.js frames 30 16x9 --workers 3
node tools/trailer/video.js frames 30 9x16 --workers 3
node tools/trailer/video.js frames 15 16x9 --workers 3
node tools/trailer/video.js frames 15 9x16 --workers 3
node tools/trailer/video.js frames 30 16x9 --cta play --workers 3   # only re-renders the end-card segment
node tools/trailer/video.js frames 30 9x16 --cta play --workers 3

# 3. segments + master WAV -> MP4
node tools/trailer/video.js mux 30 16x9                 # likewise 30 9x16, 15 16x9, 15 9x16
node tools/trailer/video.js mux 30 16x9 --cta play      # and 30 9x16 --cta play

# 4. poster frames and contact sheets
py tools/trailer/review.py
```

- `--preview` on `frames` and `mux` renders every 3rd frame at half size (10 fps) into `_work/`. Use it to check timing quickly.
- To look at one moment, open `tools/trailer/video.html?cut=30&clean=1&t=12.3` (add `&v=916` for vertical) in Chrome. Start Chrome with `--allow-file-access-from-files`.
- Intermediate segments live in `_work/` (git-ignored).

## How it is built

- `tools/trailer/timeline.js` is the single source of timing. It holds each cut's shots (storyboard panels P01–P18), their beats, the transitions, the full-frame flashes, and every sound cue. The picture and the audio both read it, so the hits stay in sync: a seal stamp, its thunder and `ui_stamp` share one number.
- `tools/trailer/anim.js`, `anim2.js` and `anim3.js` draw each shot as a function of time, in both framings.
  - Camera: push-ins, parallax depths, shake, sway and tilt.
  - Effects: seal stamps, gold rings, number pops, qi rings, bolts, shards and comet tails.
  - Everything is driven by `t`. Nothing runs on wall-clock time.
- `tools/trailer/compose.js` composes a frame. It draws one shot, or two inside a transition: the ink wipe (a port of `ui/kit/ink_wipe.dart`), a whip pan with directional motion blur, a dissolve, or the diagonal split. Then it adds the flashes and fades.
- `tools/trailer/video.js` renders contiguous frame ranges in parallel headless Chromes. Each one pipes PNG screenshots into ffmpeg as an x264 yuv444p segment, so no PNG sequence touches the disk. The end card is a separate segment, so the "Play free" variants only re-render that part.
- `tools/audio/build_trailer.py` synthesises the new ids into `audio/trailer/`: `trl_guqin_open`, `trl_breath`, `trl_wind`, `trl_whoosh`, `trl_guqin_end`, `trl_score_30s` and `trl_score_15s`. It then mixes them with the game's existing SFX at the cue times.
  - A true-peak look-ahead limiter brings the mix near −14 LUFS.
  - Two-pass ffmpeg `loudnorm` (linear mode) finishes it.
