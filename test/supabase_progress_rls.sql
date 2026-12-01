-- Run against an isolated database after schema.sql and fundraiser_progress.sql.
begin;
insert into auth.users(id) values
  ('00000000-0000-0000-0000-000000000001'),
  ('00000000-0000-0000-0000-000000000002');
insert into public.foundations(id, owner_id, name, status) values
  ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', 'Fund', 'approved'),
  ('10000000-0000-0000-0000-000000000002', '00000000-0000-0000-0000-000000000002', 'Other', 'approved');
insert into public.fundraisers(id, foundation_id, foundation_name, title, beneficiary, target_amount, deadline, category_id, budget)
values ('20000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'Fund', 'Campaign', 'People', 1000, 'No deadline', 'food', 'Food · 1000');

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', true);
update public.fundraisers set collected_amount = 1500 where id = '20000000-0000-0000-0000-000000000001';
do $$
begin
  if (select collected_amount from public.fundraisers where id = '20000000-0000-0000-0000-000000000001') <> 1500 then
    raise exception 'Owner could not update collected amount';
  end if;
  begin
    update public.fundraisers set collected_amount = -1;
    raise exception 'Negative amount accepted';
  exception when check_violation then null;
  end;
  begin
    update public.fundraisers set collected_amount = 1000000001;
    raise exception 'Excessive amount accepted';
  exception when check_violation then null;
  end;
  begin
    update public.fundraisers set target_amount = 10;
    raise exception 'Owner can update other columns';
  exception when insufficient_privilege then null;
  end;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000002', true);
update public.fundraisers set collected_amount = 2222 where id = '20000000-0000-0000-0000-000000000001';
do $$ begin
  if (select collected_amount from public.fundraisers where id = '20000000-0000-0000-0000-000000000001') <> 1500 then
    raise exception 'Other foundation updated fundraiser';
  end if;
end $$;
reset role;
update public.foundations set status = 'revoked' where id = '10000000-0000-0000-0000-000000000001';
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', true);
update public.fundraisers set collected_amount = 2222 where id = '20000000-0000-0000-0000-000000000001';
do $$ begin
  if (select collected_amount from public.fundraisers where id = '20000000-0000-0000-0000-000000000001') <> 1500 then
    raise exception 'Revoked foundation updated fundraiser';
  end if;
end $$;
set local role anon;
do $$ begin
  begin
    update public.fundraisers set collected_amount = 2222;
    raise exception 'Anonymous update accepted';
  exception when insufficient_privilege then null;
  end;
end $$;
rollback;
