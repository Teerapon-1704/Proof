-- Proof. initial database schema
-- Region: ap-southeast-1 (Singapore)

-- Extensions (pgcrypto is available in extensions schema on Supabase)
create schema if not exists private;
revoke all on schema private from public, anon, authenticated;

-- Enums
create type public.life_area as enum ('health', 'mind', 'career', 'social', 'finance');
create type public.proof_type as enum ('self', 'photo', 'ai_photo', 'location', 'combo', 'timer', 'reflection');
create type public.proof_tier as enum ('self', 'verified', 'ai_verified', 'gold');
create type public.instance_status as enum ('pending', 'done');

-- 1. Profiles
create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text,
  locale text not null default 'en' check (locale in ('en', 'th')),
  timezone text not null default 'Asia/Bangkok',
  total_xp integer not null default 0 check (total_xp >= 0),
  level integer not null default 1 check (level >= 1),
  discipline_score integer not null default 0 check (discipline_score between 0 and 100),
  current_streak integer not null default 0 check (current_streak >= 0),
  best_streak integer not null default 0 check (best_streak >= 0),
  last_proven_date date,
  streak_freezes integer not null default 1 check (streak_freezes >= 0),
  onboarded boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

revoke all on public.profiles from anon, authenticated;
grant select on public.profiles to authenticated;
grant update (display_name, locale, timezone, onboarded) on public.profiles to authenticated;

create policy "profiles_select_own"
  on public.profiles for select
  to authenticated
  using ((select auth.uid()) = id);

create policy "profiles_update_own"
  on public.profiles for update
  to authenticated
  using ((select auth.uid()) = id)
  with check ((select auth.uid()) = id);

-- Updated_at trigger helper
create or replace function private.set_updated_at()
returns trigger
language plpgsql
security invoker
set search_path = ''
as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_set_updated_at
  before update on public.profiles
  for each row execute function private.set_updated_at();

-- Auto-create profile on auth.users signup
create or replace function private.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
  insert into public.profiles (id)
  values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;

revoke all on function private.handle_new_user() from public, anon, authenticated;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function private.handle_new_user();

-- 2. Places (saved GPS geofences)
create table public.places (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 1 and 80),
  lat double precision not null check (lat between -90 and 90),
  lng double precision not null check (lng between -180 and 180),
  radius_m integer not null default 150 check (radius_m between 50 and 1000),
  created_at timestamptz not null default now()
);

create index places_user_id_idx on public.places (user_id);

alter table public.places enable row level security;

revoke all on public.places from anon, authenticated;
grant select, insert, update, delete on public.places to authenticated;

create policy "places_select_own"
  on public.places for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "places_insert_own"
  on public.places for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "places_update_own"
  on public.places for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "places_delete_own"
  on public.places for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- 3. Goals
create table public.goals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  title text not null check (char_length(btrim(title)) between 1 and 120),
  life_area public.life_area not null,
  target_date date,
  target_count integer check (target_count is null or target_count > 0),
  archived boolean not null default false,
  created_at timestamptz not null default now()
);

create index goals_user_id_idx on public.goals (user_id);

alter table public.goals enable row level security;

revoke all on public.goals from anon, authenticated;
grant select, insert, update, delete on public.goals to authenticated;

create policy "goals_select_own"
  on public.goals for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "goals_insert_own"
  on public.goals for insert
  to authenticated
  with check ((select auth.uid()) = user_id);

create policy "goals_update_own"
  on public.goals for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check ((select auth.uid()) = user_id);

create policy "goals_delete_own"
  on public.goals for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- 4. Task templates
