# M1 build brief (v1.0.0 test release)

Shared rules for everyone (lead and agents) building M1. The plan is `../M1-PLAN.md`; this file is how we work.

## Sources of truth, in order
1. **The boards** (`../design/screens/F*.dc.html` + their rendered `F*.png`, 390 px wide; text in `BOARDS-TEXT.md`). The UI on the canvas is the source of truth: layout, sizes, colours, wording, what is and is not shown. Build each screen **as the board shows it**. Shared look: `../design/screens/_base.css` (palette, `.st` outlined text, panels, plaques, tabs, chips) and `../art/ui/UI-STYLE-SPEC.md`.
2. **The docs** for rules and numbers: `content/00-Registry.md` (names, tiers, unlocks), `02-Systems.md`, `03-Economy.md`, `05-Monetization.md`, the `content/*.md` files, `design/screens/VESSEL-V2.md`. When a doc and a board disagree, the board wins for UI.
3. `Balancing.xlsx` (+ `tools/balancing/`) for balance constants.

Never invent names, prices or numbers. If something is missing, take it from the nearest doc and list it in your report as an assumption.

## Hard rules from the user
- **No affordability indicator anywhere** (no "ready" glow, no cost tick, no "×N ready"); the cost appears only after tapping the plaque.
- Tap = 1 s of rate, at most 10/s. No cap on Max Qi/HP. Chained breakthroughs.
- Death or a lost fight resets the current zone to 0/20; retreating keeps progress.
- Tabs are text only. Text must fit with spare room (no overflow). Centre content in its container; ≥ 6 px padding (4 px for small chips).
- Google Play first (billing line "billed through Google Play").

## Code layout (M1-PLAN §2.2)
- `lib/core/` pure Dart (test enforces it; `package:crypto` allowed). `sim.dart` and `data.dart` are libraries of `part` files: `sim/*.dart` (extensions on `Sim`), `content/*.dart`, `balance/*.dart`. Keep the `Sim` facade.
- `lib/app/ui/kit/` shared widgets ported from `_base.css`. Screens in `lib/app/ui/screens/fNN_name.dart`, modals in `lib/app/ui/modals/fNN_name.dart` (file name = board id).
- Strings through ARB (`lib/l10n/app_en.arb`, `flutter gen-l10n`). English only.
- Images: `assets/m1/...` WebP made by `py tool/build_assets.py` (list in `tool/assets_m1.txt`; add art you need there and re-run). Use the kit's image helper (`Art.ui/bg/char/vfx`). Audio is OGG in `assets/m1/audio/`. The M0 `assets/img` / `assets/audio` folders are gone from the app.
- Run Python as `py`. Flutter: `C:\src\flutter\bin\flutter.bat` (bash: `/c/src/flutter/bin/flutter`).

## Checking your work
- `flutter analyze` clean (the 3 old infos are known) and `flutter test` green.
- **Screens: compare against the board.** Build web (`flutter build web --release`), serve `build/web`, screenshot at 390×844 with `?board=FNN` (add a fixture state for your boards in `GameController._demo` / `boardDemos`), and put your screenshot beside the board PNG. Fix differences before reporting. Puppeteer + Chrome: `node tools/export/appshot.js http://localhost:PORT <outDir> F01 F02` (serve with `py -m http.server PORT` inside `game/build/web`). The PC is low on memory: one Chrome at a time.
- Only touch the files your task owns. Do not commit (the lead commits). Report: files changed, what matches the board, known gaps, assumptions.

## Working in parallel
- Several agents run at once. Build web into your own folder: `flutter build web --release --output build/web_<you>` and serve it on your own port.
- Shared files (`lib/core/model.dart`, the `part` lists in `sim.dart` / `data.dart`, `controller.dart`, `lib/l10n/app_en.arb`, `pubspec.yaml`, `tool/assets_m1.txt`): re-read right before editing, change only the lines you need with small Edit insertions, never reformat or rewrite the file. Add new GameState fields to `toJson`/`fromJson` with defaults so old saves load (save v2 codec: `lib/core/state/save_codec.dart`; eternal vs life keys there).
- Keep public `Sim` APIs that other code uses working; if you must change one, update its callers.

## Fidelity standard (user, 2026-10-22)
- Screens follow the **design** of their board: the same layout and structure, components, visual style (kit), colours, typography, wording, icons and art. Not a 1:1 pixel copy ("not really 1:1 identical, just the design"): small offsets, sizes or spacing differences are fine as long as the screen clearly reads as the board.
- Check with a side-by-side against `design/screens/FNN_*.png` (F10 is a live board — compare with the battle view under F11). No pixel-diff passes needed.
- Never "redesign" a board: if a rule conflicts with it, report it to the lead.
- **Numbers are live** (user, 2026-10-22: "use live numbers"): screens show the values the game computes, even where the board's sample shows a different number (power, stones/kill, enhance level…). Do not override live values to copy the board. Everything else (layout, sizes, colours, fonts, wording, icons, art) must be identical; when comparing, a differing number in the same place and style is fine.
- **Hub background** = the selected Cultivation Ground image (user, 2026-10-22: option B), not the board's painted dawn sky.
- Allowed residue: font anti-aliasing / sub-pixel text rendering. Anything else is a bug to fix, or a rule conflict to report to the lead (never silently "improve" the board).
