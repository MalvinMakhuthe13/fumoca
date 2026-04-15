-- FUMOCA full-force schema repair
create extension if not exists "uuid-ossp";
create extension if not exists "pgcrypto";

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  first_name text,
  last_name text,
  bio text,
  avatar_url text,
  account_type text default 'creator' check (account_type in ('creator','brand')),
  creator_type text,
  brand_name text,
  website text,
  follower_count int default 0,
  following_count int default 0,
  splat_count int default 0,
  verified boolean default false,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table if exists public.profiles add column if not exists first_name text;
alter table if exists public.profiles add column if not exists last_name text;
alter table if exists public.profiles add column if not exists bio text;
alter table if exists public.profiles add column if not exists avatar_url text;
alter table if exists public.profiles add column if not exists account_type text default 'creator';
alter table if exists public.profiles add column if not exists creator_type text;
alter table if exists public.profiles add column if not exists brand_name text;
alter table if exists public.profiles add column if not exists website text;
alter table if exists public.profiles add column if not exists follower_count int default 0;
alter table if exists public.profiles add column if not exists following_count int default 0;
alter table if exists public.profiles add column if not exists splat_count int default 0;
alter table if exists public.profiles add column if not exists verified boolean default false;
alter table if exists public.profiles add column if not exists created_at timestamptz default now();
alter table if exists public.profiles add column if not exists updated_at timestamptz default now();

create table if not exists public.splats (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid references public.profiles(id) on delete cascade not null,
  title text not null,
  description text,
  category text,
  tags text[] default '{}',
  visibility text default 'public',
  video_url text,
  video_filename text,
  splat_url text,
  thumbnail_url text,
  status text default 'queued',
  processing_started_at timestamptz,
  processing_completed_at timestamptz,
  processing_error text,
  monetize_sale boolean default false,
  price_zar numeric(10,2),
  monetize_print boolean default false,
  like_count int default 0,
  view_count int default 0,
  comment_count int default 0,
  created_at timestamptz default now(),
  updated_at timestamptz default now()
);

alter table if exists public.splats add column if not exists description text;
alter table if exists public.splats add column if not exists category text;
alter table if exists public.splats add column if not exists tags text[] default '{}';
alter table if exists public.splats add column if not exists visibility text default 'public';
alter table if exists public.splats add column if not exists video_url text;
alter table if exists public.splats add column if not exists video_filename text;
alter table if exists public.splats add column if not exists splat_url text;
alter table if exists public.splats add column if not exists thumbnail_url text;
alter table if exists public.splats add column if not exists status text default 'queued';
alter table if exists public.splats add column if not exists processing_started_at timestamptz;
alter table if exists public.splats add column if not exists processing_completed_at timestamptz;
alter table if exists public.splats add column if not exists processing_error text;
alter table if exists public.splats add column if not exists monetize_sale boolean default false;
alter table if exists public.splats add column if not exists price_zar numeric(10,2);
alter table if exists public.splats add column if not exists monetize_print boolean default false;
alter table if exists public.splats add column if not exists like_count int default 0;
alter table if exists public.splats add column if not exists view_count int default 0;
alter table if exists public.splats add column if not exists comment_count int default 0;
alter table if exists public.splats add column if not exists created_at timestamptz default now();
alter table if exists public.splats add column if not exists updated_at timestamptz default now();

create table if not exists public.processing_jobs (
  id uuid primary key default gen_random_uuid(),
  splat_id uuid references public.splats(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete cascade,
  video_url text not null,
  status text default 'queued' check (status in ('queued','running','done','failed')),
  kaggle_session_id text,
  log_output text,
  error_message text,
  queued_at timestamptz default now(),
  started_at timestamptz,
  completed_at timestamptz
);

alter table if exists public.processing_jobs add column if not exists kaggle_session_id text;
alter table if exists public.processing_jobs add column if not exists log_output text;
alter table if exists public.processing_jobs add column if not exists error_message text;
alter table if exists public.processing_jobs add column if not exists queued_at timestamptz default now();
alter table if exists public.processing_jobs add column if not exists started_at timestamptz;
alter table if exists public.processing_jobs add column if not exists completed_at timestamptz;

alter table public.profiles enable row level security;
alter table public.splats enable row level security;
alter table public.processing_jobs enable row level security;

drop policy if exists "Public profiles viewable" on public.profiles;
drop policy if exists "Users update own profile" on public.profiles;
drop policy if exists "Users insert own profile" on public.profiles;
create policy "Public profiles viewable" on public.profiles for select using (true);
create policy "Users update own profile" on public.profiles for update using (auth.uid() = id);
create policy "Users insert own profile" on public.profiles for insert with check (auth.uid() = id);

drop policy if exists "Public splats viewable" on public.splats;
drop policy if exists "Owners manage splats" on public.splats;
create policy "Public splats viewable" on public.splats for select using (visibility = 'public' or auth.uid() = user_id);
create policy "Owners manage splats" on public.splats for all using (auth.uid() = user_id);

drop policy if exists "Users view own jobs" on public.processing_jobs;
drop policy if exists "Users insert jobs" on public.processing_jobs;
create policy "Users view own jobs" on public.processing_jobs for select using (auth.uid() = user_id);
create policy "Users insert jobs" on public.processing_jobs for insert with check (auth.uid() = user_id);

create or replace function public.update_splat_count()
returns trigger as $$
begin
  if TG_OP = 'INSERT' then
    update public.profiles set splat_count = coalesce(splat_count,0) + 1 where id = NEW.user_id;
  elsif TG_OP = 'DELETE' then
    update public.profiles set splat_count = greatest(0, coalesce(splat_count,0) - 1) where id = OLD.user_id;
  end if;
  return null;
end;
$$ language plpgsql security definer;

drop trigger if exists on_splat_change on public.splats;
create trigger on_splat_change after insert or delete on public.splats
for each row execute function public.update_splat_count();

create or replace function public.handle_new_user()
returns trigger as $$
begin
  insert into public.profiles (id, username, first_name, last_name, account_type)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'username', split_part(new.email,'@',1)),
    coalesce(new.raw_user_meta_data->>'first_name', ''),
    coalesce(new.raw_user_meta_data->>'last_name', ''),
    coalesce(new.raw_user_meta_data->>'account_type', 'creator')
  )
  on conflict (id) do nothing;
  return new;
end;
$$ language plpgsql security definer;

drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute function public.handle_new_user();
