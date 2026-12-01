-- Run only against an isolated test database after schema.sql.
-- Emulate an existing project where registration did not create profiles.
drop trigger ulush_create_profile on auth.users;
insert into auth.users(id) values
  ('00000000-0000-0000-0000-000000000001'),
  ('00000000-0000-0000-0000-000000000002');
insert into public.profiles(id, phone) values
  ('00000000-0000-0000-0000-000000000002', '+996555123456');

\ir ../supabase/create_profiles.sql
\ir ../supabase/create_profiles.sql

do $$
begin
  if (select count(*) from public.profiles) <> 2 then
    raise exception 'Existing users were not backfilled';
  end if;
  if (select phone from public.profiles where id = '00000000-0000-0000-0000-000000000002') <> '+996555123456' then
    raise exception 'Existing phone was changed';
  end if;
end $$;

-- Auth writes as a role with no direct profile-table permission.
set role auth_test_admin;
insert into auth.users(id) values ('00000000-0000-0000-0000-000000000003');
reset role;
do $$
begin
  if not exists (select 1 from public.profiles where id = '00000000-0000-0000-0000-000000000003') then
    raise exception 'New user did not get a profile';
  end if;
end $$;

set role authenticated;
select set_config('request.jwt.claim.sub', '00000000-0000-0000-0000-000000000001', false);
do $$
begin
  if (select count(*) from public.profiles) <> 1
    or not exists (select 1 from public.profiles where id = '00000000-0000-0000-0000-000000000001') then
    raise exception 'Profile isolation failed';
  end if;
  begin
    insert into public.profiles(id) values ('00000000-0000-0000-0000-000000000003');
    raise exception 'User could insert another profile';
  exception when insufficient_privilege then null;
  end;
end $$;
reset role;
delete from auth.users where id = '00000000-0000-0000-0000-000000000003';
do $$
begin
  if exists (select 1 from public.profiles where id = '00000000-0000-0000-0000-000000000003') then
    raise exception 'Deleted user profile remained';
  end if;
end $$;
