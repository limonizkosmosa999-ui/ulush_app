-- Run against an isolated database after schema.sql and fundraiser_uploads.sql.
begin;
insert into auth.users(id) values
  ('00000000-0000-0000-0000-000000000001'),
  ('00000000-0000-0000-0000-000000000002');
insert into public.foundations(id, owner_id, name, status) values
  ('10000000-0000-0000-0000-000000000001', '00000000-0000-0000-0000-000000000001', 'Fund', 'approved');
insert into public.fundraisers(id, foundation_id, foundation_name, title, beneficiary, target_amount, deadline, category_id, budget)
values ('20000000-0000-0000-0000-000000000001', '10000000-0000-0000-0000-000000000001', 'Fund', 'Campaign', 'People', 1000, 'No deadline', 'food', 'Food · 1000');

set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', true);
insert into storage.objects(bucket_id, name) values
('report-documents', '00000000-0000-0000-0000-000000000001/30000000-0000-0000-0000-000000000001.pdf');
select public.submit_fund_report(
  '10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
  'https://youtu.be/example', 500, 'Report',
  array['00000000-0000-0000-0000-000000000001/30000000-0000-0000-0000-000000000001.pdf']);
do $$
begin
  if (select count(*) from public.report_documents) <> 1 then
    raise exception 'Owner cannot see their report document';
  end if;
  begin
    perform public.submit_fund_report(
      '10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
      'https://youtu.be/example', 500, '',
      array['00000000-0000-0000-0000-000000000001/30000000-0000-0000-0000-000000000002.pdf']);
    raise exception 'Missing object accepted';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.submit_fund_report(
      '10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
      'https://youtu.be/example', 500, '',
      array['00000000-0000-0000-0000-000000000002/30000000-0000-0000-0000-000000000001.pdf']);
    raise exception 'Another user document accepted';
  exception when invalid_parameter_value then null;
  end;
  begin
    perform public.submit_fund_report(
      '10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
      'https://youtu.be/example', 500, '', array_fill('x'::text, array[6]));
    raise exception 'Too many documents accepted';
  exception when raise_exception then
    if sqlerrm <> 'Maximum 5 documents' then raise; end if;
  end;
  if (select count(*) from public.fund_reports) <> 1 then
    raise exception 'Failed submission created a report';
  end if;
  begin
    insert into public.report_documents(report_id, owner_id, path)
    select id, '00000000-0000-0000-0000-000000000001',
      '00000000-0000-0000-0000-000000000001/30000000-0000-0000-0000-000000000003.pdf'
    from public.fund_reports limit 1;
    raise exception 'Direct document insertion allowed';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;
update public.fund_reports set status = 'approved';
set local role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000002', true);
do $$
begin
  if (select count(*) from public.fund_reports) <> 1
    or exists (select 1 from public.report_documents)
    or exists (select 1 from storage.objects where bucket_id = 'report-documents') then
    raise exception 'Approved report or private documents have incorrect visibility';
  end if;
  begin
    perform public.submit_fund_report(
      '10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
      'https://youtu.be/example', 500, '', array[]::text[]);
    raise exception 'Another user could submit a report';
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
    perform public.submit_fund_report(
      '10000000-0000-0000-0000-000000000001', '20000000-0000-0000-0000-000000000001',
      'https://youtu.be/example', 500, '', array[]::text[]);
    raise exception 'Revoked foundation could submit a report';
  exception when insufficient_privilege then null;
  end;
end $$;
rollback;
