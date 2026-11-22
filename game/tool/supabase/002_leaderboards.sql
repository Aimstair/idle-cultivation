-- Idle Cultivation: leaderboards + server-validated saves (M2; content/13-Sect-Events §3, board F56).
-- Paste into Supabase -> SQL Editor -> Run, after 001_cloud_save.sql. Safe to run again (idempotent).
-- Then run 003_leaderboard_rules.g.sql (the balance numbers the checks use; regenerated from the game).
--
-- How it works (pure SQL, no Edge Function, no pg_cron):
-- * The app uploads through one function, submit_save(data, version, device, summary). It ALWAYS stores
--   the save (players never lose data), then checks the summary (realm, best realm, power, Trial Tower
--   floor, play time) against the player's last accepted summary and the server clock, using the limits
--   in lb_config 'rules' (003). A plausible summary becomes the new baseline and updates the boards; an
--   implausible one is flagged and leaves the boards at the last plausible score. A flagged player is
--   re-checked on every later upload against the same old baseline, so an honest player who was only
--   early (e.g. played offline before the first sign-in) clears once the server clock catches up.
-- * Boards: realm (all-time, best realm + level, ties by who got there first), power (6-week seasons),
--   tower (weekly, Monday 00:00 UTC, the same week as the game's weekIndex). Periods are computed from the
--   clock when needed, so nothing has to run on a schedule; old periods stay for rewards and history.
-- * Strikes: each flagged episode (or a hard violation, at most hourly) adds a strike; at
--   rules.autoBanStrikes the player is shadow-banned from the boards (hidden from others, still sees a
--   rank; the single-player game is untouched). Review and unban with admin_queries.sql.
-- * Writes only through the functions: the lb_* tables have RLS on and no policies, and direct inserts /
--   updates of `saves` are closed (players can still read and delete their own save).

-- ------------------------------------------------------------------ tables
create table if not exists public.lb_config (
  key        text primary key,
  value      jsonb not null,
  updated_at timestamptz not null default now()
);

create table if not exists public.lb_players (
  user_id      uuid primary key references auth.users (id) on delete cascade,
  display_name text not null default '',
  name_ok      boolean not null default true,  -- false: the chosen name was refused, a fallback is shown
  title        text not null default '',
  female       boolean not null default false,
  realm        int not null default 0,          -- current life, as last accepted (the realm chip)
  level        int not null default 1,
  first_seen   timestamptz not null default now(), -- the auth account's creation (server clock)
  -- the last accepted summary (the baseline the next upload is checked against)
  accepted_at  timestamptz not null default now(),
  best_ladder  int not null default 0,          -- realm * 9 + level - 1, lifetime best
  play_seconds double precision not null default 0,
  power        double precision not null default 0,
  -- review state
  status       text not null default 'ok' check (status in ('ok', 'flagged')),
  reasons      text[] not null default '{}',
  strikes      int not null default 0,
  banned       boolean not null default false,  -- shadow ban (boards only); set by strikes or by hand
  checked_at   timestamptz,                     -- the last check (throttle)
  flag_log_at  timestamptz,                     -- the last lb_flags row (at most hourly)
  uploads      int not null default 0,
  flagged_uploads int not null default 0
);

create table if not exists public.lb_entries (
  board      text not null check (board in ('realm', 'power', 'tower')),
  period     int not null,                      -- realm: 0; power: season index; tower: week index
  user_id    uuid not null references auth.users (id) on delete cascade,
  score      double precision not null,
  reached_at timestamptz not null default now(), -- when the score was first reached (tie-break)
  primary key (board, period, user_id)
);
create index if not exists lb_entries_rank on public.lb_entries (board, period, score desc, reached_at asc);

-- an audit trail of flagged uploads for review (at most one row per player per hour)
create table if not exists public.lb_flags (
  id       bigint generated always as identity primary key,
  user_id  uuid not null references auth.users (id) on delete cascade,
  at       timestamptz not null default now(),
  reasons  text[] not null,
  claimed  jsonb not null,
  baseline jsonb not null,
  elapsed_seconds double precision not null
);
create index if not exists lb_flags_user on public.lb_flags (user_id, at desc);

-- names the boards refuse: `whole_word` = only as a whole word (or the whole name), else anywhere inside
-- the name once spaces, hyphens and apostrophes are removed. Add more with admin_queries.sql.
create table if not exists public.lb_blocked_words (
  word       text primary key check (word ~ '^[a-z]+$'),
  whole_word boolean not null default false
);

insert into public.lb_blocked_words (word, whole_word) values
  -- anywhere in the name
  ('fuck', false), ('fuk', false), ('shit', false), ('cunt', false), ('nigger', false), ('nigga', false),
  ('faggot', false), ('fagot', false), ('bitch', false), ('whore', false), ('slut', false), ('penis', false),
  ('vagina', false), ('dildo', false), ('pussy', false), ('porn', false), ('hitler', false), ('retard', false),
  ('molest', false), ('pedophile', false), ('paedophile', false), ('kike', false), ('wank', false),
  ('twat', false), ('jizz', false), ('asshole', false), ('bastard', false), ('hentai', false),
  ('blowjob', false), ('handjob', false), ('rapist', false), ('nazi', false), ('isis', false),
  ('motherfucker', false), ('bollock', false), ('clit', false), ('cocksucker', false), ('dickhead', false),
  -- only as a whole word (they hide inside ordinary names: Cassandra, Hancock, Dickens, Scunthorpe ...)
  ('ass', true), ('arse', true), ('cock', true), ('dick', true), ('cum', true), ('tits', true), ('tit', true),
  ('anal', true), ('anus', true), ('rape', true), ('raped', true), ('spic', true), ('chink', true),
  ('fag', true), ('fags', true), ('homo', true), ('pedo', true), ('sex', true), ('sexy', true), ('xxx', true),
  ('nude', true), ('nudes', true), ('boobs', true), ('kys', true), ('kkk', true),
  -- impersonation
  ('admin', true), ('administrator', true), ('moderator', true), ('mod', true), ('gm', true),
  ('developer', true), ('dev', true), ('official', true), ('support', true), ('staff', true)
on conflict (word) do nothing;

-- ------------------------------------------------------------------ RLS: no direct access to the lb_* tables
alter table public.lb_config        enable row level security;
alter table public.lb_players       enable row level security;
alter table public.lb_entries       enable row level security;
alter table public.lb_flags         enable row level security;
alter table public.lb_blocked_words enable row level security;
revoke all on table public.lb_config, public.lb_players, public.lb_entries, public.lb_flags, public.lb_blocked_words
  from anon, authenticated;

-- saves: from now on written only through submit_save (which validates); read / delete stay open to the owner
drop policy if exists "own save: insert" on public.saves;
drop policy if exists "own save: update" on public.saves;

-- ------------------------------------------------------------------ helpers (not callable by players)
-- A JSON number, or [d] for anything else (strings, null, missing).
create or replace function public.lb_num(v jsonb, d double precision default 0)
returns double precision language sql immutable set search_path = '' as $$
  select case when jsonb_typeof(v) = 'number' then (v #>> '{}')::double precision else d end
$$;

create or replace function public.lb_int(v jsonb, d int default 0)
returns int language sql immutable set search_path = '' as $$
  select case when jsonb_typeof(v) = 'number'
    then greatest(-2000000000, least(2000000000, floor((v #>> '{}')::numeric)))::int else d end
$$;

-- The game's weekIndex (content/shop.dart): (epoch days + 3) div 7, weeks start Monday 00:00 UTC.
create or replace function public.lb_week(t timestamptz)
returns int language sql immutable set search_path = '' as $$
  select ((floor(extract(epoch from t) / 86400)::bigint + 3) / 7)::int
$$;

-- The board's current period at [t]: realm 0 (all-time), tower the week, power the 6-week season.
create or replace function public.lb_period(p_board text, t timestamptz, r jsonb)
returns int language sql immutable set search_path = '' as $$
  select case p_board
    when 'realm' then 0
    when 'tower' then public.lb_week(t)
    when 'power' then floor((public.lb_week(t) - (r ->> 'seasonEpochWeek')::int)::numeric / (r ->> 'seasonWeeks')::int)::int
  end
$$;

-- When [period] of [p_board] ends (null = never).
create or replace function public.lb_period_end(p_board text, period int, r jsonb)
returns timestamptz language sql immutable set search_path = '' as $$
  select case p_board
    when 'tower' then to_timestamp((((period + 1)::bigint * 7) - 3) * 86400)
    when 'power' then to_timestamp(((((r ->> 'seasonEpochWeek')::int + (period + 1) * (r ->> 'seasonWeeks')::int)::bigint * 7) - 3) * 86400)
  end
$$;

-- Trim and collapse spaces (null for an empty name).
create or replace function public.lb_norm_name(p text)
returns text language sql immutable set search_path = '' as $$
  select nullif(regexp_replace(btrim(coalesce(p, '')), '\s+', ' ', 'g'), '')
$$;

-- Why [p] can't be shown on the boards (null = fine): 'empty' | 'length' | 'chars' | 'blocked'.
-- The same letters the hero's name allows (F63: A-Z, a-z, apostrophe, space, hyphen; 16 at most).
create or replace function public.lb_name_problem(p text, min_len int default 2, max_len int default 16)
returns text language plpgsql stable set search_path = '' as $$
declare
  n text := public.lb_norm_name(p);
  squashed text;
  words text[];
begin
  if n is null then
    return case when min_len > 0 then 'empty' end;
  end if;
  if char_length(n) < min_len or char_length(n) > max_len then return 'length'; end if;
  if n !~ '^[A-Za-z][A-Za-z'' -]*$' then return 'chars'; end if;
  squashed := lower(regexp_replace(n, '[^A-Za-z]', '', 'g'));
  words := regexp_split_to_array(lower(n), '[^a-z]+');
  if exists (
    select 1 from public.lb_blocked_words b
    where (not b.whole_word and position(b.word in squashed) > 0)
       or (b.whole_word and (b.word = any (words) or b.word = squashed))
  ) then
    return 'blocked';
  end if;
  return null;
end;
$$;

-- The plausibility check: the reasons the claimed summary [c] can't follow the accepted baseline [base]
-- after [elapsed_s] seconds of server time (empty = plausible). [r] = lb_config 'rules' (003).
--   c:    {realm, level, best, play, power, towerFloor}   base: {best, play}
--   bad_values         negative / out-of-range numbers (never from an honest client)
--   realm_inconsistent the current realm is above the lifetime best
--   realm_ceiling      past the content ceiling (VB 9 in v1.0)
--   realm_fast         a new best realm sooner than the fastest route allows (frontierDays x slack)
--   play_fast          more play time than server time passed
--   power_cap          combat power above the cap for the best realm (powerRef x slack)
--   tower_locked       a tower floor before the tower unlocks
--   tower_power        a tower floor too far above what that power can clear (floor power x1.08 each)
create or replace function public.lb_check(base jsonb, c jsonb, elapsed_s double precision, r jsonb)
returns text[] language plpgsql immutable set search_path = '' as $$
declare
  out text[] := '{}';
  s jsonb := r -> 'slack';
  max_ladder int := (r ->> 'maxLadder')::int;
  realm int := public.lb_int(c -> 'realm', -1);
  level int := public.lb_int(c -> 'level', -1);
  best int := public.lb_int(c -> 'best', -1);
  play double precision := public.lb_num(c -> 'play', -1);
  power double precision := public.lb_num(c -> 'power', -1);
  floor_ int := public.lb_int(c -> 'towerFloor', 0);
  base_best int := least(greatest(coalesce((base ->> 'best')::int, 0), 0), max_ladder);
  base_play double precision := coalesce((base ->> 'play')::double precision, 0);
  el double precision := greatest(coalesce(elapsed_s, 0), 0);
  need_days double precision;
  cap double precision;
  max_floor double precision;
begin
  if realm < 0 or level < 1 or level > 9 or best < 0 or play < 0 or power < 0 or floor_ < 0 then
    return array['bad_values'];
  end if;
  if realm * 9 + level - 1 > best then out := out || 'realm_inconsistent'::text; end if;
  if best > max_ladder then
    return out || 'realm_ceiling'::text; -- nothing else can be looked up past the ceiling
  end if;
  if play - base_play > el * (s ->> 'play')::double precision + (s ->> 'playGraceSeconds')::double precision then
    out := out || 'play_fast'::text;
  end if;
  if best > base_best then
    need_days := ((r -> 'frontierDays' ->> best)::double precision - (r -> 'frontierDays' ->> base_best)::double precision)
      * (s ->> 'realm')::double precision - (s ->> 'realmGraceDays')::double precision;
    if need_days * 86400 > el then out := out || 'realm_fast'::text; end if;
  end if;
  cap := (r -> 'powerRef' ->> best)::double precision * (s ->> 'power')::double precision;
  if power > cap then out := out || 'power_cap'::text; end if;
  if floor_ > 0 then
    if best < (r ->> 'towerUnlockLadder')::int then
      out := out || 'tower_locked'::text;
    else
      max_floor := 1 + ln(greatest(least(power, cap) * (s ->> 'tower')::double precision / (r ->> 'towerRec1')::double precision, 1e-9))
        / ln((r ->> 'towerFloorMult')::double precision);
      if floor_ > max_floor then out := out || 'tower_power'::text; end if;
    end if;
  end if;
  return out;
end;
$$;

-- What the app is told after an upload: 'ok' or 'pending' (flagged); a shadow-banned player sees 'ok'.
create or replace function public.lb_status(pl public.lb_players)
returns jsonb language sql stable set search_path = '' as $$
  select jsonb_build_object(
    'status', case when pl.status = 'flagged' and not pl.banned then 'pending' else 'ok' end,
    'name', pl.display_name,
    'name_ok', pl.name_ok)
$$;

-- The player's row, created on first use with the baseline at the account's creation (server clock).
create or replace function public.lb_player_row(uid uuid)
returns public.lb_players language plpgsql volatile set search_path = '' as $$
declare
  pl public.lb_players;
  fs timestamptz;
begin
  select * into pl from public.lb_players where user_id = uid for update;
  if found then return pl; end if;
  fs := coalesce((select least(now(), u.created_at) from auth.users u where u.id = uid), now());
  insert into public.lb_players (user_id, first_seen, accepted_at, display_name)
  values (uid, fs, fs, 'Cultivator ' || upper(left(replace(uid::text, '-', ''), 4)))
  on conflict (user_id) do nothing;
  select * into pl from public.lb_players where user_id = uid for update;
  return pl;
end;
$$;

-- Rank of [uid] on [p_board] / [per] among the visible (not banned) players; the player is counted even
-- when banned, so a shadow-banned player still sees a rank. Null when the player has no entry.
create or replace function public.lb_rank_of(p_board text, per int, uid uuid)
returns jsonb language sql stable set search_path = '' as $$
  select case when e.user_id is null then null else jsonb_build_object(
    'rank', 1 + (select count(*) from public.lb_entries o join public.lb_players op on op.user_id = o.user_id
                 where o.board = p_board and o.period = per and not op.banned and o.user_id <> uid
                   and (o.score > e.score or (o.score = e.score and o.reached_at < e.reached_at))),
    'score', e.score) end
  from (select 1) one
  left join public.lb_entries e on e.board = p_board and e.period = per and e.user_id = uid
$$;

revoke all on function public.lb_num(jsonb, double precision), public.lb_int(jsonb, int), public.lb_week(timestamptz),
  public.lb_period(text, timestamptz, jsonb), public.lb_period_end(text, int, jsonb), public.lb_norm_name(text),
  public.lb_name_problem(text, int, int), public.lb_check(jsonb, jsonb, double precision, jsonb),
  public.lb_status(public.lb_players), public.lb_player_row(uuid), public.lb_rank_of(text, int, uuid)
  from public, anon, authenticated;

-- ------------------------------------------------------------------ the app's functions
-- Upload: stores the save, then validates the summary and updates the boards.
-- p_summary: {realm, level, best, rebirths, play, power, towerWeek, towerFloor, name, female, title}
create or replace function public.submit_save(p_data text, p_version int, p_device text, p_summary jsonb)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  t timestamptz := now();
  c jsonb := coalesce(p_summary, '{}'::jsonb);
  r jsonb;
  pl public.lb_players;
  reasons text[];
  elapsed double precision;
  nm text;
  hard boolean;
  per int;
begin
  if uid is null then
    raise exception 'not signed in';
  end if;

  -- 1. the save, always (the cloud copy never depends on the checks)
  insert into public.saves (user_id, data, version, play_seconds, realm, level, rebirths, device, updated_at)
  values (uid, p_data, p_version, greatest(public.lb_num(c -> 'play'), 0), public.lb_int(c -> 'realm', 0),
          public.lb_int(c -> 'level', 1), public.lb_int(c -> 'rebirths', 0), left(p_device, 32), t)
  on conflict (user_id) do update set
    data = excluded.data, version = excluded.version, play_seconds = excluded.play_seconds, realm = excluded.realm,
    level = excluded.level, rebirths = excluded.rebirths, device = excluded.device, updated_at = excluded.updated_at;

  -- 2. the boards (any failure here keeps the save above and reports 'error')
  begin
    select value into r from public.lb_config where key = 'rules';
    if r is null then
      return jsonb_build_object('status', 'unranked');
    end if;
    pl := public.lb_player_row(uid);
    -- the app sends at most once a minute; a faster caller gets the last answer
    if pl.checked_at is not null and t - pl.checked_at < interval '20 seconds' then
      return public.lb_status(pl);
    end if;

    -- name, title and look (shown with the score; refused names fall back to "Cultivator XXXX")
    nm := public.lb_norm_name(c ->> 'name');
    if nm is not null then
      if public.lb_name_problem(nm) is null then
        pl.display_name := nm;
        pl.name_ok := true;
      else
        pl.display_name := 'Cultivator ' || upper(left(replace(uid::text, '-', ''), 4));
        pl.name_ok := false;
      end if;
    end if;
    pl.title := case when public.lb_name_problem(c ->> 'title', 0, 32) is null then coalesce(public.lb_norm_name(c ->> 'title'), '') else '' end;
    pl.female := case when jsonb_typeof(c -> 'female') = 'boolean' then (c ->> 'female')::boolean else pl.female end;

    elapsed := extract(epoch from (t - pl.accepted_at));
    begin
      reasons := public.lb_check(jsonb_build_object('best', pl.best_ladder, 'play', pl.play_seconds), c, elapsed, r);
    exception when others then
      reasons := array['bad_values'];
    end;

    pl.uploads := pl.uploads + 1;
    pl.checked_at := t;
    if cardinality(reasons) = 0 then
      pl.status := 'ok';
      pl.reasons := '{}';
      pl.accepted_at := t;
      pl.best_ladder := greatest(pl.best_ladder, public.lb_int(c -> 'best'));
      pl.play_seconds := public.lb_num(c -> 'play');
      pl.power := public.lb_num(c -> 'power');
      pl.realm := public.lb_int(c -> 'realm');
      pl.level := public.lb_int(c -> 'level', 1);
      -- the boards keep each period's best
      insert into public.lb_entries as e (board, period, user_id, score, reached_at)
      values ('realm', 0, uid, pl.best_ladder, t),
             ('power', public.lb_period('power', t, r), uid, pl.power, t)
      on conflict (board, period, user_id) do update set score = excluded.score, reached_at = excluded.reached_at
        where excluded.score > e.score;
      per := public.lb_period('tower', t, r);
      if public.lb_int(c -> 'towerFloor') > 0 and public.lb_int(c -> 'towerWeek', -1) = per then
        insert into public.lb_entries as e (board, period, user_id, score, reached_at)
        values ('tower', per, uid, public.lb_int(c -> 'towerFloor'), t)
        on conflict (board, period, user_id) do update set score = excluded.score, reached_at = excluded.reached_at
          where excluded.score > e.score;
      end if;
    else
      hard := reasons && array['bad_values', 'tower_locked'];
      pl.flagged_uploads := pl.flagged_uploads + 1;
      if pl.status <> 'flagged' or (hard and (pl.flag_log_at is null or t - pl.flag_log_at > interval '1 hour')) then
        pl.strikes := pl.strikes + 1;
      end if;
      if pl.status <> 'flagged' or pl.reasons <> reasons or pl.flag_log_at is null or t - pl.flag_log_at > interval '1 hour' then
        insert into public.lb_flags (user_id, at, reasons, claimed, baseline, elapsed_seconds)
        values (uid, t, reasons, c, jsonb_build_object('best', pl.best_ladder, 'play', pl.play_seconds, 'accepted_at', pl.accepted_at), elapsed);
        pl.flag_log_at := t;
      end if;
      pl.status := 'flagged';
      pl.reasons := reasons;
      if coalesce((r ->> 'autoBanStrikes')::int, 0) > 0 and pl.strikes >= (r ->> 'autoBanStrikes')::int then
        pl.banned := true;
      end if;
    end if;

    update public.lb_players set
      display_name = pl.display_name, name_ok = pl.name_ok, title = pl.title, female = pl.female, realm = pl.realm,
      level = pl.level, accepted_at = pl.accepted_at, best_ladder = pl.best_ladder, play_seconds = pl.play_seconds,
      power = pl.power, status = pl.status, reasons = pl.reasons, strikes = pl.strikes, banned = pl.banned,
      checked_at = pl.checked_at, flag_log_at = pl.flag_log_at, uploads = pl.uploads, flagged_uploads = pl.flagged_uploads
    where user_id = uid;
    return public.lb_status(pl);
  exception when others then
    return jsonb_build_object('status', 'error');
  end;
end;
$$;

-- A board: the period, its end, the top [p_limit] (1-100) and the caller's own rank.
-- {board, period, ends_at, total, rows: [{rank, name, title, female, realm, level, score, you}], me}
create or replace function public.leaderboard(p_board text, p_limit int default 50)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  r jsonb;
  per int;
  lim int := least(greatest(coalesce(p_limit, 50), 1), 100);
  rows jsonb;
  total int;
  me jsonb;
  pl public.lb_players;
begin
  if uid is null then raise exception 'not signed in'; end if;
  if p_board is null or p_board not in ('realm', 'power', 'tower') then raise exception 'unknown board %', p_board; end if;
  select value into r from public.lb_config where key = 'rules';
  if r is null then raise exception 'leaderboard rules missing (run 003_leaderboard_rules.g.sql)'; end if;
  per := public.lb_period(p_board, now(), r);
  select coalesce(jsonb_agg(to_jsonb(x) order by x.rank), '[]'::jsonb) into rows from (
    select row_number() over (order by e.score desc, e.reached_at asc, e.user_id) as rank,
           p.display_name as name, p.title, p.female, p.realm, p.level, e.score, e.user_id = uid as you
    from public.lb_entries e join public.lb_players p on p.user_id = e.user_id
    where e.board = p_board and e.period = per and (not p.banned or e.user_id = uid)
    order by e.score desc, e.reached_at asc, e.user_id
    limit lim
  ) x;
  select count(*) into total from public.lb_entries e join public.lb_players p on p.user_id = e.user_id
  where e.board = p_board and e.period = per and not p.banned;
  select * into pl from public.lb_players where user_id = uid;
  me := public.lb_rank_of(p_board, per, uid);
  if pl.user_id is not null then
    me := coalesce(me, '{}'::jsonb) || public.lb_status(pl);
  end if;
  return jsonb_build_object('board', p_board, 'period', per, 'ends_at', public.lb_period_end(p_board, per, r),
    'total', total, 'rows', rows, 'me', me);
end;
$$;

-- The caller's rank on a board: {rank, score} (null without an entry this period).
create or replace function public.my_rank(p_board text)
returns jsonb language plpgsql stable security definer set search_path = '' as $$
declare
  r jsonb;
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  if p_board is null or p_board not in ('realm', 'power', 'tower') then raise exception 'unknown board %', p_board; end if;
  select value into r from public.lb_config where key = 'rules';
  if r is null then return null; end if;
  return public.lb_rank_of(p_board, public.lb_period(p_board, now(), r), auth.uid());
end;
$$;

-- Choose the name the boards show (the hero's name; F56 rename). {ok, name, reason}
create or replace function public.set_display_name(p_name text)
returns jsonb language plpgsql security definer set search_path = '' as $$
declare
  uid uuid := auth.uid();
  why text;
  pl public.lb_players;
begin
  if uid is null then raise exception 'not signed in'; end if;
  why := public.lb_name_problem(p_name);
  if why is not null then
    return jsonb_build_object('ok', false, 'reason', why);
  end if;
  pl := public.lb_player_row(uid);
  update public.lb_players set display_name = public.lb_norm_name(p_name), name_ok = true where user_id = uid;
  return jsonb_build_object('ok', true, 'name', public.lb_norm_name(p_name));
end;
$$;

revoke all on function public.submit_save(text, int, text, jsonb), public.leaderboard(text, int), public.my_rank(text),
  public.set_display_name(text) from public, anon;
grant execute on function public.submit_save(text, int, text, jsonb), public.leaderboard(text, int), public.my_rank(text),
  public.set_display_name(text) to authenticated;
