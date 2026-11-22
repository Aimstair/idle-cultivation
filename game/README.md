# Idle Cultivation · game (M1 in progress)

Flutter + Flame. The game core (`lib/core/`) is pure Dart and unit-tested; the app (`lib/app/`) draws every M1 screen from the canvas boards (`lib/app/ui/screens|modals/fNN_*.dart`).

## First time on a machine
```
py game/tool/build_assets.py      # SVG art -> WebP, audio -> OGG into game/assets/m1/, font subset, size report
cd game
flutter pub get
```
`game/assets/m1` is generated (git-ignored; list in `tool/assets_m1.txt`, pubspec entries in `tool/pubspec_m1.yaml`). Re-run `build_assets.py` after art or audio changes. It needs Node (`tools/export`), Pillow, `soundfile` and `fonttools`.

## Run
- App id `com.aimteralabs.idlecultivation`; flavours **dev** (`.dev`, "Idle Cultivation Dev", debug tools and `?board=` states) and **prod**.
- **Android:** `flutter run --flavor dev -t lib/main_dev.dart` (prod: `--flavor prod -t lib/main_prod.dart`)
- **Web (dev):** `flutter run -d chrome`
- **Windows desktop:** turn on Windows **Developer Mode** (Settings › System › For developers) once, because Flutter plugins need symlinks, then `flutter run -d windows`

## Launch (F00)
Every start opens on `/launch` (`lib/app/ui/screens/f00_launch.dart`, loading in `lib/app/services/boot.dart`): splash → loading (real progress) → ready (web always, phone only on the first launch after install) → Hub or `/intro`. `?board=`/`?demo=` states skip it. The native Android splash (seal on ink) comes from `flutter_native_splash.yaml`; to change the seal edit `art/ui/brand/seal.html`, then `node tools/export/brand.js` and `dart run flutter_native_splash:create` (in `game/`). The web's HTML splash is in `web/index.html`.

## Languages
English and Simplified Chinese ship; Vietnamese, Indonesian and Spanish follow. Strings, tools and checks: [L10N.md](L10N.md).

## Test
`flutter test` runs the core tests (Vessel Model, breakthroughs, injuries, pacing, combat, zone rule, boss, save, offline).

## Handy while playing
- **Menu** (top right on the hub) › Debug (dev builds) opens the debug panel: time ×1/×10/×100, fill pools, grant stones/pills/gear/arts, jump to a realm, simulate 1 h / 8 h away, mute, reset save.
- Board states for screenshots (dev only, never saved): `?board=F00` (launch · loading; `F00A` splash, `F00C` ready), `F01` (Hub), `F02` (Train), `F03` (gate), `F04` (not enough), `F06` (realm up), `F10` (Battle), `F16` (boss), `F30` (Gear), `F61` (offline). The old `?demo=hub|train|...` still works.
- Retreat, way back, boss entrance and Battle toasts (`lib/app/play_view.dart`), held at `&fxAt=<s>`: `F10R` (warning beat), `F10W` (ink wipe), `F02R` (Train recovering), `F02K` (the way back's beat), `F01R` (Hub resting), `F10B` (boss entrance), `F10T` (a strip, fight callouts and a kill gain). Live: `?board=F10&live=1&retreatIn=8` (HP drops under the retreat point after 8 s; `&resume=0.4` sets the resume point), `?board=F10&live=1&bossReady=1` (tap the boss button; `&auto=1` lets Auto-Advance step into the boss).

## Release (Play internal testing)
1. Once: `powershell -ExecutionPolicy Bypass -File game\tool\make_upload_key.ps1` (creates the upload key and `android/key.properties`; back both up off the PC).
2. Each upload: `powershell -ExecutionPolicy Bypass -File game\tool\release.ps1` (M1 assets, build number +1, obfuscated prod AAB), then upload the AAB in the Play Console.

## Saves
Save v2 (`lib/core/state/save_codec.dart`): `life` + `eternal` sections with a sha256 checksum, migrated from older versions; on phones a file in the app documents dir with two rotating backups (`lib/app/services/save_store.dart`). The M0 save is imported once. Identity and onboarding (brush name, robe dye, player id, tutorial step, tips seen) are `eternal` save keys, so cloud saves carry them; only device settings (volumes, Reduce Motion, Hold to auto-tap, notifications) stay in shared_preferences (`lib/app/services/prefs.dart`, which also moves an older build's values into the save once).

## What M0 covers
Meridian Opening → Foundation Establishment (levels, tutorial gates, the Foundation Pill gate with an 80% roll and Insight pity, Qi Deviation), Copper Skin body track (Internal Injury), Meditate / Train / Battle with base regen and the default Battle → Train → Battle routine, Meditation Focus / Training Push, Misty Bamboo Grove (3 zones, 20 wins each, the Bamboo Viper King with poison and phase 2, 10-minute respawn, first-clear rewards: Vine Bind, Bamboo Grove Hermitage), loot and four gear slots, combat arts with cooldown medallions, autosave, offline progress (8 h cap, 80% combat) with the welcome-back screen, music, stingers and SFX.

Not yet: Golden Core and tribulations, maps 2+, alchemy and other life skills, accessories, routines editor, cloud save, ads/IAP (M1+).
