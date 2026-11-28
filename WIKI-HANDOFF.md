# Wiki site handoff (2026-11-28)

The brief for the Claude session that builds the Idle Cultivation wiki and website. Read this, then the repo's `CLAUDE.md`.

## The goal
An official site plus wiki for **Idle Cultivation**, an idle xianxia RPG for Android, built with Flutter. It's in Play Store pre-registration (~75 sign-ups in 3 days) and the launch target is about two weeks out.

The site has two jobs:
1. **SEO.** Catch searches such as "idle cultivation Void Breaking", "best combat art" or "<monster> drops", and send players to the Play Store.
2. **A player reference** that never goes out of date.

## Decided
- **Own site on the user's own domain.** Not Fandom, wiki.gg or Trello; a Trello board is possible later as a public roadmap only.
- **Static site, free hosting** (GitHub Pages or Cloudflare Pages).
- **Generated from the game's own data by a script.** Re-run it after each game update so the wiki always matches the game. No hand-maintained stat tables.
- **SEO basics:**
  - one page per entity (realm, map, monster, boss, item, combat art, pet, dungeon, life skill)
  - real `<title>` and meta description on every page
  - clean URLs and a `sitemap.xml`
  - Open Graph images
  - fast, mostly no JavaScript
  - a Play Store badge or link on every page

## The domain already has pages: don't break them
The domain is **aimstair.app**. Its pages come from `store/site/`; read `store/site/README.md` first. Keep these URLs working:

| URL | Why it must keep working |
|---|---|
| `https://aimstair.app/app-ads.txt` | AdMob reads it from the domain root |
| `/idlecultivation/privacy` | Opened from the game's Settings and listed in Play Console |
| `/idlecultivation/terms` | Opened from the game's Settings |
| `/idlecultivation/delete-account` | Play's Data safety form |

Put the wiki under `/idlecultivation/` (for example `/idlecultivation/wiki/...`) and reuse or extend `store/site/idlecultivation/site.css`.

Ask the user how aimstair.app is hosted today before changing the deploy.

## Scope: v1.0 content only
The design docs describe the full vision, but the wiki should show only what v1.0 ships. `store/play/listing.md` lists both sides.

**In v1.0:**
- realms 1–8: Meridian Opening → Void Breaking (Mahayana appears as "sealed")
- body tempering: Copper Skin → Golden Body
- Heavenly Tribulations I–IV (IV is the Heart Demon)
- maps 1–17: Misty Bamboo Grove → Demon Border
- dungeons D1–D5 and the Trial Tower
- combat arts, equipment and affixes, pets, 7 life skills
- Karma and Past-Life perks
- quests, achievements and the login calendar
- the launch event, the Fortune Wheel, leaderboards, cosmetics and cloud save

**Not in v1.0, so leave off the wiki:** Mahayana and beyond, ascension and planes, sects, the marketplace, the battle pass, pet expeditions and gifts.

## Where the data lives
**Source of truth: game code** in `game/lib/core/content/`, pure Dart with no Flutter imports:

| Data | Files |
|---|---|
| Realms and breakthroughs | `realms.dart` |
| Body tempering | `body.dart` |
| Tribulations | `tribulations.dart` |
| Maps and zones | `maps.dart` (1–8), `maps_m2.dart` (9–17) |
| Monsters and bosses | `monsters.dart`, `monsters_m2.dart` |
| Dungeons | `dungeons.dart` |
| Trial Tower | `tower.dart` |
| Items | `items.dart`, `items_m2.dart`, `progression_items.dart` |
| Affixes | `affixes.dart` |
| Combat arts | `arts.dart` |
| Cultivation methods | `methods.dart` |
| Elements | `elements.dart` |
| Pets | `pets.dart` |
| Life skills | `life_skills.dart`, `recipes.dart`, `mining.dart`, `fields.dart`, `workers.dart` |
| Quests and login calendar | `quests.dart`, `login.dart` |
| Karma | `karma.dart` |
| Cultivation Grounds | `grounds.dart` |
| Unlocks | `unlocks.dart` |
| Cosmetics | `cosmetics.dart` |
| Story memory fragments | `memories.dart` |

Not for the wiki:
- `shop.dart`, `iap.dart`: store and prices
- `tunables.dart`: Remote Config values that can change after launch

**Getting data out:** don't hand-parse Dart with regex if you can avoid it. Two cleaner routes:
- a small Dart script under `game/tool/` that imports `package:idle_cultivation/core/...` and dumps JSON (run with `dart run` from `game/`)
- a `flutter test`-style exporter that writes JSON

Then a Python or Node static generator turns the JSON into HTML.

**Supporting docs:**
- `content/00-Registry.md`: canonical names, tiers and unlocks
- `content/01-Realms.md` … `content/12-Rebirth.md`: design notes, more readable than code. Where a doc and the code disagree, the code wins.
- `content/14-UI-Tutorial.md`: how the screens work, useful for the beginner's guide

**Names and text:**
- English names are in the content files (`...En` fields) and in `game/lib/l10n/app_en.arb`.
- Translations exist for zh, vi, id and es (`app_*.arb`, `game/l10n/glossary_<lang>.md`). Start in English; other languages are optional later.

**Story copy:** `REVIEW-TEXT.md` and `content/01-GDD.md`. The memory fragments and chapter lines are spoilers, so ask before publishing them.

## Images
Exported PNGs at 1×, 2× and 3× are in `game/assets/art/`:
- `ui/` (item icons, UI kit)
- `bg/` (battle backgrounds, maps)
- `vfx/`

Character art: `art/masters/monsters/`, `art/masters/hero_official/` and `art/pets/`. **Many monsters don't have final art yet.** `art/character_manifest.csv` shows each row's status (done / todo / redo); only `done` art is final. Use a neutral placeholder card for the rest, and regenerate the site as art is approved.

Brand assets:
- `store/play/icon_512.png`
- `store/play/feature_1024x500.png`
- screenshots in `store/play/screens/`

For the visual style, take colours and fonts from `art/ui/UI-STYLE-SPEC.md`: ink-wash, paper and seal-red, with gold accents.

The Play listing copy for the home page is in `store/play/listing.md`.

## Rules in this repo
- Run Python as `py`. Flutter is at `/c/src/flutter/bin/flutter` in Git Bash. Set `PYTHONIOENCODING=utf-8` for scripts that print CJK text.
- Don't change game code under `game/lib/` except to add an exporter tool, and don't build the APK or AAB.
- Commit to `main` at milestones. Push only when the user asks.
- The disk is nearly full (~97%): keep generated output small, and don't commit `node_modules` or build folders.
- Never put keys or secrets in the site. Supabase anon or publishable keys aren't needed here at all.
- Put the generator under `tools/wiki/` and the output under `store/site/idlecultivation/wiki/` (or wherever the hosting needs it).

## Questions to ask the user first
1. **Exact numbers or descriptions?** Drop rates, formulas, stat values: players love exact numbers, but they reduce discovery. A middle ground is stats and sources shown, formulas hidden.
2. **How is aimstair.app hosted and deployed?** GitHub Pages, Cloudflare, or something else.
3. **Story spoilers** (memory fragments, chapter lines): include them, hide them behind a spoiler toggle, or leave them out?
4. **Languages:** English only at first?
5. **Extra pages:** beginner's guide, FAQ, patch notes, public roadmap?
