begin;
insert into auth.users(id) values
  ('00000000-0000-0000-0000-000000000001'),
  ('00000000-0000-0000-0000-000000000002');
insert into public.foundations(id, owner_id, name, status) values
  ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', 'Fund', 'approved');

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', true);
insert into public.foundation_applications(user_id, foundation_name, contact_name, email, phone)
values ('00000000-0000-0000-0000-000000000001', 'Fund', 'Contact', 'a@example.org', '+996555123456');
insert into public.profiles(id, phone) values ('00000000-0000-0000-0000-000000000001', '+996555123456')
on conflict (id) do update set id = excluded.id, phone = excluded.phone;
insert into public.fundraisers(foundation_id, foundation_name, title, beneficiary, target_amount, deadline, category_id, budget)
values ('10000000-0000-0000-0000-000000000001', 'Fund', 'Campaign', 'People', 1000, 'No deadline', 'food', 'Food · 1000');
insert into public.fund_reports(foundation_id, campaign_id, video_url, spent_amount, comment)
select foundation_id, id, 'https://youtu.be/example', 500, 'Report' from public.fundraisers where title = 'Campaign';
do $$
begin
  begin
    update public.foundation_applications set status = 'approved';
    raise exception 'Applicant could approve own application';
  exception when insufficient_privilege then null;
  end;
  begin
    insert into public.foundation_applications(user_id, foundation_name, contact_name, email, phone)
    values ('00000000-0000-0000-0000-000000000001', 'Fund', 'Contact', 'a@example.org', '+996555123456');
    raise exception 'Duplicate application allowed';
  exception when unique_violation then null;
  end;
end $$;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000002', true);
do $$
begin
  if exists (select 1 from public.foundation_applications) or exists (select 1 from public.fund_reports) then
    raise exception 'Another user can see private data';
  end if;
  begin
    insert into public.fundraisers(foundation_id, foundation_name, title, beneficiary, target_amount, deadline, category_id, budget)
    values ('10000000-0000-0000-0000-000000000001', 'Fund', 'Forged', 'People', 1000, 'No deadline', 'food', 'Food · 1000');
    raise exception 'Another user could create a fundraiser';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;
update public.foundations set status = 'revoked';
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', true);
do $$
begin
  begin
    insert into public.fund_reports(foundation_id, campaign_id, video_url, spent_amount, comment)
    select foundation_id, id, 'https://youtu.be/example', 500, 'Report' from public.fundraisers where title = 'Campaign';
    raise exception 'Revoked foundation could submit a report';
  exception when insufficient_privilege then null;
  end;
end $$;
rollback;
