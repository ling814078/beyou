-- BeYou event + announcement CMS
-- Run this in Supabase SQL Editor after creating your Supabase project.
-- 1) Enable Email/Password auth and create your own admin user in Authentication > Users.
-- 2) Copy that user's UUID, replace YOUR_AUTH_USER_UUID below, and run this SQL.
-- Do not expose the service_role key in GitHub Pages.

create extension if not exists pgcrypto;

create table if not exists public.site_admins (
  user_id uuid primary key references auth.users(id) on delete cascade,
  created_at timestamptz not null default now()
);

create table if not exists public.events (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  category text not null default '生活小聚',
  description text not null default '',
  start_at timestamptz not null,
  end_at timestamptz,
  venue text,
  address text,
  fee text,
  registration_deadline date,
  capacity integer check (capacity is null or capacity > 0),
  registration_url text,
  host text,
  status text not null default 'draft' check (status in ('draft','published','closed','archived')),
  pinned boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.announcements (
  id uuid primary key default gen_random_uuid(),
  title text not null,
  content text not null,
  category text not null default '最新消息',
  event_id uuid references public.events(id) on delete set null,
  status text not null default 'draft' check (status in ('draft','published','archived')),
  pinned boolean not null default false,
  published_at timestamptz,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create or replace function public.is_beyou_admin()
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (select 1 from public.site_admins where user_id = auth.uid());
$$;

alter table public.site_admins enable row level security;
alter table public.events enable row level security;
alter table public.announcements enable row level security;

drop policy if exists "admin can read own admin record" on public.site_admins;
create policy "admin can read own admin record" on public.site_admins
for select to authenticated using (user_id = auth.uid());

drop policy if exists "public can read published events" on public.events;
create policy "public can read published events" on public.events
for select to anon, authenticated using (status = 'published' or public.is_beyou_admin());

drop policy if exists "admin manages events" on public.events;
create policy "admin manages events" on public.events
for all to authenticated using (public.is_beyou_admin()) with check (public.is_beyou_admin());

drop policy if exists "public can read published announcements" on public.announcements;
create policy "public can read published announcements" on public.announcements
for select to anon, authenticated using (status = 'published' or public.is_beyou_admin());

drop policy if exists "admin manages announcements" on public.announcements;
create policy "admin manages announcements" on public.announcements
for all to authenticated using (public.is_beyou_admin()) with check (public.is_beyou_admin());

-- Table access for the Data API (needed when "Grant API access to new tables automatically" is off).
-- RLS policies above still decide which rows each role can see or change.
grant usage on schema public to anon, authenticated;
grant select on public.events, public.announcements to anon, authenticated;
grant insert, update, delete on public.events, public.announcements to authenticated;
grant select on public.site_admins to authenticated;
grant execute on function public.is_beyou_admin() to anon, authenticated;

-- Replace with the UUID of the single owner/admin account created in Supabase Auth.
insert into public.site_admins (user_id)
values ('YOUR_AUTH_USER_UUID')
on conflict (user_id) do nothing;

-- Optional: automatically keep updated_at current.
create or replace function public.set_updated_at()
returns trigger language plpgsql set search_path = public as $$
begin new.updated_at = now(); return new; end;
$$;
drop trigger if exists events_updated_at on public.events;
create trigger events_updated_at before update on public.events for each row execute function public.set_updated_at();
drop trigger if exists announcements_updated_at on public.announcements;
create trigger announcements_updated_at before update on public.announcements for each row execute function public.set_updated_at();
