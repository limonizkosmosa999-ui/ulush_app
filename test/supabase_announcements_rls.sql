-- Run against an isolated database after schema.sql and announcements.sql.
begin;
insert into auth.users(id) values
  ('00000000-0000-0000-0000-000000000001'),
  ('00000000-0000-0000-0000-000000000002'),
  ('00000000-0000-0000-0000-000000000003');
insert into public.foundations(id, owner_id, name, status) values
  ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', 'Fund', 'approved'),
  ('10000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000002', 'Other', 'approved');
insert into public.fundraisers(id, foundation_id, foundation_name, title, beneficiary, target_amount, deadline, category_id, budget)
values ('20000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'Fund', 'Campaign', 'People', 1000, 'No deadline', 'food', 'Food · 1000');

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', true);
insert into public.foundation_announcements(foundation_id, foundation_name, message, status) values
  ('10000000-0000-0000-0000-000000000001', 'Fund', 'Public', 'published');
insert into public.foundation_announcements(foundation_id, foundation_name, campaign_id, message, status) values
  ('10000000-0000-0000-0000-000000000001', 'Fund', '20000000-0000-0000-0000-000000000001', 'Draft', 'draft');
do $$ begin
  if (select count(*) from public.foundation_announcements) <> 2 then
    raise exception 'Owner cannot see announcements';
  end if;
  begin
    insert into public.foundation_announcements(foundation_id, foundation_name, campaign_id, message, status)
    values ('10000000-0000-0000-0000-000000000001', 'Fund', '20000000-0000-0000-0000-000000000001', 'Targeted', 'published');
    raise exception 'Targeted announcement was published';
  exception when check_violation then null; end;
  begin
    insert into public.announcement_reads(user_id, announcement_id)
    select auth.uid(), id from public.foundation_announcements where message = 'Draft';
    raise exception 'Draft was marked read';
  exception when insufficient_privilege then null; end;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000002', true);
do $$ begin
  if (select count(*) from public.foundation_announcements) <> 1 then
    raise exception 'Other account can see draft or cannot see public announcement';
  end if;
  begin
    insert into public.foundation_announcements(foundation_id, foundation_name, campaign_id, message, status)
    values ('10000000-0000-0000-0000-000000000002', 'Other', '20000000-0000-0000-0000-000000000001', 'Foreign campaign', 'draft');
    raise exception 'Other foundation used foreign campaign';
  exception when foreign_key_violation then null; end;
  begin
    insert into public.foundation_announcements(foundation_id, foundation_name, message, status)
    values ('10000000-0000-0000-0000-000000000001', 'Fund', 'Impersonation', 'published');
    raise exception 'Other foundation impersonated owner';
  exception when insufficient_privilege then null; end;
end $$;
insert into public.announcement_reads(user_id, announcement_id)
select auth.uid(), id from public.foundation_announcements where message = 'Public'
on conflict (user_id, announcement_id) do nothing;
insert into public.announcement_reads(user_id, announcement_id)
select auth.uid(), id from public.foundation_announcements where message = 'Public'
on conflict (user_id, announcement_id) do nothing;
do $$ begin
  if (select count(*) from public.announcement_reads) <> 1 then
    raise exception 'Repeated read did not preserve receipt';
  end if;
  begin
    insert into public.announcement_reads(user_id, announcement_id)
    select '00000000-0000-0000-0000-000000000003', id from public.foundation_announcements where message = 'Public';
    raise exception 'Read receipt for another user accepted';
  exception when insufficient_privilege then null; end;
end $$;

select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000003', true);
do $$ begin
  if (select count(*) from public.announcement_reads) <> 0 then
    raise exception 'Read receipts leaked';
  end if;
  begin
    insert into public.foundation_announcements(foundation_id, foundation_name, message, status)
    values ('10000000-0000-0000-0000-000000000001', 'Fund', 'Impersonation', 'published');
    raise exception 'Ordinary user created announcement';
  exception when insufficient_privilege then null; end;
end $$;
reset role;
update public.foundations set status = 'revoked' where id = '10000000-0000-0000-0000-000000000001';
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', true);
do $$ begin
  if (select count(*) from public.foundation_announcements) <> 1 then
    raise exception 'Revoked owner can still see draft';
  end if;
  begin
    insert into public.foundation_announcements(foundation_id, foundation_name, message, status)
    values ('10000000-0000-0000-0000-000000000001', 'Fund', 'Revoked', 'published');
    raise exception 'Revoked foundation created announcement';
  exception when insufficient_privilege then null; end;
end $$;
set local role anon;
do $$ begin
  begin
    perform count(*) from public.foundation_announcements;
    raise exception 'Anonymous user read announcements';
  exception when insufficient_privilege then null; end;
end $$;
rollback;
