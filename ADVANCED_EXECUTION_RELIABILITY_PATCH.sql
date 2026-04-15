begin;

alter table public.processing_jobs
  drop constraint if exists processing_jobs_status_check;
alter table public.processing_jobs
  add constraint processing_jobs_status_check
  check (status in ('queued','running','done','failed','dispatched'));

alter table public.processing_jobs
  drop constraint if exists processing_jobs_stage_check;
alter table public.processing_jobs
  add constraint processing_jobs_stage_check
  check (stage in (
    'queued','dispatching','processing_job_created',
    'downloading_video','extracting_frames','building_colmap_scene',
    'training_gaussians','uploading_assets','done','failed'
  ));

commit;
