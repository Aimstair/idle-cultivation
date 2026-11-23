# Idle Cultivation — working notes for Claude

Mobile idle cultivation (xianxia / murim) RPG. Solo developer using AI for code and art. Stack decided: **Flutter + Flame + Supabase** (RevenueCat, google_mobile_ads, Firebase). Start with `README.md`, which indexes every planning doc.

## Standing rules
- **Coding has started (2026-10-19): the user said "you can start with the prototype".** M0 lives in `game/` (see `game/README.md`). Keep asking before *new* tooling outside the game and audio pipelines, and before starting a new milestone (M1).
- The user wants top-tier game, UI/UX, visual and VFX design work. Check art in context (rendered at real size, on its real background, with the hero) before calling it done.
- Keep docs consistent: names, tiers and unlocks come from `content/00-Registry.md`.
- **The UI design on the canvas is the source of truth** (page "v1.0 screens · final look", boards F00–F71, sources in `design/screens/`). Docs follow the boards; when they disagree, the board wins. Update the docs whenever a board changes.

## Art pipeline (decided)
| What | Who / how |
|---|---|
| Characters, monsters, bosses, pets | The user generates them in **ChatGPT (GPT Image)**. **Official style = the GPT set** (chosen over Gemini). Masters: `art/masters/hero_official/`, `art/masters/monsters/` |
| UI kit, item icons, effect sprites (vector) | Drawn as hand-written SVG by **Fable** subagents (`model: "fable"`) from `art/ui/UI-STYLE-SPEC.md`. Opus sets rules and reviews at real size. Run at most ~3–4 agents at once (usage limits) |
| Battle backgrounds, Cultivation Grounds, world/region/stage maps | Hand-written SVG by **Opus** subagents, ink-wash vector style. Briefs: `art/bg/MAPS-BRIEF.md`, `art/bg/GROUNDS-BRIEF.md`, `art/bg/MAPSCREENS-BRIEF.md` |
| Audio | **Synthesised by Claude in code** (decided 2026-10-19): `tools/audio/synth.py` (physical models of guqin, guzheng, pipa, xiao, dizi, bowls, bells, gong, Chinese drums, hall reverb, seamless-loop wrap) + one build script per set (`tools/audio/build_m0.py` → `audio/m0/`, listen via `audio/m0/index.html`). No licence questions. Plan and ids in `11-Audio.md`; Suno/ElevenLabs remain a fallback. No ffmpeg here, so files are WAV (convert to .m4a later) |

Character prompt rules (already baked into `10-Character-Prompt-Pack.md` and `art/character_manifest.csv`):
- NEW monsters attach **only the Ember Wolf** as a style reference; NEW human enemies attach the hero stand + Ember Wolf; EDIT rows attach **only their base**. Never attach the hero to a monster prompt.
- Element details on the body only; **no floating rocks, shards, sparks or lightning** around the creature (effects are added in code).
- Ask for a **real transparent background**: GPT often bakes in a fake checkerboard or solid white/black. `tools/inbox.py` keys these out.
- Never ask for effects *around* the creature in the description either ("magic swirling around it", "sparks", "bubbles rising", "sound waves", "ink drops in the air"). Keep them on the body ("a soft magic glow on its body or focus only"). The element suffix sets colours ("Water: blues"), so a base whose colour must differ says so explicitly (Bog Lizard: "mostly green with only small teal accents").

## Drop-folder workflow (characters)
- On this Windows PC run Python as **`py`** (`python`/`python3` are Microsoft Store stubs). Commands below are written with `py`.
- `py tools/inbox.py next` builds `art/_review/next.html` and `next2.html` (one page per ChatGPT account, 25 rows each, no overlap; `--pages N` for more). Cards have Copy image / Copy prompt.
- The user saves picks into `art/_inbox/` (ideally named by row id, e.g. `m01_boar.png`) and says **"check inbox"** → run `py tools/inbox.py process`, then look at `art/_review/index.html` (each image staged in its battle scene with the hero) and approve/redo with the user: `approve ID ...` / `redo ID --note "why"`.
- State lives in `art/character_manifest.csv` (status: todo / review / done / redo / code). 195 rows; `py tools/inbox.py status` gives live counts.
- The review page stages each sprite tighter than the real Battle screen (hero centre x 110, enemy pushed right of x 200). Judge spacing on the Battle board, not there.
- Needs Python 3 + Pillow (`pip install pillow`) and Chrome or Edge (set `CHROME_PATH` if not found).

