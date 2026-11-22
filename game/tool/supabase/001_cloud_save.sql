-- Idle Cultivation: cloud save + account deletion (M1-PLAN §4). Formerly schema.sql.
-- Paste into Supabase -> SQL Editor -> Run. Safe to run again (idempotent). Then 002 and 003 (USER-STEPS.md).
--
-- One row per player (anonymous or Google-linked auth user). Row Level Security: a player can only
-- read and write their own row (002_leaderboards.sql then closes direct writes: uploads go through
-- submit_save). Deleting the auth user deletes the save (on delete cascade).

create table if not exists public.saves (
  user_id      uuid primary key references auth.users (id) on delete cascade,
  data         text        not null,            -- the save codec's text (sha256-checksummed)
  version      int         not null,            -- save format version (SaveCodec.version)
  play_seconds double precision not null default 0, -- for "which save is further along" prompts
  realm        int         not null default 1,
  level        int         not null default 1,
  rebirths     int         not null default 0,
  device       text,
  updated_at   timestamptz not null default now()
);

alter table public.saves enable row level security;

drop policy if exists "own save: read"   on public.saves;
drop policy if exists "own save: insert" on public.saves;
drop policy if exists "own save: update" on public.saves;
drop policy if exists "own save: delete" on public.saves;

create policy "own save: read"   on public.saves for select to authenticated using ((select auth.uid()) = user_id);
create policy "own save: insert" on public.saves for insert to authenticated with check ((select auth.uid()) = user_id);
create policy "own save: update" on public.saves for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own save: delete" on public.saves for delete to authenticated using ((select auth.uid()) = user_id);

-- Saves can be large-ish text; keep a sane ceiling (2 MB) so a bug cannot fill the database.
alter table public.saves drop constraint if exists saves_data_size;
alter table public.saves add constraint saves_data_size check (octet_length(data) <= 2 * 1024 * 1024);

-- In-app "Delete account" (Play policy): removes the caller's auth user, which cascades to the save.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = ''
as $$
begin
  if auth.uid() is null then
    raise exception 'not signed in';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.delete_my_account() to authenticated;
