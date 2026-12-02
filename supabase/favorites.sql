-- Run once after schema.sql, including on an existing Supabase project.
begin;

create table public.favorite_fundraisers (
  user_id uuid not null references auth.users(id) on delete cascade,
  fundraiser_id text not null check (char_length(fundraiser_id) between 1 and 128),
  primary key (user_id, fundraiser_id)
);

alter table public.favorite_fundraisers enable row level security;
revoke all on public.favorite_fundraisers from public, anon, authenticated;
grant select, insert, delete on public.favorite_fundraisers to authenticated;

create policy "read own favorites"
on public.favorite_fundraisers for select to authenticated
using (user_id = (select auth.uid()));

create policy "add own favorites"
on public.favorite_fundraisers for insert to authenticated
with check (user_id = (select auth.uid()));

create policy "delete own favorites"
on public.favorite_fundraisers for delete to authenticated
using (user_id = (select auth.uid()));

commit;
