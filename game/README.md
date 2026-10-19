# Idle Cultivation · game (M0 prototype)

Flutter + Flame. The game core (`lib/core/`) is pure Dart and unit-tested; the app (`lib/app/`) draws the Hub and Battle screens from the canvas boards.

## First time on a machine
```
py game/tool/build_assets.py      # renders the SVG art to PNG and copies the audio into game/assets/
cd game
flutter pub get
```
`game/assets/img` and `game/assets/audio` are generated (git-ignored). Re-run `build_assets.py` after art or audio changes.

## Run
- **Web (works now):** `flutter run -d chrome`
- **Windows desktop:** turn on Windows **Developer Mode** (Settings › System › For developers) once, because Flutter plugins need symlinks, then `flutter run -d windows`
- **Android:** `flutter doctor --android-licenses`, then plug in a phone or start an emulator and `flutter run`

## Test
`flutter test` runs the core tests (Vessel Model, breakthroughs, injuries, pacing, combat, zone rule, boss, save, offline).

## Handy while playing
- **Menu** (top right on the hub) opens the debug panel: time ×1/×10/×100, fill pools, grant stones/pills/gear/arts, jump to a realm, simulate 1 h / 8 h away, mute, reset save.
- Demo states for screenshots: open the web build with `?demo=hub`, `train`, `battle`, `boss` or `offline` (never saved).

## What M0 covers
Meridian Opening → Foundation Establishment (levels, tutorial gates, the Foundation Pill gate with an 80% roll and Insight pity, Qi Deviation), Copper Skin body track (Internal Injury), Meditate / Train / Battle with base regen and the default Battle → Train → Battle routine, Meditation Focus / Training Push, Misty Bamboo Grove (3 zones, 20 wins each, the Bamboo Viper King with poison and phase 2, 10-minute respawn, first-clear rewards: Vine Bind, Bamboo Grove Hermitage), loot and four gear slots, combat arts with cooldown medallions, autosave, offline progress (8 h cap, 80% combat) with the welcome-back screen, music, stingers and SFX.

Not yet: Golden Core and tribulations, maps 2+, alchemy and other life skills, accessories, routines editor, cloud save, ads/IAP (M1+).
