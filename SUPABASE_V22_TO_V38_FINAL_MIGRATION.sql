
-- FUMOCA v22 -> v38 final migration
-- Run after the base v22 schema files if your project is older.

begin;

create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

alter table public.splats
  add column if not exists metadata jsonb not null default '{}'::jsonb,
  add column if not exists preview_video_url text,
  add column if not exists teaser_video_url text;

alter table public.processing_jobs
  add column if not exists output_url text,
  add column if not exists thumbnail_url text,
  add column if not exists result_message text,
  add column if not exists metadata jsonb not null default '{}'::jsonb,
  add column if not exists preview_video_url text,
  add column if not exists updated_at timestamptz default now();

update public.processing_jobs
set metadata = coalesce(metadata, '{}'::jsonb)
where metadata is null;

update public.splats
set metadata = coalesce(metadata, '{}'::jsonb)
where metadata is null;

create table if not exists public.splat_variants (
  id uuid primary key default gen_random_uuid(),
  parent_splat_id uuid references public.splats(id) on delete cascade,
  owner_id uuid references public.profiles(id) on delete cascade,
  name text not null default 'Variant',
  source text not null default 'manual',
  splat_url text,
  thumbnail_url text,
  cleanup_recipe jsonb not null default '{}'::jsonb,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

commit;
