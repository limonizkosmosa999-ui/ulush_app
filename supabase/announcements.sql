-- Run once after schema.sql on the existing Supabase project.
begin;

create table public.foundation_announcements (
  id uuid primary key default gen_random_uuid(),
  foundation_id uuid not null references public.foundations(id),
  foundation_name text not null,
  campaign_id uuid,
  message text not null check (char_length(trim(message)) between 1 and 2000),
  status text not null check (status in ('published', 'draft')),
  created_at timestamptz not null default now(),
  foreign key (campaign_id, foundation_id) references public.fundraisers(id, foundation_id),
  check ((status = 'published' and campaign_id is null)
      or (status = 'draft' and campaign_id is not null))
);

alter table public.foundation_announcements enable row level security;
revoke all on public.foundation_announcements from public, anon, authenticated;
grant select on public.foundation_announcements to authenticated;
grant insert (foundation_id, foundation_name, campaign_id, message, status)
  on public.foundation_announcements to authenticated;

create policy "read published announcements or own drafts"
on public.foundation_announcements for select to authenticated using (
  status = 'published' or exists (
    select 1 from public.foundations f where f.id = foundation_id
      and f.owner_id = (select auth.uid()) and f.status = 'approved'
  )
);
create policy "approved foundation creates announcements"
on public.foundation_announcements for insert to authenticated with check (
  exists (
    select 1 from public.foundations f where f.id = foundation_id
      and f.owner_id = (select auth.uid()) and f.status = 'approved'
      and f.name = foundation_name
  )
);

create table public.announcement_reads (
  user_id uuid not null references auth.users(id) on delete cascade,
  announcement_id uuid not null references public.foundation_announcements(id) on delete cascade,
  primary key (user_id, announcement_id)
);
alter table public.announcement_reads enable row level security;
revoke all on public.announcement_reads from public, anon, authenticated;
grant select, insert on public.announcement_reads to authenticated;
create policy "read own announcement receipts"
on public.announcement_reads for select to authenticated
using (user_id = (select auth.uid()));
create policy "mark published announcements read"
on public.announcement_reads for insert to authenticated with check (
  user_id = (select auth.uid())
  and exists (select 1 from public.foundation_announcements a
    where a.id = announcement_id and a.status = 'published')
);

alter publication supabase_realtime add table public.foundation_announcements, public.announcement_reads;
commit;