create table public.task_templates (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  goal_id uuid references public.goals (id) on delete set null,
  title text not null check (char_length(btrim(title)) between 1 and 120),
  notes text check (notes is null or char_length(notes) <= 500),
  life_area public.life_area not null,
  proof_type public.proof_type not null,
  place_id uuid references public.places (id) on delete restrict,
  repeat_days smallint[] not null default '{}',
  one_off_date date,
  time_of_day time,
  focus_minutes integer,
  min_chars integer,
  archived boolean not null default false,
  created_at timestamptz not null default now(),
  constraint task_schedule_required check (cardinality(repeat_days) > 0 or one_off_date is not null),
  constraint task_repeat_days_valid check (repeat_days <@ array[1,2,3,4,5,6,7]::smallint[]),
  constraint task_place_required check (proof_type not in ('location', 'combo') or place_id is not null),
  constraint task_focus_minutes_required check (proof_type <> 'timer' or (focus_minutes is not null and focus_minutes > 0 and focus_minutes <= 240)),
  constraint task_min_chars_required check (proof_type <> 'reflection' or (min_chars is not null and min_chars > 0 and min_chars <= 5000))
);

create index task_templates_user_id_idx on public.task_templates (user_id);
create index task_templates_goal_id_idx on public.task_templates (goal_id);
create index task_templates_place_id_idx on public.task_templates (place_id);

alter table public.task_templates enable row level security;

revoke all on public.task_templates from anon, authenticated;
grant select, insert, update, delete on public.task_templates to authenticated;

create policy "task_templates_select_own"
  on public.task_templates for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "task_templates_insert_own"
  on public.task_templates for insert
  to authenticated
  with check (
    (select auth.uid()) = user_id
    and (
      goal_id is null
      or exists (
        select 1 from public.goals g
        where g.id = goal_id and g.user_id = (select auth.uid())
      )
    )
    and (
      place_id is null
      or exists (
        select 1 from public.places p
        where p.id = place_id and p.user_id = (select auth.uid())
      )
    )
  );

create policy "task_templates_update_own"
  on public.task_templates for update
  to authenticated
  using ((select auth.uid()) = user_id)
  with check (
    (select auth.uid()) = user_id
    and (
      goal_id is null
      or exists (
        select 1 from public.goals g
        where g.id = goal_id and g.user_id = (select auth.uid())
      )
    )
    and (
      place_id is null
      or exists (
        select 1 from public.places p
        where p.id = place_id and p.user_id = (select auth.uid())
      )
    )
  );

create policy "task_templates_delete_own"
  on public.task_templates for delete
  to authenticated
  using ((select auth.uid()) = user_id);

-- 5. Task instances (one per template per day)
create table public.task_instances (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  template_id uuid not null references public.task_templates (id) on delete cascade,
  due_date date not null,
  status public.instance_status not null default 'pending',
  completed_at timestamptz,
  created_at timestamptz not null default now(),
  constraint task_instances_unique_day unique (template_id, due_date)
);

create index task_instances_user_date_idx on public.task_instances (user_id, due_date);
create index task_instances_template_id_idx on public.task_instances (template_id);

alter table public.task_instances enable row level security;

revoke all on public.task_instances from anon, authenticated;
grant select on public.task_instances to authenticated;
grant insert (user_id, template_id, due_date) on public.task_instances to authenticated;

create policy "task_instances_select_own"
  on public.task_instances for select
  to authenticated
  using ((select auth.uid()) = user_id);

create policy "task_instances_insert_own"
  on public.task_instances for insert
  to authenticated
  with check (
    (select auth.uid()) = user_id
    and exists (
      select 1 from public.task_templates t
      where t.id = template_id and t.user_id = (select auth.uid())
    )
  );

-- 6. Proofs (write-only by service role / Edge Function)
create table public.proofs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references auth.users (id) on delete cascade,
  instance_id uuid not null references public.task_instances (id) on delete cascade,
  type public.proof_type not null,
  photo_path text,
  photo_sha256 text,
  ai_verdict text check (ai_verdict is null or ai_verdict in ('pass', 'unsure', 'fail')),
  ai_confidence real,
  ai_reason text,
  lat double precision,
  lng double precision,
  distance_m real,
  gps_accuracy_m real,
  focus_minutes integer,
  reflection text,
  tier public.proof_tier not null,
  xp_awarded integer not null check (xp_awarded >= 0),
  created_at timestamptz not null default now()
);

create index proofs_user_created_idx on public.proofs (user_id, created_at desc);
create index proofs_user_sha256_idx on public.proofs (user_id, photo_sha256) where photo_sha256 is not null;
create index proofs_instance_id_idx on public.proofs (instance_id);

