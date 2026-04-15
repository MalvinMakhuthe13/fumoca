-- FUMOCA pipeline full reliability patch
-- Run this in the same Supabase project as the frontend.

alter table if exists public.processing_jobs
  add column if not exists owner_id uuid,
  add column if not exists source_video_path text,
  add column if not exists retry_count integer not null default 0,
  add column if not exists result_message text,
  add column if not exists metadata jsonb not null default '{}'::jsonb;

update public.processing_jobs
set owner_id = coalesce(owner_id, user_id),
    source_video_path = coalesce(source_video_path, video_path),
    retry_count = coalesce(retry_count, 0),
    metadata = coalesce(metadata, '{}'::jsonb)
where true;

alter table if exists public.splats
  add column if not exists source_video_url text,
  add column if not exists preview_video_url text;

create index if not exists idx_processing_jobs_status_queue on public.processing_jobs(status, queued_at);
create index if not exists idx_processing_jobs_owner_id on public.processing_jobs(owner_id);
