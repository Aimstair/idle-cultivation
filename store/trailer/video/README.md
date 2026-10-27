# Trailer video

The animated trailer from the approved storyboard (`store/trailer/storyboard/storyboard.html`, script in `store/trailer/SCRIPT.md`). Every frame is drawn in code from the game's own art, and the sound is the project's synthesised score plus the game's sound effects.

- **Music (2026-10-27):** an upbeat, ad-style score: trap / EDM drums and an 808 under dizi, erhu and guzheng, with a 2-bar hook. The earlier cinematic guqin and taiko score can still be built for comparison (`--score orchestral`). Compare the two with `audio/compare.html`.
- **Livelier mix (2026-10-27, after the first viewing):** the dead air is gone. Every cut, wipe, whip pan and text slam has a whoosh or swish. Each headline plate lands with a plate hit and a sub drop. Number pops sparkle, counters tick, and every scene has its own ambience bed. The betrayal keeps its stop, but the silence after the crack is now 0.25 s, followed by a dark heartbeat bed. The boss keeps an audible half-time groove under the stinger, and chant shots, fills and ear candy run through every section. Measured with `tools/audio/trailer_qc.py`: no stretch more than 10 LU under the integrated level except the final fade, and no 0.75 s without an onset.
- **Story intro (2026-10-27, user):** the upbeat score now holds its beat until the build. 0–3 s is the past life: solemn, majestic and a little sad (the hook's first bar at half speed on erhu over low strings, a low choir, guqin and slow taiko). 3–4 s is the betrayal as horror: the glory is sucked into a dissonant string stab, then a tritone drone, a high bowed screech and a quickening heartbeat run into a bigger stab on the crack, followed by 0.25 s of silence. The shards fall to an erhu sigh, and the waking is a sad guqin and erhu lament. The build starts at 5.5 s: a riser, the heartbeat turning into kicks on the smirk (5.875 s) and rolls tightening under "But I remember everything". The first drop lands on CULTIVATE (7.0 s). The 15 s cut runs the same arc, compressed: glory 0–1.6 s, the crack at 2.3 s, the turn at 3.375 s and the drop at 5.0 s. The quiet stretches `trailer_qc.py` reports in 4.4–5.7 s are intended.
- **Breakthrough centred (2026-10-27):** in 16:9, Lin Yue, the vortex, the bolts and the light beam now sit on the frame's centre (x 960, was 1290). The five realm seals are centred as a group (16:9 x 442–1477; 9:16 x 123–958, was 75–910). The ground's iron-sand basin would have stood alone at her right, so a shifted, feathered copy of the same summit art patches it out.
- **End card:** the official Google Play badge (`store/play/badges/google_play_badge.png`, 346×103: the supplied `google_play_badge_src.png` cropped to its rounded rectangle, corners transparent, the art itself unaltered). It is drawn at 112 px tall in 16:9 (1.09× native) and 104 px in 9:16 (1.0×), with at least a quarter of its height clear around it; in 9:16 Lin Yue fades out below the CTA plate so nothing crowds it, and it sits above the bottom 20%.

| File | What |
|---|---|
| `idle_cultivation_trailer_30s_16x9.mp4` | 30 s hero cut, 1920×1080, for YouTube and the Google Play promo video. End card: PRE-REGISTER NOW |
| `idle_cultivation_trailer_30s_9x16.mp4` | 30 s, 1080×1920, for TikTok, Reels, Shorts and ads |
| `idle_cultivation_trailer_15s_16x9.mp4`, `_15s_9x16.mp4` | the 15 s cutdown |
| `idle_cultivation_trailer_30s_16x9_playfree.mp4`, `_30s_9x16_playfree.mp4` | the launch end card: PLAY FREE NOW |
| `*_poster.png` | one poster frame per video (the end card, full size) |
| `*_contact.jpg` | a contact sheet of one frame per second, for review |
| `audio/trailer_<cut>s_master.wav` | the final mix the MP4s carry (a copy of the upbeat master): −14 LUFS integrated, true peak ≤ −1 dBTP, 48 kHz (git-ignored, rebuilt) |
| `audio/trailer_<cut>s_master_upbeat.wav`, `_master_orchestral.wav` | the master of each score |
| `audio/trailer_<cut>s_score_<score>.wav`, `_sfx_<score>.wav`, `_amb_<score>.wav`, `_mix_<score>.wav` | the music, effects and ambience stems, and the limited mix before loudness normalisation (git-ignored) |
| `audio/trailer_<cut>s_me_<score>.wav` | the M&E stem: music + effects + ambience, no VO, about −16 LUFS with −3 dBTP of headroom, ready for a voiceover pass (git-ignored) |
| `audio/trailer_<cut>s_master_vo.wav` | only after `--vo`: the master with a voiceover, where music and ambience duck ~7 dB and effects ~3 dB under speech |
| `audio/compare.html` | old (orchestral) vs new (upbeat) 30 s master, side by side |

**Specs (all MP4s):**
- 30 fps, H.264 High, yuv420p, BT.709;
- AAC-LC 48 kHz stereo, 192 kb/s;
- `+faststart`, one keyframe a second.

## Rebuild

From the repo root. Needs Node with puppeteer-core in `tools/export/node_modules` (`npm install` there once), Chrome, Python 3 with numpy, scipy and soundfile, and ffmpeg. `ffmpeg` is found on PATH, through the `FFMPEG` env var, or in the WinGet Gyan build.

```sh
# 1. sound cues from the timeline, then the trailer audio (new trl_* ids, both scores, mixes, masters)
node tools/trailer/video.js cues
py tools/audio/build_trailer.py              # the upbeat score (default); --score orchestral | both; --mix only remixes
py tools/audio/trailer_qc.py --plot loud.png  # dead-air check: quiet stretches, onset gaps, hit over music (--vs <dir> compares)
# a voiceover later: py tools/audio/build_trailer.py 30 --mix --vo vo_30.wav [--vo-at 0.0]   (one cut per VO file)

# 2. frames -> segments (headless Chromes in parallel; with 12 GB RAM use --workers 3: ~9 min per 30 s cut.
#    Segments are 5 s chunks; a finished chunk leaves a .done marker, so an interrupted run resumes)
node tools/trailer/video.js frames 30 16x9 --workers 3
node tools/trailer/video.js frames 30 9x16 --workers 3
node tools/trailer/video.js frames 15 16x9 --workers 3
node tools/trailer/video.js frames 15 9x16 --workers 3
node tools/trailer/video.js frames 30 16x9 --cta play --workers 3   # only re-renders the end-card segment
# (--only end re-renders just the end-card segment of a cut: delete its end_*.mp4 first)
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
- `tools/audio/build_trailer.py` synthesises the new ids into `audio/trailer/`: `trl_guqin_open`, `trl_breath`, `trl_wind`, `trl_whoosh`, `trl_guqin_end`, the orchestral `trl_score_30s` / `trl_score_15s` and the upbeat `trl_score_up_30s` / `trl_score_up_15s`. It then mixes a score with the game's existing SFX at the cue times.
  - Cues flagged `up` are in the upbeat mix only and `orch` in the orchestral mix only. Cues flagged `amb` are ambience beds on their own bus, which never keys the music's duck.
  - The livelier ids (2026-10-27, their own random stream so the older ids stay identical): `trl_plate_hit` (low drum, crack and a 70→30 Hz sub drop), `trl_swish`, `trl_whoosh_in` (reversed, 0.7 s, ends on the cut), `trl_brush`, `trl_sparkle`, `trl_ticks`, `trl_qi_hum`, `trl_rumble`, `trl_crickets`, `trl_dawn_chime`, `trl_hawk_screech`. The beds reuse `amb_village`, `amb_bamboo`, `amb_lake_night`, `amb_storm` and `amb_fire`.
  - Upbeat mix: the music ducks under each hit (keyed on the effects' attacks, up to 6 dB, and up to 2.5 dB under sustained effects such as the gong), and a few short hits are lifted 1–3 dB (`UP_SFX_TRIM`), so the hits punch through the beat.
  - A true-peak look-ahead limiter brings the mix near −14 LUFS.
  - Two-pass ffmpeg `loudnorm` (linear mode) finishes it, re-aimed until it lands within 0.05 LU of −14.
- The upbeat score (`tools/audio/trailer_upbeat.py`, drums and 808 in `tools/audio/edm.py`) keeps the 120 bpm grid, so every cut and hit in `timeline.js` sits on the beat. The drums run double time: 16th hats with 32nd and triplet rolls, claps on 2 and 4, and four-on-the-floor in the peaks. The kick pumps the 808, the saw pads and the arpeggios by sidechain. The hook is two bars in D minor pentatonic, played by dizi, an erhu an octave below and guzheng plucks.

  | 30 s | 15 s | What the music does |
  |---|---|---|
  | 0–3.0 | 0–1.6 | The hook from the first beat, over a low-passed beat opening up and a choir (the past-life glory), with bell sparkles, a guzheng run and a "ha" chant as 天下第一 lands. A tape stop dives into the betrayal |
  | 3.0–5.0 | 1.6–3.0 | A dark driving bed: a sub boom on the stab, a low drone, a heartbeat, and a reversed cymbal into the crack. After the crack, 0.25 s of true silence. Then the heartbeat quickens, and a reversed cymbal, a riser and a bowed tension line climb into 5.0 |
  | 5.0–7.0 | 3.0–5.0 | The build under "But I remember everything" starts on a hit and a crash, with the filter already half open. Kicks go from quarters to 8ths, with claps, 8th then 16th hats, a snare roll to 32nds, a riser and the hook on guzheng. A "hey!" chant fills the 1/16 breath before the drop |
  | 7.0 | 5.0 | **The drop**: impact and crash, trap beat, 808, the full hook, saw pads pumping |
  | 10.0–12.25 | 5.0–7.0 | Break through: four-on-the-floor, taiko under each thunder seal, riser and roll into 金丹; the hit and a guzheng gliss on 金丹 |
  | 13–17 | — | The battle at peak energy: four-on-the-floor, rolling 808, the hook on dizi and erhu, pipa tremolo, taiko downbeats |
  | 17.0–21.1 | 8.0–11.0 | The boss: a full-range half-time groove that stays audible under `stg_boss_intro` (kick, 808, clap, war-drum doubles, toms and a taiko march, lifted rather than ducked). Then the build: 16th hats, rolling taiko, rising "hey" chants, a tom fill, the riser, and a "ha!" in the breath before the big drop on the clash (21.1 / 11.0) |
  | 22–25 | — | Grow / sleep: the hook again in the bright gong mode (D E F♯ A B), bells, a high-pass build into the end card |
  | all | all | Fills and crashes at every section change. Ear candy: guzheng runs, dizi trills, bell sparkles and chant shots synthesised from the choir model's formant voice |
  | 25–30 | 12–15 | End card: the hit under the gong, the hook reprised, home to D (28.5 / 14.0), a final button that rings into the fade |