alter table public.proofs enable row level security;

revoke all on public.proofs from anon, authenticated;
grant select on public.proofs to authenticated;

create policy "proofs_select_own"
  on public.proofs for select
  to authenticated
  using ((select auth.uid()) = user_id);

-- 7. Functions
-- Caller's local date with 3 AM grace period
create or replace function public.user_local_date()
returns date
language sql
stable
security invoker
set search_path = ''
as $$
  select ((now() at time zone p.timezone) - interval '3 hours')::date
  from public.profiles p
  where p.id = (select auth.uid());
$$;

revoke all on function public.user_local_date() from public, anon;
grant execute on function public.user_local_date() to authenticated;

-- Ensure instances exist for caller's non-archived templates on p_date
create or replace function public.ensure_instances(p_date date)
returns void
language sql
security invoker
set search_path = ''
as $$
  insert into public.task_instances (user_id, template_id, due_date)
  select t.user_id, t.id, p_date
  from public.task_templates t
  where t.user_id = (select auth.uid())
    and t.archived = false
    and (
      t.one_off_date = p_date
      or extract(isodow from p_date)::smallint = any (t.repeat_days)
    )
  on conflict (template_id, due_date) do nothing;
$$;

revoke all on function public.ensure_instances(date) from public, anon;
grant execute on function public.ensure_instances(date) to authenticated;

