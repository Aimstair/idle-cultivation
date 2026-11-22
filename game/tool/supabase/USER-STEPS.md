# Supabase setup: cloud save, validated saves, leaderboards

Do this once per Supabase project (prod, and dev if you use one). It takes about 2 minutes. No Edge Function, no pg_cron, no setting to toggle (Anonymous sign-ins stay on, as for M1).

1. Open the Supabase dashboard, pick the project, then go to **SQL Editor → New query**.
2. Paste all of **`001_cloud_save.sql`** → **Run**. (It is the old `schema.sql`. If you already ran that, running it again is safe.)
3. **New query** → paste all of **`002_leaderboards.sql`** → **Run**. If Supabase asks "This query has destructive operations", click **Run this query**. That warning is for the two `drop policy` lines, which close direct writes to `saves`.
4. **New query** → paste all of **`003_leaderboard_rules.g.sql`** → **Run**.
5. Optional check: **New query** → paste **`tests/leaderboards_test.sql`** → **Run**. The result should be one row: `leaderboards: all checks passed`. The test removes everything it creates.

Run them in this order (001 → 002 → 003) whenever you run them again. Running 001 alone would re-open direct save writes until 002 runs again.

## Later

- **After a balance change, a new realm (Mahayana), or before launch:** run `dart run tool/gen_leaderboard_rules.dart` in `game/`, commit, then paste `003_leaderboard_rules.g.sql` again → **Run**. `test/backend/leaderboard_rules_test.dart` fails until you regenerate.
- **Before launch:** set `rankSeasonEpochWeek` in `lib/core/content/quests.dart` to the launch Monday, so Power Season 1 starts at launch. Then regenerate and run 003 as above.
- **Cheaters:** `admin_queries.sql` lists flagged and banned players. It also has the lines to ban, unban, or block a word in names.

## What the app does

- Every cloud upload calls `submit_save`. The save is always stored, then its summary is checked against the player's last accepted one and the server clock. A plausible summary updates the boards. An implausible one is flagged: the player keeps their last good score and sees "Checking your latest progress". After 3 flagged episodes the player is hidden from the boards; their game is not affected.
- Until step 3 is done, the app keeps uploading saves the M1 way, with no ranks.
- Builds without `env/*.json` keys (web, tests) never contact Supabase. F56 then shows only the player's own score.
