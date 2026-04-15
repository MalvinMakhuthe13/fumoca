begin;

alter table if exists public.splats
  add column if not exists metadata jsonb not null default '{}'::jsonb;

comment on column public.splats.metadata is
'FUMOCA runtime metadata including hotspots, variants, processing_requests, motion_states, tracking, and advanced queue payloads.';

commit;
