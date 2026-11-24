# What's left before v1.0.0+6 (updated 2026-11-24)

Done on your side: the Supabase SQL, the console steps, and all 22 decisions plus the follow-ups.

## 1. Launch day: Friday 27 November 2026 (one setting, in the Firebase console)
In Firebase → Remote Config, set **`event_start_yyyymmdd`** to **`20261127`** and publish.
- This starts the launch event "Opening of the Mountain Gate" on launch day, for 2 weeks, for everyone.
- While it's `0`, each player instead gets the event for 2 weeks from their own install day.
- If launch moves, change this number to the new day. No app update is needed.

The leaderboard seasons already start in launch week (Monday 23 November), so nothing else changes.

## 2. Character images (optional before launch)
114 images are ready to generate. Every monster, boss and pet without an approved image uses a stand-in, so launch isn't blocked.
1. Open `art/_review/next.html` to `next5.html` in Chrome, one page per ChatGPT account.
2. Each card has **Copy image** and **Copy prompt**. Paste both into ChatGPT.
3. Save the image into `art/_inbox/` with the card's id as the file name, then tell me **"check inbox"**.

## 3. Build
Say **"build it"** and I'll build 1.0.0+6 (AAB) and give you the upload steps.
