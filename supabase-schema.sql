-- ============================================================
--  Swimmers Progress  —  Supabase database setup
--  Run this ONCE: Supabase dashboard → SQL Editor → New query →
--  paste this whole file → Run.
--  Safe to re-run (uses "if not exists" / "drop policy if exists").
-- ============================================================

-- ---------- Tables ----------

create table if not exists public.levels (
  id          bigint generated always as identity primary key,
  name        text   not null,
  sort_order  int    not null default 0
);

create table if not exists public.skills (
  id          bigint generated always as identity primary key,
  level_id    bigint not null references public.levels(id) on delete cascade,
  name        text   not null,
  sort_order  int    not null default 0
);
create index if not exists skills_level_idx on public.skills(level_id);

create table if not exists public.swimmers (
  id               uuid primary key default gen_random_uuid(),
  name             text not null,
  current_level_id bigint references public.levels(id) on delete set null,
  note             text not null default '',
  note_updated_at  timestamptz,
  created_at       timestamptz not null default now()
);

create table if not exists public.swimmer_skills (
  swimmer_id  uuid    not null references public.swimmers(id) on delete cascade,
  skill_id    bigint  not null references public.skills(id)   on delete cascade,
  done        boolean not null default false,
  done_at     timestamptz,
  done_by     uuid    references auth.users(id) on delete set null,
  updated_at  timestamptz not null default now(),
  primary key (swimmer_id, skill_id)
);

-- A running log of free-text notes about a swimmer (newest first in the app).
create table if not exists public.swimmer_notes (
  id          bigint generated always as identity primary key,
  swimmer_id  uuid   not null references public.swimmers(id) on delete cascade,
  body        text   not null,
  created_by  uuid   references auth.users(id) on delete set null,
  created_at  timestamptz not null default now()
);
create index if not exists swimmer_notes_swimmer_idx on public.swimmer_notes(swimmer_id, created_at desc);

-- One row per coach, holding the display name shown next to skills they check off.
-- The app fills this in automatically the first time a coach logs in.
create table if not exists public.coaches (
  id           uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  created_at   timestamptz not null default now()
);

-- ---------- Row Level Security ----------
--  Everyone (even logged-out visitors) can READ everything.
--  Only logged-in users (the coaches) can change things.
--  A coach can only create/edit their OWN row in "coaches".

alter table public.levels         enable row level security;
alter table public.skills         enable row level security;
alter table public.swimmers       enable row level security;
alter table public.swimmer_skills enable row level security;
alter table public.swimmer_notes  enable row level security;
alter table public.coaches        enable row level security;

drop policy if exists "read levels"         on public.levels;
drop policy if exists "write levels"        on public.levels;
drop policy if exists "read skills"         on public.skills;
drop policy if exists "write skills"        on public.skills;
drop policy if exists "read swimmers"       on public.swimmers;
drop policy if exists "write swimmers"      on public.swimmers;
drop policy if exists "read swimmer_skills" on public.swimmer_skills;
drop policy if exists "write swimmer_skills"on public.swimmer_skills;
drop policy if exists "read swimmer_notes"  on public.swimmer_notes;
drop policy if exists "write swimmer_notes" on public.swimmer_notes;
drop policy if exists "read coaches"        on public.coaches;
drop policy if exists "manage own coach"    on public.coaches;

create policy "read levels"          on public.levels         for select using (true);
create policy "write levels"         on public.levels         for all to authenticated using (true) with check (true);
create policy "read skills"          on public.skills         for select using (true);
create policy "write skills"         on public.skills         for all to authenticated using (true) with check (true);
create policy "read swimmers"        on public.swimmers       for select using (true);
create policy "write swimmers"       on public.swimmers       for all to authenticated using (true) with check (true);
create policy "read swimmer_skills"  on public.swimmer_skills for select using (true);
create policy "write swimmer_skills" on public.swimmer_skills for all to authenticated using (true) with check (true);
create policy "read swimmer_notes"   on public.swimmer_notes  for select using (true);
create policy "write swimmer_notes"  on public.swimmer_notes  for all to authenticated using (true) with check (true);
create policy "read coaches"         on public.coaches        for select using (true);
create policy "manage own coach"     on public.coaches        for all to authenticated using (auth.uid() = id) with check (auth.uid() = id);

