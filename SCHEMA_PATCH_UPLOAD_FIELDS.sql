begin;

alter table public.splats
  add column if not exists is_for_sale boolean not null default false,
  add column if not exists price numeric,
  add column if not exists enable_print_orders boolean not null default false,
  add column if not exists source_video_path text,
  add column if not exists source_video_url text,
  add column if not exists visibility text default 'public',
  add column if not exists tags text[] not null default '{}',
  add column if not exists category text,
  add column if not exists processing_stage text,
  add column if not exists processing_progress integer not null default 0,
  add column if not exists processing_started_at timestamptz,
  add column if not exists processing_completed_at timestamptz,
  add column if not exists processing_error text,
  add column if not exists splat_url text,
  add column if not exists thumbnail_url text,
  add column if not exists updated_at timestamptz default now(),
  add column if not exists created_at timestamptz default now();

alter table public.splats
  alter column is_for_sale set default false,
  alter column enable_print_orders set default false,
  alter column processing_progress set default 0,
  alter column visibility set default 'public';

update public.splats
set
  is_for_sale = coalesce(is_for_sale, false),
  enable_print_orders = coalesce(enable_print_orders, false),
  processing_progress = coalesce(processing_progress, 0),
  visibility = coalesce(visibility, 'public'),
  tags = coalesce(tags, '{}'),
  updated_at = coalesce(updated_at, now()),
  created_at = coalesce(created_at, now())
where
  is_for_sale is null
  or enable_print_orders is null
  or processing_progress is null
  or visibility is null
  or tags is null
  or updated_at is null
  or created_at is null;

commit;
