-- FUMOCA variants + mesh-assisted cleanup pipeline patch
-- Run after supabase_schema.sql

create table if not exists public.splat_variants (
  id uuid primary key default uuid_generate_v4(),
  parent_splat_id uuid not null references public.splats(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  variant_kind text not null default 'variant' check (variant_kind in ('variant','mesh_cleanup','print_export')),
  status text not null default 'pending' check (status in ('pending','queued','processing','done','failed')),
  source_splat_url text,
  variant_splat_url text,
  mesh_url text,
  print_file_url text,
  cleanup_recipe jsonb not null default '{}'::jsonb,
  error_message text,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.splat_variants enable row level security;

drop policy if exists "Users view own variants" on public.splat_variants;
create policy "Users view own variants" on public.splat_variants
for select using (auth.uid() = user_id);

drop policy if exists "Users insert own variants" on public.splat_variants;
create policy "Users insert own variants" on public.splat_variants
for insert with check (auth.uid() = user_id);

drop policy if exists "Users update own variants" on public.splat_variants;
create policy "Users update own variants" on public.splat_variants
for update using (auth.uid() = user_id) with check (auth.uid() = user_id);

create index if not exists idx_splat_variants_parent on public.splat_variants(parent_splat_id, created_at desc);
create index if not exists idx_splat_variants_user on public.splat_variants(user_id, created_at desc);
create index if not exists idx_splat_variants_kind_status on public.splat_variants(variant_kind, status);

drop trigger if exists trg_splat_variants_touch on public.splat_variants;
create trigger trg_splat_variants_touch
before update on public.splat_variants
for each row execute function public.touch_updated_at();