-- ---------- Live updates (so a second device refreshes on its own) ----------
-- Harmless if a table is already in the publication.
do $$
begin
  begin alter publication supabase_realtime add table public.levels;          exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.skills;          exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.swimmers;        exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.swimmer_skills;  exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.swimmer_notes;   exception when duplicate_object then null; end;
  begin alter publication supabase_realtime add table public.coaches;         exception when duplicate_object then null; end;
end $$;

-- ============================================================
--  Seed data: the swim levels and their skill checklists.
--  Pulled from winandswim.nl — EDIT FREELY later inside the app
--  (the "Levels & skills" screen), or tweak here before running.
--  This block only runs if there are no levels yet.
-- ============================================================
do $$
declare
  l_aqua bigint; l_beg bigint; l_int bigint; l_adv bigint;
begin
  if exists (select 1 from public.levels) then
    raise notice 'Levels already exist — skipping seed.';
    return;
  end if;

  insert into public.levels (name, sort_order) values ('Aquaphobia', 1)   returning id into l_aqua;
  insert into public.levels (name, sort_order) values ('Beginner', 2)     returning id into l_beg;
  insert into public.levels (name, sort_order) values ('Intermediate', 3) returning id into l_int;
  insert into public.levels (name, sort_order) values ('Advanced', 4)     returning id into l_adv;

  insert into public.skills (level_id, name, sort_order) values
    (l_aqua, 'Calm, controlled breathing in shallow water', 1),
    (l_aqua, 'Supported back float', 2),
    (l_aqua, 'Supported front float', 3),
    (l_aqua, 'Relaxed body position in the water', 4),
    (l_aqua, 'Wet-face tolerance / blowing bubbles', 5),
    (l_aqua, 'Nose & mouth submersion with breath timing', 6),
    (l_aqua, 'Controlled movement away from the wall', 7),
    (l_aqua, 'Stays calm when unable to stand', 8),

    (l_beg, 'Water comfort & confidence in the shallow end', 1),
    (l_beg, 'Floating on the front', 2),
    (l_beg, 'Floating on the back', 3),
    (l_beg, 'Rhythmic breathing in the water', 4),
    (l_beg, 'Basic breaststroke technique', 5),
    (l_beg, 'Basic front crawl technique', 6),
    (l_beg, 'Basic backstroke technique', 7),
    (l_beg, 'Swims short distances with control and rest points', 8),
    (l_beg, 'Swims 25 m comfortably', 9),

    (l_int, 'Swims 25 m nonstop with basic strokes', 1),
    (l_int, 'Stroke refinement — arm entry, body rotation, streamlined posture', 2),
    (l_int, 'Maintains form beyond 25 m / extends swim distance', 3),
    (l_int, 'Steady breathing & timing over multiple lengths', 4),
    (l_int, 'Efficient underwater push-offs and turns', 5),
    (l_int, 'Swims 100 m+ continuously', 6),

    (l_adv, 'Swims 100 m continuously', 1),
    (l_adv, 'Clean stroke at higher speed — body position, catch, breathing timing', 2),
    (l_adv, 'Fixes technique faults (dropped elbow, sinking legs, scissor kick)', 3),
    (l_adv, 'Smooth, relaxed, consistent freestyle breathing', 4),
    (l_adv, 'Holds form over longer distances / structured training sets', 5),
    (l_adv, 'Pacing & rhythm control', 6),
    (l_adv, 'Holds a higher pace with the same effort (25 m–400 m)', 7),
    (l_adv, 'Efficient power application (no over-muscling)', 8),
    (l_adv, 'Open-water skills — sighting, swimming straight', 9),
    (l_adv, 'Triathlon / interval training & race prep', 10);
end $$;