-- Atomic server-side proof application (service_role ONLY)
create or replace function public.apply_proof(
  p_user uuid,
  p_instance uuid,
  p_proof jsonb,
  p_tier public.proof_tier,
  p_xp integer
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_instance public.task_instances%rowtype;
  v_profile public.profiles%rowtype;
  v_proof_id uuid;
  v_local_date date;
  v_new_xp integer;
  v_new_level integer;
  v_new_streak integer;
  v_new_best integer;
  v_new_last_date date;
  v_new_freezes integer;
  v_due_count integer;
  v_done_count integer;
  v_avg_q double precision;
  v_discipline integer;
begin
  -- Lock instance and verify ownership + pending status
  select * into v_instance
  from public.task_instances
  where id = p_instance
    and user_id = p_user
  for update;

  if not found then
    raise exception 'Instance not found for user' using errcode = 'P0002';
  end if;

  if v_instance.status <> 'pending' then
    raise exception 'Instance already completed' using errcode = '22023';
  end if;

  -- Lock profile
  select * into v_profile
  from public.profiles
  where id = p_user
  for update;

  if not found then
    raise exception 'Profile not found' using errcode = 'P0002';
  end if;

  -- Insert proof record
  insert into public.proofs (
    user_id,
    instance_id,
    type,
    photo_path,
    photo_sha256,
    ai_verdict,
    ai_confidence,
    ai_reason,
    lat,
    lng,
    distance_m,
    gps_accuracy_m,
    focus_minutes,
    reflection,
    tier,
    xp_awarded
  )
  values (
    p_user,
    p_instance,
    (p_proof ->> 'type')::public.proof_type,
    nullif(p_proof ->> 'photo_path', ''),
    nullif(p_proof ->> 'photo_sha256', ''),
    nullif(p_proof ->> 'ai_verdict', ''),
    nullif(p_proof ->> 'ai_confidence', '')::real,
    nullif(p_proof ->> 'ai_reason', ''),
    nullif(p_proof ->> 'lat', '')::double precision,
    nullif(p_proof ->> 'lng', '')::double precision,
    nullif(p_proof ->> 'distance_m', '')::real,
    nullif(p_proof ->> 'gps_accuracy_m', '')::real,
    nullif(p_proof ->> 'focus_minutes', '')::integer,
    nullif(p_proof ->> 'reflection', ''),
    p_tier,
    p_xp
  )
  returning id into v_proof_id;

  -- Mark instance done
  update public.task_instances
  set status = 'done',
      completed_at = now()
  where id = p_instance;

  -- Local date with 3 AM grace
  v_local_date := ((now() at time zone v_profile.timezone) - interval '3 hours')::date;

  -- XP & Level
  v_new_xp := v_profile.total_xp + p_xp;
  v_new_level := floor(sqrt(v_new_xp / 50.0))::integer + 1;

  -- Streak (only grows from proven tasks, tier <> 'self')
  v_new_streak := v_profile.current_streak;
  v_new_best := v_profile.best_streak;
  v_new_last_date := v_profile.last_proven_date;
  v_new_freezes := v_profile.streak_freezes;

  if p_tier <> 'self' then
    if v_profile.last_proven_date = v_local_date then
      -- Already counted today
      null;
    elsif v_profile.last_proven_date = (v_local_date - 1) then
      v_new_streak := v_profile.current_streak + 1;
    elsif v_profile.last_proven_date = (v_local_date - 2) and v_profile.streak_freezes > 0 then
      v_new_freezes := v_profile.streak_freezes - 1;
      v_new_streak := v_profile.current_streak + 1;
    else
      v_new_streak := 1;
    end if;
    v_new_best := greatest(v_new_best, v_new_streak);
    v_new_last_date := v_local_date;
  end if;

  -- Discipline score: 30-day window [d-29, d-1] plus today's completed tasks
  with window_instances as (
    select ti.id, ti.status
    from public.task_instances ti
    where ti.user_id = p_user
      and (
        (ti.due_date between (v_local_date - 29) and (v_local_date - 1))
        or (ti.due_date = v_local_date and ti.status = 'done')
      )
  ),
  done_with_tier as (
    select
      case pr.tier
        when 'self' then 0.0
        when 'verified' then 0.5
        when 'ai_verified' then 0.8
        when 'gold' then 1.0
      end as weight
    from window_instances wi
    join lateral (
      select p2.tier
      from public.proofs p2
      where p2.instance_id = wi.id
      order by p2.created_at desc
      limit 1
    ) pr on true
    where wi.status = 'done'
  )
  select
    (select count(*) from window_instances),
    (select count(*) from window_instances where status = 'done'),
    coalesce((select avg(weight) from done_with_tier), 0.0)
  into v_due_count, v_done_count, v_avg_q;

  if v_due_count = 0 then
    v_discipline := 0;
  else
    v_discipline := least(
      100,
      greatest(
        0,
        round(100.0 * (v_done_count::double precision / v_due_count::double precision) * (0.6 + 0.4 * v_avg_q))::integer
      )
    );
  end if;

  -- Update profile
  update public.profiles
  set total_xp = v_new_xp,
      level = v_new_level,
      discipline_score = v_discipline,
      current_streak = v_new_streak,
      best_streak = v_new_best,
      last_proven_date = v_new_last_date,
      streak_freezes = v_new_freezes
  where id = p_user
  returning * into v_profile;

  return jsonb_build_object(
    'proof_id', v_proof_id,
    'profile', jsonb_build_object(
      'id', v_profile.id,
      'display_name', v_profile.display_name,
      'locale', v_profile.locale,
      'timezone', v_profile.timezone,
      'total_xp', v_profile.total_xp,
      'level', v_profile.level,
      'discipline_score', v_profile.discipline_score,
      'current_streak', v_profile.current_streak,
      'best_streak', v_profile.best_streak,
      'last_proven_date', v_profile.last_proven_date,
      'streak_freezes', v_profile.streak_freezes,
      'onboarded', v_profile.onboarded
    )
  );
end;
$$;

revoke all on function public.apply_proof(uuid, uuid, jsonb, public.proof_tier, integer) from public, anon, authenticated;
grant execute on function public.apply_proof(uuid, uuid, jsonb, public.proof_tier, integer) to service_role;

-- 8. Private Storage Bucket for Proof Photos
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('proofs', 'proofs', false, 2097152, array['image/jpeg'])
on conflict (id) do update
set public = false,
    file_size_limit = 2097152,
    allowed_mime_types = array['image/jpeg'];

create policy "proofs_storage_insert_own"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'proofs'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "proofs_storage_select_own"
  on storage.objects for select
  to authenticated
  using (
    bucket_id = 'proofs'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "proofs_storage_delete_own"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'proofs'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