## Design canvas
All screen boards live on the claude.ai canvas artifact: https://claude.ai/artifact/6uwPXJEDkExMrk9tvCgooG (private to the user's claude.ai account). The user has more than one claude.ai account: if a read says "artifact not found", Claude Code is signed into the wrong one, so stop and ask them to `/login`; never publish a substitute artifact. The board sources are mirrored in `design/canvas/` (`*.dc.html` + `canvas.json`); images on the boards are artifact assets (`/_blob/...`), so edit and republish through the Artifact tool, reading the artifact first.

**v1.0 screens · final look** (canvas page, 2026-10-20): 54 boards F01–F71 covering every M1+M2 screen, the reference for building the app UI. Sources with local `@/art/...` paths and PNG renders in `design/screens/` (brief `SCREENS-BRIEF.md`, shared `_base.css`); the canvas copies (blob urls) are mirrored in `design/canvas/F*.dc.html`. Awaiting the user's review.

Key boards: ★ Hub · visual target (live hub with the official hero), **★ Battle · live sim (Moonlit Lake)** (interactive Battle screen, the reference for the Battle view in `content/14-UI-Tutorial.md` §2.2), Hero master sheet, UI kit + item icons, Background pilots, Battle backgrounds (17 maps, D1–D5, Trial Tower), Cultivation Grounds (19), World/region/stage maps, Hero art · Gemini vs GPT, Cast · official GPT style. The older "Adventure · Battle" board is the superseded wireframe.

## State at handoff (2026-10-19)
- **Done:** all planning docs; Balancing.xlsx; wireframes; UI kit (154 SVG) + 230 item icons (M1+M2); 23 battle scenes (69 layers); 19 Cultivation Grounds; world map, 6 region maps, 23 islands, 17 stage maps; official hero set (M/F); 4 monsters; prompt pack; drop-folder tool; audio plan.
- **In progress (user):** generating the 190 remaining characters in ChatGPT (M1 first: 58 images). Two made, waiting for cleanup: Wild Boar, Bandit Thug (had floating debris; user to remove via a ChatGPT edit).
- **Audio done (2026-10-19):** all 104 files of the v1.0 plan, synthesised in code; the user approved the sound of the M0 pilot. Listen via `audio/index.html`; build steps in `11-Audio.md` (top note). WAVs are git-ignored and rebuilt from `tools/audio/`; convert to .m4a when ffmpeg is available.
- **Still to make:** hero training pose + plain Mortal robe (M/F); SVG→PNG export pipeline (1×/2×/3×; SVGs use blur filters Flutter may not support).
- **Decided 2026-10-19:** appearance = male/female + robe dyes; hero = one whole image per pose + a separate sword sprite (no 14-layer split). Remaining hero images: Sheet A+ in `09-Master-Sheets.md`.

## Update 2026-10-19 (moved from the MacBook to this Windows PC)
- **Characters:** 22 done (B1–B4 + 18 approved: all M1 family bases except the 4 below, plus Wild Boar and Bandit Thug). **Redo (prompts already fixed in the manifest):** m06_hawk (wings too wide → tall V), m08_witch and m06_wisp (floating snowflakes / loose arcs → ChatGPT edit to remove), m07_lizard (came out icy blue → swamp green). 31 Caster prompts and 5 others were fixed so they no longer ask for detached effects.
- **Battle screen decided** (spec in `content/14-UI-Tutorial.md` §2.2, live on the canvas):
  - No top bar.
  - A zone progress rail with hanging medallions.
  - Nameplates on both fighters.
  - The equipped combat arts as cooldown medallions in the row above the loot feed (where zone buttons used to be), with no zone selector.
  - A boss button that shows `art/ui/kit/map/node_boss_locked.svg` until Zone 3 is cleared.
  - Activity tiles identical to the hub's.
