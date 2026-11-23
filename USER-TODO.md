# What I need from you before v1.0.0+6

Everything below is prepared. Each item should take you a few minutes, except the character images.

## 1. Character images (the biggest one)
114 images are ready to generate now. Another 20 can't be made until their base images are approved, because they are edits of those bases.

1. Open `art/_review/next.html`, `next2.html`, `next3.html`, `next4.html` and `next5.html` in Chrome, one per ChatGPT account. There are 25 + 25 + 25 + 25 + 14 cards.
2. For each card, use **Copy image** to copy the reference image(s), then **Copy prompt**, and paste both into ChatGPT.
3. Save the picture into `art/_inbox/` and name it with the card's id (for example `m13_lantern.png`).
4. Tell me **"check inbox"**. I'll cut out the backgrounds, put each sprite into its battle scene, and give you a review page where you approve or redo each one.

Order: the M2 monsters and bosses come first, then the hero robes (NS/SF/VB × poses), then the redo rows. Until a sprite is approved, the game uses a stand-in, so nothing is blocked.

## 2. Supabase (about 5 minutes)
Follow `game/tool/supabase/USER-STEPS.md`: paste `001_cloud_save.sql`, then `002_leaderboards.sql`, then `003_leaderboard_rules.g.sql` into the Supabase SQL editor and press Run each time. `tests/leaderboards_test.sql` is optional.
**Don't paste the DB password or the secret key anywhere.** The app only uses the publishable key. If you haven't rotated the keys you pasted into the chat earlier, rotate them now.

## 3. Launch-day settings (tell me the date)
Give me the launch date and I'll set both of these:
- `rankSeasonEpochWeek` in `game/lib/core/content/quests.dart` is set to 2026-11-23 now. It controls when the Power and Tower seasons start.
- Remote Config `event_start_yyyymmdd`, currently `0` (off): the Mountain Gate launch event. After publishing, you change it in the Firebase console, under Remote Config, to the launch day (for example `20261201`).

## 4. Console steps already waiting on you
- Upload `store/site/` to aimstair.app (privacy policy, support page).
- Play Console forms. In the IARC questionnaire, answer **yes** to "random items" (the Fortune Wheel).
- Play listing: paste `store/play/listing.md` (English) and, under Translations, `listing_zh.md` / `listing_vi.md` / `listing_id.md` / `listing_es.md` (zh-CN, vi, id, es-419). Each file has three short descriptions to pick from (A is recommended) and the full description. The copy only claims what v1.0 ships.
- AdMob: turn on **impression-level ad revenue** (Settings → Account), so RevenueCat ad tracking works.

## 5. Decisions (one line each; reply with numbers, or "defaults")
My default is in brackets.
1. Heart Demon (Tribulation IV): the win rate is now about 79–100% with the Ward Pill and pills, about 34–78% with pills but no Ward, and about 4–10% with neither. [keep]
2. Invented text: memory fragments VI–VII, chapter lines, the F03/F05/F21/F22 lines, the F56 footer, the F50 Monthly text. [keep, I'll show you the list if you want to read it]
3. Brush names for the body stages: 玉肌 (Jade Flesh) / 金身 (Golden Body) / 金刚. [keep]
4. Zone names for maps 9–17. [keep the ones I wrote]
5. Flying Sword bonus cap. [keep the current cap]
6. "Unlock every Cultivation Ground": all 19 grounds for +33%, so it's an end-of-v1.0 goal. [keep]
7. Tower weekly rewards arrive by mail. [yes]
8. Renaming on the Leaderboard screen (F56) renames the hero everywhere. [yes]
9. Login calendar (11-Quests §6, no board yet). [leave for after launch]
10. Event lanterns on the Hub. [leave for after launch]
11. The Founder frame tint. [keep gold]
12. Pill pouch defaults and Prepared Mind defaults. [keep]
13. Dungeons D4/D5: now built for v1.0 (content/04-Dungeons "D4 and D5 as built"). First clears give a Star Orchid / Void Core (Tier V: Nine-Leaf Immortal Grass / Void Weaver's Needle); the Labyrinth auto-picks its paths unless you switch "Labyrinth paths" to "Choose myself" in Combat settings. [keep]
14. On very wide screens the mirrored side edges are darker. [keep]
15. Balance assumptions: the pet takes the hit 20% of the time, the mirror carries half your pills, and M2 monsters get extra HP for your gear (×3 at NS, then ×1.5 every two realms). [keep]
16. Free Jade: a typical player has about 4,600–5,100 Jade by day 20, mostly from one-time first-clear rewards. [keep, watch it after launch]
17. Simplified Chinese: game title 放置修仙, tagline 再登巅峰; pill grades 下品/中品/上品/极品; the Flying Sword technique is 御剑术, so it isn't confused with the 飞剑 sword type. [keep]
18. Game title per language: Chinese 放置修仙 and Vietnamese "Nhàn Tu Tiên" translate it; Spanish and Indonesian keep "Idle Cultivation". [translate it only in zh and vi, where players search in their own script; keep the English brand in es and id]
19. Translation term choices (the glossaries in `game/l10n/glossary_<lang>.md`): vi uses the Hán-Việt realm names (Khai Mạch … Phi Thăng); es: Lugares de Cultivo, Labranza (Farming), Oficios (life skills), Avance (breakthrough); id: Pembukaan Meridian … Kenaikan Agung, with "Pet", "Dungeon" and "Loadout" left in English. [keep]
20. Jack of All Trades / Extra Hands can give a 5th worker slot, but the Workers screen (F40) shows only 4; the skill screens list all of them. [leave it: almost nobody gets there in v1.0]
21. The Vietnamese store listing calls the player "bạn" (usual for store text), while the game says "ngươi" (wuxia voice). [keep]
22. The Hub shows no active buffs (pills or meals), and its board has no place for them. Active meals show on the Cooking screen. [leave it as the board has it]

## 6. Then
When you say **"build it"**, I build 1.0.0+6 (AAB) and give you the upload steps.
