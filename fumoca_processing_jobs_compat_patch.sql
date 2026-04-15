begin;

create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

-- processing_jobs: make current project compatible with the frontend + worker
create table if not exists public.processing_jobs (
  id uuid primary key default gen_random_uuid()
);

alter table public.processing_jobs
  add column if not exists splat_id uuid references public.splats(id) on delete cascade,
  add column if not exists user_id uuid references public.profiles(id) on delete cascade,
  add column if not exists owner_id uuid references public.profiles(id) on delete cascade,
  add column if not exists video_bucket text not null default 'splat-videos',
  add column if not exists video_path text,
  add column if not exists video_url text,
  add column if not exists source_video_path text,
  add column if not exists source_type text not null default 'upload',
  add column if not exists job_type text not null default 'gaussian_splat',
  add column if not exists status text not null default 'queued',
  add column if not exists stage text not null default 'queued',
  add column if not exists progress_percent integer not null default 0,
  add column if not exists kaggle_session_id text,
  add column if not exists log_output text,
  add column if not exists error_message text,
  add column if not exists queued_at timestamptz not null default now(),
  add column if not exists started_at timestamptz,
  add column if not exists completed_at timestamptz,
  add column if not exists updated_at timestamptz not null default now();

update public.processing_jobs
set
  owner_id = coalesce(owner_id, user_id),
  user_id = coalesce(user_id, owner_id),
  video_path = coalesce(video_path, source_video_path),
  source_video_path = coalesce(source_video_path, video_path),
  progress_percent = coalesce(progress_percent, 0),
  stage = coalesce(stage, 'queued'),
  status = coalesce(status, 'queued'),
  source_type = coalesce(source_type, 'upload'),
  job_type = coalesce(job_type, 'gaussian_splat'),
  updated_at = coalesce(updated_at, now()),
  queued_at = coalesce(queued_at, now());

alter table public.processing_jobs
  alter column progress_percent set default 0,
  alter column stage set default 'queued',
  alter column status set default 'queued',
  alter column source_type set default 'upload',
  alter column job_type set default 'gaussian_splat',
  alter column queued_at set default now(),
  alter column updated_at set default now();

alter table public.processing_jobs
  drop constraint if exists processing_jobs_status_check;
alter table public.processing_jobs
  add constraint processing_jobs_status_check
  check (status in ('queued','running','done','failed'));

alter table public.processing_jobs
  drop constraint if exists processing_jobs_stage_check;
alter table public.processing_jobs
  add constraint processing_jobs_stage_check
  check (stage in ('queued','downloading_video','extracting_frames','building_colmap_scene','training_gaussians','uploading_assets','done','failed'));

alter table public.processing_jobs
  drop constraint if exists processing_jobs_progress_percent_check;
alter table public.processing_jobs
  add constraint processing_jobs_progress_percent_check
  check (progress_percent between 0 and 100);

create index if not exists idx_processing_jobs_status_queued_at on public.processing_jobs(status, queued_at);
create index if not exists idx_processing_jobs_splat_id on public.processing_jobs(splat_id);
create index if not exists idx_processing_jobs_user_id on public.processing_jobs(user_id);
create index if not exists idx_processing_jobs_owner_id on public.processing_jobs(owner_id);

create or replace function public.processing_jobs_sync_compat_fields()
returns trigger
language plpgsql
as $$
begin
  new.user_id := coalesce(new.user_id, new.owner_id);
  new.owner_id := coalesce(new.owner_id, new.user_id);
  new.video_bucket := coalesce(new.video_bucket, 'splat-videos');
  new.video_path := coalesce(new.video_path, new.source_video_path);
  new.source_video_path := coalesce(new.source_video_path, new.video_path);
  new.source_type := coalesce(new.source_type, 'upload');
  new.job_type := coalesce(new.job_type, 'gaussian_splat');
  new.stage := coalesce(new.stage, 'queued');
  new.status := coalesce(new.status, 'queued');
  new.progress_percent := coalesce(new.progress_percent, 0);
  new.updated_at := now();
  if new.status = 'running' and new.started_at is null then
    new.started_at := now();
  end if;
  if new.status in ('done','failed') and new.completed_at is null then
    new.completed_at := now();
  end if;
  return new;
end;
$$;

drop trigger if exists trg_processing_jobs_sync_compat_fields on public.processing_jobs;
create trigger trg_processing_jobs_sync_compat_fields
before insert or update on public.processing_jobs
for each row execute function public.processing_jobs_sync_compat_fields();

alter table public.processing_jobs enable row level security;

drop policy if exists "Users view own jobs" on public.processing_jobs;
drop policy if exists "Users insert jobs" on public.processing_jobs;
drop policy if exists "Users update own jobs" on public.processing_jobs;

create policy "Users view own jobs"
on public.processing_jobs
for select
using (auth.uid() = coalesce(user_id, owner_id));

create policy "Users insert jobs"
on public.processing_jobs
for insert
with check (auth.uid() = coalesce(user_id, owner_id));

create policy "Users update own jobs"
on public.processing_jobs
for update
using (auth.uid() = coalesce(user_id, owner_id))
with check (auth.uid() = coalesce(user_id, owner_id));

create or replace function public.claim_next_job()
returns table (
  id uuid,
  splat_id uuid,
  user_id uuid,
  video_bucket text,
  video_path text,
  status text,
  stage text,
  progress_percent integer,
  queued_at timestamptz
)
language plpgsql
security definer
as $$
declare
  v_job public.processing_jobs;
begin
  select *
  into v_job
  from public.processing_jobs
  where status = 'queued'
  order by queued_at asc
  limit 1
  for update skip locked;

  if not found then
    return;
  end if;

  update public.processing_jobs
  set status = 'running',
      stage = case when stage = 'queued' then 'downloading_video' else stage end,
      started_at = coalesce(started_at, now()),
      updated_at = now()
  where public.processing_jobs.id = v_job.id;

  return query
  select j.id,
         j.splat_id,
         coalesce(j.user_id, j.owner_id) as user_id,
         j.video_bucket,
         coalesce(j.video_path, j.source_video_path) as video_path,
         j.status,
         j.stage,
         j.progress_percent,
         j.queued_at
  from public.processing_jobs j
  where j.id = v_job.id;
end;
$$;

grant execute on function public.claim_next_job() to authenticated, service_role;

commit;
