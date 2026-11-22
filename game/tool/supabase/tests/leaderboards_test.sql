-- Leaderboard + validated-save checks for 002_leaderboards.sql with the rules of 003. Optional.
-- Paste into Supabase -> SQL Editor -> Run (after 001-003). Everything runs in one block that rolls itself
-- back, so no test users or rows stay behind. Success: one row "leaderboards: all checks passed".
-- A failed check stops with an error naming it.
do $test$
declare
  r jsonb := (select value from public.lb_config where key = 'rules');
  a uuid := '00000000-0000-4000-8000-00000000000a'; -- a 30-day-old honest player at GC 9
  b uuid := '00000000-0000-4000-8000-00000000000b'; -- a fresh account claiming VB 9
  c uuid := '00000000-0000-4000-8000-00000000000c'; -- flagged three times: shadow-banned
  d uuid := '00000000-0000-4000-8000-00000000000d'; -- ties with a on the realm board, later
  wk int := public.lb_week(now());
  honest jsonb;
  res jsonb;
  n int;
  ok boolean;
begin
  if r is null then raise exception 'run 003_leaderboard_rules.g.sql first'; end if;
  begin
    -- ------------------------------------------------------------ weeks and seasons (the game's weekIndex)
    assert public.lb_week('2026-11-23 00:00:00+00') = 2969, 'week index of Monday 2026-11-23 (Dart weekIndex)';
    assert public.lb_week('2026-11-29 23:59:59+00') = 2969, 'Sunday is the same week';
    assert public.lb_week('2026-11-30 00:00:00+00') = 2970, 'Monday 00:00 UTC starts the next week';
    assert public.lb_period_end('tower', 2969, r) = '2026-11-30 00:00:00+00'::timestamptz, 'tower week ends Monday 00:00 UTC';
    assert public.lb_period('realm', now(), r) = 0, 'realm board is all-time';
    assert public.lb_period('power', '2026-11-23 00:00:00+00', r)
      = floor((2969 - (r ->> 'seasonEpochWeek')::int)::numeric / (r ->> 'seasonWeeks')::int)::int, 'power season index';
    assert public.lb_period_end('power', 0, r) = to_timestamp((((r ->> 'seasonEpochWeek')::bigint + (r ->> 'seasonWeeks')::int) * 7 - 3) * 86400),
      'season 1 ends seasonWeeks after the epoch';

    -- ------------------------------------------------------------ names
    assert public.lb_name_problem('Lin Yue') is null, 'a normal name';
    assert public.lb_name_problem('  Bai   Wuchen ') is null, 'spaces are trimmed and collapsed';
    assert public.lb_name_problem('Cassandra') is null and public.lb_name_problem('Hancock') is null
       and public.lb_name_problem('Dickens') is null, 'whole-word entries do not hit ordinary names';
    assert public.lb_name_problem('Dick') = 'blocked', 'whole word';
    assert public.lb_name_problem('Big Fucker') = 'blocked', 'anywhere';
    assert public.lb_name_problem('F u c k') = 'blocked', 'spaced out';
    assert public.lb_name_problem('Admin') = 'blocked', 'impersonation';
    assert public.lb_name_problem('X') = 'length' and public.lb_name_problem('Abcdefghijklmnopq') = 'length', 'length 2-16';
    assert public.lb_name_problem('Lin2') = 'chars' and public.lb_name_problem('-Lin') = 'chars', 'letters first, then letters, space, '' and -';
    assert public.lb_name_problem('') = 'empty', 'empty';

    -- ------------------------------------------------------------ the plausibility check (pure)
    honest := jsonb_build_object('realm', 4, 'level', 9, 'best', 44, 'play', 864000, 'power', 2e7, 'towerFloor', 10);
    assert cardinality(public.lb_check('{"best": 0, "play": 0}', honest, 30 * 86400, r)) = 0, 'GC 9 after 30 days is fine';
    assert 'realm_fast' = any (public.lb_check('{"best": 0, "play": 0}', honest || '{"play": 3000}', 3600, r)),
      'GC 9 one hour after sign-up is too fast';
    assert 'realm_fast' = any (public.lb_check('{"best": 44, "play": 0}', honest || '{"best": 63, "realm": 7, "level": 1}', 3600, r)),
      'GC 9 -> VB 1 in an hour is too fast';
    assert cardinality(public.lb_check('{"best": 44, "play": 0}', honest || '{"best": 63, "realm": 7, "level": 1, "power": 5e9}', 20 * 86400, r)) = 0,
      'GC 9 -> VB 1 in 20 days is fine';
    assert 'realm_ceiling' = any (public.lb_check('{"best": 0}', honest || '{"best": 72, "realm": 8, "level": 1}', 1e8, r)), 'past VB 9';
    assert 'realm_inconsistent' = any (public.lb_check('{"best": 0}', honest || '{"best": 40}', 30 * 86400, r)), 'current above best';
    assert 'play_fast' = any (public.lb_check('{"best": 44, "play": 864000}', honest || '{"play": 950000}', 3600, r)),
      'a day of play in an hour';
    assert cardinality(public.lb_check('{"best": 44, "play": 864000}', honest || '{"play": 867000}', 3600, r)) = 0, 'an hour in an hour';
    assert 'power_cap' = any (public.lb_check('{"best": 44}', honest || '{"power": 1e12}', 30 * 86400, r)), 'edited power';
    assert 'tower_power' = any (public.lb_check('{"best": 44}', honest || '{"towerFloor": 200}', 30 * 86400, r)), 'floor 200 at 2e7 power';
    assert 'tower_locked' = any (public.lb_check('{"best": 20}', honest || '{"realm": 2, "level": 3, "best": 20, "power": 1e5, "towerFloor": 1}', 30 * 86400, r)),
      'tower before GC 1';
    assert public.lb_check('{}', honest || '{"level": 0}', 1, r) = array['bad_values'], 'level 0';
    assert public.lb_check('{}', honest || '{"power": "lots"}', 1, r) = array['bad_values'], 'not a number';
    assert public.lb_check('{}', honest || '{"play": -5}', 1, r) = array['bad_values'], 'negative';

    -- ------------------------------------------------------------ the flow, as players
    insert into auth.users (id, created_at) values
      (a, now() - interval '30 days'), (b, now() - interval '1 hour'), (c, now() - interval '30 days'), (d, now() - interval '30 days');

    execute 'set local role authenticated';
    perform set_config('request.jwt.claim.sub', a::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
    res := public.submit_save('save of a', 3, 'test', honest || jsonb_build_object('name', 'Lin Yue', 'female', true, 'title', 'Core Disciple',
      'rebirths', 1, 'towerWeek', wk));
    assert res ->> 'status' = 'ok' and (res ->> 'name_ok')::boolean, 'honest upload accepted: ' || res::text;
    assert (select data from public.saves where user_id = a) = 'save of a', 'the save is stored';
    -- direct writes are closed
    ok := false;
    begin
      insert into public.lb_entries (board, period, user_id, score) values ('realm', 0, a, 999);
    exception when insufficient_privilege then ok := true;
    end;
    assert ok, 'players cannot write lb_entries';
    ok := false;
    begin
      update public.saves set data = 'tampered' where user_id = a;
      get diagnostics n = row_count;
      ok := n = 0;
    exception when insufficient_privilege then ok := true;
    end;
    assert ok, 'players cannot update saves directly';
    ok := false;
    begin
      perform public.lb_check('{}', '{}', 0, r);
    exception when insufficient_privilege then ok := true;
    end;
    assert ok, 'helpers are not callable by players';

    -- b: a fresh account with an edited save
    perform set_config('request.jwt.claim.sub', b::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', b, 'role', 'authenticated')::text, true);
    res := public.submit_save('save of b', 3, 'test', jsonb_build_object('realm', 7, 'level', 9, 'best', 71, 'play', 3000, 'power', 1e10,
      'towerWeek', wk, 'towerFloor', 150, 'name', 'Fuck Face', 'female', false, 'title', ''));
    assert res ->> 'status' = 'pending', 'edited save flagged: ' || res::text;
    assert res ->> 'name_ok' = 'false' and res ->> 'name' like 'Cultivator %', 'refused name falls back';
    assert (select data from public.saves where user_id = b) = 'save of b', 'a flagged save is still stored';
    res := public.leaderboard('realm', 50);
    assert jsonb_array_length(res -> 'rows') = 1 and res -> 'rows' -> 0 ->> 'name' = 'Lin Yue', 'only a is on the realm board: ' || res::text;
    assert res -> 'me' ->> 'rank' is null and res -> 'me' ->> 'status' = 'pending', 'b is not ranked and sees pending';
    res := public.set_display_name('Ass');
    assert not (res ->> 'ok')::boolean and res ->> 'reason' = 'blocked', 'blocked name refused';
    res := public.set_display_name('Bai Wuchen');
    assert (res ->> 'ok')::boolean, 'good name accepted';

    -- d: the same realm as a, later (ties go to who got there first)
    perform set_config('request.jwt.claim.sub', d::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', d, 'role', 'authenticated')::text, true);
    execute 'reset role';
    update public.lb_entries set reached_at = reached_at - interval '1 day' where user_id = a; -- a got there a day earlier
    execute 'set local role authenticated';
    res := public.submit_save('save of d', 3, 'test', honest || jsonb_build_object('name', 'Mo Lanting', 'power', 3e7, 'towerWeek', wk, 'towerFloor', 12));
    assert res ->> 'status' = 'ok', 'd accepted';
    res := public.leaderboard('realm', 50);
    assert res -> 'rows' -> 0 ->> 'name' = 'Lin Yue' and res -> 'rows' -> 1 ->> 'name' = 'Mo Lanting', 'tie: earlier first ' || res::text;
    assert (res -> 'me' ->> 'rank')::int = 2, 'd is #2 on realm';
    res := public.leaderboard('power', 50);
    assert res -> 'rows' -> 0 ->> 'name' = 'Mo Lanting' and (res -> 'me' ->> 'rank')::int = 1, 'd leads power';
    assert res ->> 'ends_at' is not null, 'power season has an end';
    res := public.leaderboard('tower', 50);
    assert (res ->> 'period')::int = wk and jsonb_array_length(res -> 'rows') = 2, 'tower board this week';
    assert (public.my_rank('tower') ->> 'rank')::int = 1, 'my_rank';
    -- a higher score replaces, a lower one does not
    execute 'reset role';
    update public.lb_players set checked_at = null where user_id = d;
    execute 'set local role authenticated';
    res := public.submit_save('save of d 2', 3, 'test', honest || jsonb_build_object('name', 'Mo Lanting', 'power', 1e7, 'towerWeek', wk, 'towerFloor', 3));
    execute 'reset role';
    assert (select score from public.lb_entries where user_id = d and board = 'power') = 3e7, 'season best kept';
    assert (select score from public.lb_entries where user_id = d and board = 'tower') = 12, 'week best kept';

    -- c: three flagged episodes -> hidden from the boards (and still sees a rank)
    perform set_config('request.jwt.claim.sub', c::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', c, 'role', 'authenticated')::text, true);
    for n in 1..3 loop
      execute 'reset role';
      update public.lb_players set checked_at = null where user_id = c;
      execute 'set local role authenticated';
      res := public.submit_save('c', 3, 'test', honest || jsonb_build_object('name', 'Gu Feiyang', 'power', 5e7 + n, 'towerWeek', wk));
      assert res ->> 'status' = 'ok', 'c honest ' || n;
      execute 'reset role';
      update public.lb_players set checked_at = null where user_id = c;
      execute 'set local role authenticated';
      res := public.submit_save('c', 3, 'test', honest || jsonb_build_object('name', 'Gu Feiyang', 'power', 1e13, 'towerWeek', wk));
      assert res ->> 'status' = case when n < 3 then 'pending' else 'ok' end, 'c flagged ' || n || ': ' || res::text;
    end loop;
    execute 'reset role';
    assert (select banned and strikes = 3 from public.lb_players where user_id = c), 'c banned after 3 strikes';
    assert (select count(*) from public.lb_flags where user_id = c) = 3, 'three flag rows for review';
    execute 'set local role authenticated';
    res := public.leaderboard('power', 50);
    assert (res -> 'me' ->> 'rank')::int = 1, 'the banned player still sees a rank (shadow ban)';
    perform set_config('request.jwt.claim.sub', a::text, true);
    perform set_config('request.jwt.claims', json_build_object('sub', a, 'role', 'authenticated')::text, true);
    res := public.leaderboard('power', 50);
    assert not exists (select 1 from jsonb_array_elements(res -> 'rows') x where x ->> 'name' = 'Gu Feiyang'), 'others do not see c';
    assert (res ->> 'total')::int = 2, 'total counts the visible players';
    -- not signed in
    perform set_config('request.jwt.claim.sub', '', true);
    perform set_config('request.jwt.claims', '', true);
    ok := false;
    begin
      perform public.leaderboard('realm', 10);
    exception when raise_exception then ok := sqlerrm = 'not signed in';
    end;
    assert ok, 'boards need a session';
    execute 'reset role';

    raise exception 'lb_test_rollback';
  exception when raise_exception then
    if sqlerrm <> 'lb_test_rollback' then raise; end if;
  end;
end;
$test$;

select 'leaderboards: all checks passed' as result;
