-- Run once after schema.sql in the existing Supabase project.
begin;

alter table public.fundraisers
  add constraint fundraiser_collected_amount_check
  check (collected_amount between 0 and 1000000000);

grant update (collected_amount) on public.fundraisers to authenticated;

create policy "approved foundation updates own fundraiser progress"
on public.fundraisers for update to authenticated
using (
  exists (
    select 1 from public.foundations f
    where f.id = foundation_id
      and f.owner_id = (select auth.uid())
      and f.status = 'approved'
  )
)
with check (
  exists (
    select 1 from public.foundations f
    where f.id = foundation_id
      and f.owner_id = (select auth.uid())
      and f.status = 'approved'
  )
);

commit;
