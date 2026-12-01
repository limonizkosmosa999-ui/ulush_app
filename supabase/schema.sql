-- Run once in the SQL Editor of a new, empty Supabase project.
begin;

create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  phone text not null default '' check (char_length(phone) <= 30)
);

create function public.create_profile_for_new_user()
returns trigger language plpgsql security definer set search_path = '' as $$
begin
  insert into public.profiles (id) values (new.id)
  on conflict (id) do nothing;
  return new;
end;
$$;
revoke all on function public.create_profile_for_new_user() from public, anon, authenticated;
create trigger ulush_create_profile after insert on auth.users
for each row execute function public.create_profile_for_new_user();
insert into public.profiles (id)
select id from auth.users
on conflict (id) do nothing;

create table public.foundation_applications (
  user_id uuid primary key references auth.users(id),
  foundation_name text not null check (char_length(trim(foundation_name)) between 1 and 120),
  contact_name text not null check (char_length(trim(contact_name)) between 1 and 120),
  email text not null check (char_length(email) <= 254 and email ~ '^[^@[:space:]]+@[^@[:space:]]+\.[^@[:space:]]+$'),
  phone text not null check (phone ~ '^\+?[0-9 ()-]{7,30}$' and char_length(regexp_replace(phone, '[^0-9]', '', 'g')) >= 7),
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now()
);

create table public.foundations (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid not null unique references auth.users(id),
  name text not null check (char_length(trim(name)) between 1 and 120),
  status text not null check (status in ('approved', 'revoked')),
  created_at timestamptz not null default now()
);

create table public.fundraisers (
  id uuid primary key default gen_random_uuid(),
  foundation_id uuid not null references public.foundations(id),
  foundation_name text not null,
  title text not null check (char_length(trim(title)) between 1 and 120),
  beneficiary text not null check (char_length(trim(beneficiary)) between 1 and 300),
  target_amount integer not null check (target_amount between 1 and 1000000000),
  deadline text not null check (char_length(deadline) between 1 and 100),
  category_id text not null check (category_id in ('food', 'warmth', 'school', 'toys', 'medical', 'other')),
  budget text not null check (char_length(budget) <= 2000 and budget ~ ('^[^' || E'\n' || '·]{1,120} · [1-9][0-9]{0,9}(' || E'\n' || '[^' || E'\n' || '·]{1,120} · [1-9][0-9]{0,9}){0,19}$')),
  collected_amount integer not null default 0,
  donor_count integer not null default 0,
  report_count integer not null default 0,
  created_at timestamptz not null default now(),
  unique (id, foundation_id)
);

create table public.fund_reports (
  id uuid primary key default gen_random_uuid(),
  foundation_id uuid not null references public.foundations(id),
  campaign_id uuid not null,
  video_url text not null check (char_length(video_url) <= 500 and video_url ~ '^https://(www\.youtube\.com|youtube\.com|youtu\.be)/[^[:space:]]+$'),
  spent_amount integer not null check (spent_amount between 0 and 1000000000),
  comment text not null default '' check (char_length(comment) <= 2000),
  status text not null default 'pending' check (status in ('pending', 'approved', 'rejected')),
  created_at timestamptz not null default now(),
  foreign key (campaign_id, foundation_id) references public.fundraisers(id, foundation_id)
);

alter table public.profiles enable row level security;
alter table public.foundation_applications enable row level security;
alter table public.foundations enable row level security;
alter table public.fundraisers enable row level security;
alter table public.fund_reports enable row level security;

create policy "read own profile" on public.profiles for select to authenticated using (id = (select auth.uid()));
create policy "create own profile" on public.profiles for insert to authenticated with check (id = (select auth.uid()));
create policy "update own profile" on public.profiles for update to authenticated using (id = (select auth.uid())) with check (id = (select auth.uid()));
create policy "create own application" on public.foundation_applications for insert to authenticated with check (user_id = (select auth.uid()));
create policy "read own application" on public.foundation_applications for select to authenticated using (user_id = (select auth.uid()));
create policy "read approved foundations or own" on public.foundations for select to anon, authenticated using (status = 'approved' or owner_id = (select auth.uid()));
create policy "read fundraisers" on public.fundraisers for select to anon, authenticated using (true);
create policy "approved foundation creates fundraiser" on public.fundraisers for insert to authenticated with check (
  exists (select 1 from public.foundations f where f.id = foundation_id and f.owner_id = (select auth.uid()) and f.status = 'approved' and f.name = foundation_name)
);
create policy "read approved or own reports" on public.fund_reports for select to anon, authenticated using (
  status = 'approved' or exists (select 1 from public.foundations f where f.id = foundation_id and f.owner_id = (select auth.uid()) and f.status = 'approved')
);
create policy "approved foundation creates report" on public.fund_reports for insert to authenticated with check (
  exists (select 1 from public.foundations f where f.id = foundation_id and f.owner_id = (select auth.uid()) and f.status = 'approved')
);

revoke all on public.profiles, public.foundation_applications, public.foundations, public.fundraisers, public.fund_reports from public, anon, authenticated;
grant select on public.profiles, public.foundation_applications to authenticated;
grant insert (id, phone), update (id, phone) on public.profiles to authenticated;
grant insert (user_id, foundation_name, contact_name, email, phone) on public.foundation_applications to authenticated;
grant select on public.foundations, public.fundraisers, public.fund_reports to anon, authenticated;
grant insert (foundation_id, foundation_name, title, beneficiary, target_amount, deadline, category_id, budget) on public.fundraisers to authenticated;
grant insert (foundation_id, campaign_id, video_url, spent_amount, comment) on public.fund_reports to authenticated;

alter publication supabase_realtime add table public.profiles, public.foundations, public.fundraisers, public.fund_reports;
commit;
