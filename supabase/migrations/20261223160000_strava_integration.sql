-- One row per user's Strava connection. Tokens are only readable by the edge functions.
create table public.strava_connections (
  user_id text primary key references public.users(id) on delete cascade,
  strava_athlete_id bigint not null unique,
  access_token text not null,
  refresh_token text not null,
  token_expires_at timestamptz not null,
  connected_at timestamptz not null default now(),
  revoked_at timestamptz null
);

-- Activities that passed at least one munro
create table public.strava_activities (
  id bigint primary key,             -- Strava's activity id
  user_id text not null references public.users(id) on delete cascade,
  activity_type text not null,
  name text not null,
  start_date timestamptz not null,
  duration_s numeric not null,
  distance_m numeric null,
  elevation_gain_m numeric null
);

-- The review queue
create table public.munro_matches (
  id uuid primary key default gen_random_uuid(),
  user_id text not null references public.users(id) on delete cascade,
  munro_id int not null references public.munros(id),
  strava_activity_id bigint not null references public.strava_activities(id) on delete cascade,
  status text not null default 'pending', -- pending | confirmed | rejected
  detected_at timestamptz not null default now(),
  unique (user_id, munro_id, strava_activity_id)
);

-- Tunable matching thresholds, edited directly in Supabase
create table public.strava_matching_config (
  id int primary key default 1,
  radius_m numeric not null default 1000,
  elev_high_threshold_m numeric not null default 850,
  bounding_box jsonb not null default '{"sw_lng": -10, "sw_lat": 53, "ne_lng": 0, "ne_lat": 62}',
  candidate_types text[] not null default array['Hike','Walk','TrailRun','Run','BackcountrySki','AlpineSki'],
  constraint single_row check (id = 1)
);
insert into public.strava_matching_config default values;

-- Queued Strava webhook events
create table public.jobs (
  id uuid primary key default gen_random_uuid(),
  payload jsonb not null,
  status text not null default 'queued', -- queued | running | done | failed
  created_at timestamptz not null default now()
);

alter table public.strava_connections enable row level security;
alter table public.strava_activities enable row level security;
alter table public.munro_matches enable row level security;
alter table public.strava_matching_config enable row level security;
alter table public.jobs enable row level security;

create policy "Read own connection" on public.strava_connections
  for select to authenticated using (user_id = (select auth.jwt() ->> 'sub'));
create policy "Read own activities" on public.strava_activities
  for select to authenticated using (user_id = (select auth.jwt() ->> 'sub'));
create policy "Read own matches" on public.munro_matches
  for select to authenticated using (user_id = (select auth.jwt() ->> 'sub'));
create policy "Review own matches" on public.munro_matches
  for update to authenticated
  using (user_id = (select auth.jwt() ->> 'sub'))
  with check (user_id = (select auth.jwt() ->> 'sub'));
create policy "Read matching config" on public.strava_matching_config
  for select to authenticated using (true);

revoke all on public.strava_connections, public.strava_activities, public.munro_matches,
  public.strava_matching_config, public.jobs from anon, authenticated;
grant select (user_id, connected_at, revoked_at) on public.strava_connections to authenticated;
grant select on public.strava_activities, public.munro_matches, public.strava_matching_config to authenticated;
grant update (status) on public.munro_matches to authenticated;
grant select, insert, update, delete on public.strava_connections, public.strava_activities,
  public.munro_matches, public.strava_matching_config, public.jobs to service_role;

-- Process queued events every minute. Uses the same per-environment vault secrets as
-- 20260715120000_report_and_feedback_email_triggers.sql.
create extension if not exists pg_cron;
create extension if not exists pg_net;

select cron.schedule(
  'strava_job_processor',
  '* * * * *',
  $$
  select net.http_post(
    url := (select decrypted_secret from vault.decrypted_secrets where name = 'edge_function_base_url')
      || '/functions/v1/strava-job-processor',
    headers := jsonb_build_object(
      'Content-Type', 'application/json',
      'Authorization', 'Bearer '
        || (select decrypted_secret from vault.decrypted_secrets where name = 'edge_function_invoke_key')
    ),
    timeout_milliseconds := 60000
  )
  where exists (select 1 from public.jobs where status = 'queued');
  $$
);