- **Zone clear rule decided:** 20 wins clears a zone; clearing Zone 3 opens the boss (`content/03-Combat-Maps.md` A9).
- **Combat-art VFX done (19 arts):** 38 illustrated SVG sprites in `art/vfx/arts/` + one timeline recipe per art in `art/vfx/recipes/<art>.json`, drawn by 4 Fable agents from `art/vfx/VFX-BRIEF.md` and reviewed at real size on map01 (light) and map03 (dark); canvas board **★ Combat art VFX (19, Fable)**. Recipe gaps to formalise when coding: multiple hit times, motion offsets/arcs, status hooks (Root, Freeze, shield break), hero tint (Demon Flame HP cost).
- **New UI asset:** `node_boss_locked.svg`, the locked variant of `node_boss`, assembled from existing kit pieces (stone and iron palette from `node_stage_locked`, padlock from `lock_badge`). It hasn't been added to the UI kit board yet.
- **This PC:** Python 3.13 via `py`, with Pillow and openpyxl (`pycel`, needed by `tools/balancing/verify.py`, isn't installed). Flutter 3.47.6 is installed at `C:\src\flutter`. `tools/prompt-pack/build_doc.py` still writes to a Mac path, and `build_pack.py` still holds the old prompt wording, so don't re-run them without fixing both.
- **M0 prototype built (2026-10-19):** `game/` (Flutter + Flame). Pure-Dart core in `game/lib/core/` with 9 passing tests (pacing: QC at 5.0 min, FE at 39.5 min of meditation); Hub, Train, Battle (as on the board), Bag, breakthrough, offline return, debug menu, audio. Runs on web now; Windows desktop needs Developer Mode on. Verify visually with the web build + puppeteer screenshots (`?demo=hub|train|battle|boss|offline`). Next: the user plays M0 and gives feedback; then M1. Accounts the user must create: Google Play Console, Supabase, Firebase, AdMob, RevenueCat (Apple Developer later, for the iOS release).

## Update 2026-10-21
- **Next step agreed:** go straight to **M1 Alpha** once the screen designs are final (the user's sign-off on the boards is the trigger; still confirm before starting).
- **Stores:** release on the **Google Play Store first**; Apple App Store later. Accounts needed for M1: Google Play Console, Supabase, Firebase, AdMob, RevenueCat (Apple later).
- **Vessel Model v2** (no cap, chained breakthroughs, tap = 1 s of rate, no affordability indicator): `design/screens/VESSEL-V2.md`. Pacing: typical player reaches Void Breaking ~day 23, fastest ~day 12.5 since the ×4 refill boost of 2026-10-25 (was ~40 / ~22; Balancing.xlsx, `tools/balancing/`; pycel is installed so `verify.py` runs).
- **M1 go-ahead (2026-10-21):** the user approved the screens, chose app id `com.aimteralabs.idlecultivation`, uses their existing personal Play account, accepted the M1-PLAN §10 defaults and approved `soundfile` + `fontTools`. New rule: death or a lost fight resets the current zone to 0/20; retreating keeps progress.
- **Art export:** `node tools/export/export.js [filters]` renders every `art/**/*.svg` (not masters/monsters/pets) through headless Chrome to `game/assets/art/<path>.png` + `2.0x/` + `3.0x/` (1x = the SVG viewBox size; blur filters baked). Skips up-to-date files. First run: `npm install` in `tools/export/`.
- **Drop folder:** Sheet A+ hero rows are in the manifest (`where = Hero`, ids `hero_<m|f>_<pose>`); they save to `art/masters/hero_official/<m|f>_<pose>_original.png` + `_cutout.png` and come first in `next.html`.

## Update 2026-10-25 (calmer, livelier)
- **Audio:** `game/lib/app/audio.dart` was rewritten.
  - Every player now mixes with the others and takes no audio focus. Before this, Android audio focus made each sound pause the music and the other sounds.
  - Music and ambience follow the scene with crossfades, and stingers duck the music smoothly.
  - Up to 4 SFX can play at once. When all 4 are busy, priority decides which sound is dropped.
  - Every action makes a sound, softly (user, 2026-10-25; replaces "soft and sparse"): every hero and enemy hit (3 variants each), spawns, unlocks, appearances, every kit button/tab/slider, modals, routes. Kit defaults live in `ui/kit/sound.dart`; sim events map in `GameAudio.forEvent`. Rules in 11-Audio §6.
- **Sounds:** `tools/audio/build_calm.py` re-voices or softens the loud and bright sounds. Run it after the other build scripts.
  - Compare before and after in `audio/calm.html`. The originals are kept in `audio/_orig/`.
  - In-game levels come from the `GameAudio.mix` table.
  - `game/tool/gen_audio_lengths.py`, run by build_assets, writes `audio_lengths.g.dart`.
- **Motion:** all of it stops under Reduce Motion. Layout is unchanged.
  - Battle: idle parallax drift, mist and per-map particles (`flame/ambient.dart`). Shake and flashes are softened.
  - Hub and Train: `GroundAmbience`, a slow zoom with light rays and particles per ground (`ui/kit/ambient.dart`).
  - Hero: a squash and a qi ring on each tap.
  - Transitions: screens crossfade and routes fade and rise.
  - Bars get a sheen, counters count up, and buttons press smoothly.
  - Rare item slots glint, and the F03, F05 and F70 modals have glows.
- **Screen (Android):** immersive full screen, which the user chose over safe insets because insets left side bands.
  - The status and nav bars are hidden. They are hidden again on resume and 3 s after a swipe shows them (main.dart).
  - PhoneFrame covers the screen when that trims at most 3% off two edges; otherwise it letterboxes.
- **Toasts = F71A seal stamp** (built 2026-10-25): progress/setback/info as one ink strip with a seal and ~4 words (queue, ×2 merge); resource gains as icon + number flying to their counter; ambient gains get no toast; long texts go to `ToastCenter.log`. Code: `ui/modals/f71_toasts.dart`, `toast_center.dart`; rules in 14-UI-Tutorial §3.6.
- **Launch (F00, built 2026-10-25):** native seal-on-ink splash (`flutter_native_splash.yaml`), the same HTML splash in `web/index.html`, then `/launch` (`f00_launch.dart`, `services/boot.dart`) loading only the first screen's files with real progress; "Tap to enter" on web always and on a phone's first launch.
- **Removed (user):** the Hub rate line (+Qi/s ×mult), the Train Tempering chip, and the ×mult chips on the ground ribbon and activity tiles.
- **Audio bug fixed:** audioplayers' default position updater queried the platform every frame for each playing player. SoundPool players never complete, so after a few minutes the main thread flooded and all sound stopped. Every player now sets `positionUpdater = null`.
- **Device testing:** the phone (SM-A736B) has the dev flavour installed at versionCode ≥ 2004. Build with `--build-number` above that, and `adb install -r` the profile APK.

## Update 2026-10-27 (store art)
- **Google Play art** in `store/play/`: `icon_512.png` (= variant **B · Golden Core**, chosen by the user), `icon_variants/A–C`, `feature_1024x500.png`, `screens/01–06.png` (1080×1920, ink band + seal + gold headline over real captures; copy kept true to v1.0), `preview.html` (grids, masks, listing mock).
- Sources in `tools/store/`: `capture.js` (web build captures, `&female=1` dev param), `icon.html` / `feature.html` / `screen.html` + `store.css`, `render.js` (→ `store/play/`), `launcher.py` (Android adaptive + legacy + round icons and web icons from `launcher_B_bare.png`, no seal).

## Update 2026-11-23 (M2 v1.0 built)
- **M2 v1.0 is fully built on main** (realms to Void Breaking, maps 9–17, D2/D3, all 7 life skills, leaderboards + cloud save, story, Loadouts, launch event, Fortune Wheel, balance pass, all achievement bonuses). What waits on the user (character images, Supabase SQL, launch date, console steps, 20 decisions) is in **`USER-TODO.md`**. Don't build the APK/AAB until the user says "build it" (next: 1.0.0+6).
- **Full bleed:** no black bars; the 390×844 stage draws past its edges via `ui/kit/bleed.dart` (`Bleed`, `EdgeBand`, `BleedGradient`, `BleedPaint`).
- **Layout safety net:** `test/app/board_layout_test.dart` lays out every board fixture in every language (plus long names / huge numbers) and fails on overflow.
- **Localization:** en, zh, vi, id, es, workflow in `game/L10N.md` (`py tool/l10n.py`); content names via `...En` fields + `ContentText`, core lines via `ct()`. New UI text → `app_en.arb`; new core text → `ct()` + `py tool/l10n.py extract`. Glossaries in `game/l10n/glossary*.md`. Run `PYTHONIOENCODING=utf-8` for the l10n tool on this PC.
- **Merging agent branches:** `flutter gen-l10n`, `py tool/build_assets.py`, `flutter analyze`, full `flutter test`; remove worktrees with `git worktree remove --force --force`. The disk is ~97% full: agents must delete `build/`.
- **Play listing:** `store/play/listing.md` claims only what v1.0 ships (+ `listing_<lang>.md`).
