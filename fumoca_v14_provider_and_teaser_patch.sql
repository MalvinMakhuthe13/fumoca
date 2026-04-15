begin;

alter table public.splats
  add column if not exists source_type text default 'fumoca',
  add column if not exists provider_name text,
  add column if not exists external_splat_url text,
  add column if not exists provider_splat_url text,
  add column if not exists preview_video_url text,
  add column if not exists teaser_video_url text,
  add column if not exists poster_url text,
  add column if not exists preview_image_url text,
  add column if not exists video_bucket text,
  add column if not exists video_path text;

update public.splats
set
  source_type = coalesce(source_type, case when coalesce(external_splat_url, provider_splat_url) is not null then 'external' else 'fumoca' end),
  provider_name = coalesce(provider_name, case when coalesce(external_splat_url, provider_splat_url) is not null then 'External provider' else 'FUMOCA' end),
  external_splat_url = coalesce(external_splat_url, provider_splat_url),
  provider_splat_url = coalesce(provider_splat_url, external_splat_url),
  preview_video_url = coalesce(preview_video_url, teaser_video_url),
  teaser_video_url = coalesce(teaser_video_url, preview_video_url),
  poster_url = coalesce(poster_url, thumbnail_url),
  preview_image_url = coalesce(preview_image_url, thumbnail_url)
where true;

commit;
