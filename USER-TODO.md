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

## 5. Decisions
All 22 answered on 2026-11-23 and done, except one:

**Still open: the Flying Sword cap.** You said "no cap". Each hit adds 2% of Max Qi, and Max Qi grows far faster than ATK. Without a cap, the bonus is about 4× your ATK at the end of Golden Core, 27× at the end of Soul Formation and 100×+ at Void Breaking, so a Flying Sword would do 30–100 times more damage than any other sword and trivialise every M2 boss and tribulation. Reply **a**, no cap anyway; **b**, a cap of +50% of the hit (my pick); or **c**, keep +25%. Until then it stays at +25%.

What your answers changed:
- **Rename (8):** the name you pick at creation is free and the first rename is free. After that, each rename uses a **Name Talisman** (Jade shop, 150 Jade).
- **Hub buffs (22):** a small chip under the profile shows the buff that ends first (+N for more). Tap it for the full list, with injuries listed separately.
- **Login calendar (9):** a Newcomer week, then a repeating 28-day Monthly calendar (300 Jade per cycle; day 28: a Spirit Beast Egg or a robe you don't own). It opens by itself once a day, and there's a calendar button in the Quests header. Old saves start at Newcomer day 1 too.
- **Event lanterns (10):** two lanterns hang on the Hub while the launch event runs.
- **Dungeons 4 and 5 (13):** Herb King's Garden (SF 1) and Void Labyrinth (VB 1) are in v1.0. The Labyrinth picks its paths itself unless you set "Labyrinth paths" to "Choose myself" in Combat settings.
- **Invented text (2):** the full list is in `REVIEW-TEXT.md`. Tell me any line you want changed.
- Everything else stays as it was.

**New, from the mock-data check (please confirm):**
- **F52 Starter offer:** the board's "Worth $9.99 · −90%" had no real price behind it (a Play-policy risk), so the card now says "Includes · 300 Jade · 4 items".
- **Menu → Sect tile:** it now says "Locked · coming soon" instead of "SF 1 · M3".

**Canvas boards:** the new and changed boards are in `design/screens/`: F72A/B/C login calendar, F01 Hub (buff chip and lanterns), F01B buff sheet, F54 Quests (calendar button) and F57 Jade shop (Name Talisman). The canvas artifact lives on your other claude.ai account. When you want them on the canvas, switch Claude Code to that account (`/login`) and say "update the canvas".

## 6. Then
When you say **"build it"**, I build 1.0.0+6 (AAB) and give you the upload steps.
