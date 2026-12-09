-- PHOTOGRAPHY SEVA DATABASE
-- Run this entire script in Supabase Dashboard > SQL Editor > New query.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default '',
  city text not null default '',
  phone text not null default '',
  gear text not null default '',
  specialization text not null default 'All-rounder',
  created_at timestamptz not null default now()
);
create table if not exists public.jobs (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  city text not null,
  event_date date,
  category text not null default 'Wedding',
  budget numeric,
  duration text,
  description text not null default '',
  status text not null default 'open' check(status in ('open','closed')),
  created_at timestamptz not null default now()
);
create table if not exists public.applications (
  id uuid primary key default gen_random_uuid(),
  job_id uuid not null references public.jobs(id) on delete cascade,
  applicant_id uuid not null references public.profiles(id) on delete cascade,
  status text not null default 'pending' check(status in ('pending','accepted','rejected')),
  created_at timestamptz not null default now(),
  unique(job_id,applicant_id)
);
create table if not exists public.rentals (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  title text not null,
  city text not null,
  price_per_day numeric not null,
  details text not null default '',
  image_url text,
  available boolean not null default true,
  created_at timestamptz not null default now()
);
create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  member_ids uuid[] not null,
  created_by uuid not null references public.profiles(id),
  created_at timestamptz not null default now(),
  check(cardinality(member_ids)=2)
);
create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references public.profiles(id) on delete cascade,
  body text not null check(length(body)>0 and length(body)<=4000),
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;
alter table public.jobs enable row level security;
alter table public.applications enable row level security;
alter table public.rentals enable row level security;
alter table public.conversations enable row level security;
alter table public.messages enable row level security;

-- Profiles: directory details are visible to signed-in community members.
drop policy if exists "Members can view profiles" on public.profiles;
create policy "Members can view profiles" on public.profiles for select to authenticated using(true);
drop policy if exists "Members can create own profile" on public.profiles;
create policy "Members can create own profile" on public.profiles for insert to authenticated with check(auth.uid()=id);
drop policy if exists "Members can update own profile" on public.profiles;
create policy "Members can update own profile" on public.profiles for update to authenticated using(auth.uid()=id) with check(auth.uid()=id);

-- Jobs: members can browse open jobs; only the owner edits/deletes their post.
drop policy if exists "Members can view open jobs" on public.jobs;
create policy "Members can view open jobs" on public.jobs for select to authenticated using(status='open' or user_id=auth.uid());
drop policy if exists "Members can post jobs" on public.jobs;
create policy "Members can post jobs" on public.jobs for insert to authenticated with check(user_id=auth.uid());
drop policy if exists "Owners update jobs" on public.jobs;
create policy "Owners update jobs" on public.jobs for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists "Owners delete jobs" on public.jobs;
create policy "Owners delete jobs" on public.jobs for delete to authenticated using(user_id=auth.uid());

-- Applications: applicant can create/read their own; job owner can see applicants and update status.
drop policy if exists "Applicants and job owners view applications" on public.applications;
create policy "Applicants and job owners view applications" on public.applications for select to authenticated using(applicant_id=auth.uid() or exists(select 1 from public.jobs j where j.id=job_id and j.user_id=auth.uid()));
drop policy if exists "Members apply as themselves" on public.applications;
create policy "Members apply as themselves" on public.applications for insert to authenticated with check(applicant_id=auth.uid());
drop policy if exists "Job owners update applications" on public.applications;
create policy "Job owners update applications" on public.applications for update to authenticated using(exists(select 1 from public.jobs j where j.id=job_id and j.user_id=auth.uid())) with check(exists(select 1 from public.jobs j where j.id=job_id and j.user_id=auth.uid()));

-- Rental listings: signed-in members browse; owners manage their own listings.
drop policy if exists "Members view available rentals" on public.rentals;
create policy "Members view available rentals" on public.rentals for select to authenticated using(available=true or user_id=auth.uid());
drop policy if exists "Members list own gear" on public.rentals;
create policy "Members list own gear" on public.rentals for insert to authenticated with check(user_id=auth.uid());
drop policy if exists "Owners update rentals" on public.rentals;
create policy "Owners update rentals" on public.rentals for update to authenticated using(user_id=auth.uid()) with check(user_id=auth.uid());
drop policy if exists "Owners delete rentals" on public.rentals;
create policy "Owners delete rentals" on public.rentals for delete to authenticated using(user_id=auth.uid());

-- Conversations and messages are restricted to the two participants.
drop policy if exists "Participants view conversations" on public.conversations;
create policy "Participants view conversations" on public.conversations for select to authenticated using(auth.uid()=any(member_ids));
drop policy if exists "Members create conversations" on public.conversations;
create policy "Members create conversations" on public.conversations for insert to authenticated with check(auth.uid()=any(member_ids) and cardinality(member_ids)=2);
drop policy if exists "Participants view messages" on public.messages;
create policy "Participants view messages" on public.messages for select to authenticated using(exists(select 1 from public.conversations c where c.id=conversation_id and auth.uid()=any(c.member_ids)));
drop policy if exists "Participants send messages" on public.messages;
create policy "Participants send messages" on public.messages for insert to authenticated with check(sender_id=auth.uid() and exists(select 1 from public.conversations c where c.id=conversation_id and auth.uid()=any(c.member_ids)));

-- Enable realtime updates for chat messages (ignore error if already added).
do $$ begin
  alter publication supabase_realtime add table public.messages;
exception when duplicate_object then null;
when undefined_object then null;
end $$;
