-- Leaderboard admin queries (002_leaderboards.sql). Run single statements in Supabase -> SQL Editor as
-- needed; none of them is part of the setup.

-- Who is flagged or banned, worst first (reasons: see lb_check in 002_leaderboards.sql).
select p.user_id, p.display_name, p.status, p.reasons, p.strikes, p.banned, p.best_ladder, p.power,
       p.accepted_at, p.checked_at, p.uploads, p.flagged_uploads
from public.lb_players p
where p.status = 'flagged' or p.banned or p.strikes > 0
order by p.banned desc, p.strikes desc, p.checked_at desc
limit 100;

-- One player's flag history: what they claimed, against which baseline, after how much server time.
-- select at, reasons, claimed, baseline, round((elapsed_seconds / 3600)::numeric, 1) as hours
-- from public.lb_flags where user_id = '<uuid>' order by at desc limit 50;

-- Shadow-ban by hand / lift a ban (clears the strikes too). Their single-player game is not affected.
-- update public.lb_players set banned = true where user_id = '<uuid>';
-- update public.lb_players set banned = false, strikes = 0, status = 'ok', reasons = '{}' where user_id = '<uuid>';

-- Block another word in names (whole_word = true: only as a whole word, for words that hide in normal names).
-- insert into public.lb_blocked_words (word, whole_word) values ('example', false) on conflict (word) do nothing;
-- Then refused names show as "Cultivator XXXX" from the player's next upload.

-- The top 10 of last week's Trial Tower (the Tower Lord frame) and of a finished Power season (rewards).
-- select row_number() over (order by e.score desc, e.reached_at) as rank, p.display_name, e.score, e.user_id
-- from public.lb_entries e join public.lb_players p using (user_id)
-- where e.board = 'tower' and e.period = public.lb_week(now()) - 1 and not p.banned
-- order by e.score desc, e.reached_at limit 10;

-- Housekeeping, if the tables ever grow: drop tower weeks older than a year and old flag rows.
-- delete from public.lb_entries where board = 'tower' and period < public.lb_week(now()) - 52;
-- delete from public.lb_flags where at < now() - interval '180 days';
