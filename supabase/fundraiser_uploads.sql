-- Run once after schema.sql on the existing Supabase project.
begin;

alter table public.fundraisers add column image_path text;
alter table public.fundraisers add constraint fundraiser_image_path_check
  check (image_path is null or image_path ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.(jpg|png|webp)$');
grant insert (image_path) on public.fundraisers to authenticated;

drop policy "approved foundation creates fundraiser" on public.fundraisers;
create policy "approved foundation creates fundraiser" on public.fundraisers
for insert to authenticated with check (
  (image_path is null or split_part(image_path, '/', 1) = (select auth.uid())::text)
  and exists (select 1 from public.foundations f where f.id = foundation_id
    and f.owner_id = (select auth.uid()) and f.status = 'approved'
    and f.name = foundation_name)
);

create table public.report_documents (
  report_id uuid not null references public.fund_reports(id) on delete cascade,
  owner_id uuid not null references auth.users(id),
  path text not null unique,
  primary key (report_id, path),
  check (path ~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.(jpg|png|webp|pdf)$'),
  check (split_part(path, '/', 1) = owner_id::text)
);
alter table public.report_documents enable row level security;
revoke all on public.report_documents from public, anon, authenticated;
grant select on public.report_documents to authenticated;
create policy "owners read report documents" on public.report_documents
for select to authenticated using (
  owner_id = (select auth.uid()) and exists (
    select 1 from public.fund_reports r
    join public.foundations f on f.id = r.foundation_id
    where r.id = report_id and f.owner_id = (select auth.uid()) and f.status = 'approved'
  )
);
create function public.submit_fund_report(
  p_foundation_id uuid, p_campaign_id uuid, p_video_url text,
  p_spent_amount integer, p_comment text, p_documents text[]
) returns void language plpgsql security definer set search_path = '' as $$
declare new_report_id uuid;
begin
  if auth.uid() is null or not exists (
    select 1 from public.foundations f
    join public.fundraisers c on c.foundation_id = f.id
    where f.id = p_foundation_id and c.id = p_campaign_id
      and f.owner_id = auth.uid() and f.status = 'approved'
  ) then
    raise exception 'Foundation access required' using errcode = '42501';
  end if;
  if coalesce(cardinality(p_documents), 0) > 5 then
    raise exception 'Maximum 5 documents';
  end if;
  if exists (
    select 1 from unnest(p_documents) as document
    where document is null
      or document !~ '^[0-9a-f-]{36}/[0-9a-f-]{36}\.(jpg|png|webp|pdf)$'
      or split_part(document, '/', 1) <> auth.uid()::text
      or not exists (select 1 from storage.objects o
        where o.bucket_id = 'report-documents' and o.name = document)
  ) then
    raise exception 'Invalid report document' using errcode = '22023';
  end if;
  insert into public.fund_reports(foundation_id, campaign_id, video_url, spent_amount, comment)
  values (p_foundation_id, p_campaign_id, p_video_url, p_spent_amount, p_comment)
  returning id into new_report_id;
  insert into public.report_documents(report_id, owner_id, path)
  select new_report_id, (select auth.uid()), document from unnest(p_documents) as document;
end;
$$;
revoke all on function public.submit_fund_report(uuid, uuid, text, integer, text, text[]) from public, anon;
grant execute on function public.submit_fund_report(uuid, uuid, text, integer, text, text[]) to authenticated;

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values
  ('fundraiser-images', 'fundraiser-images', true, 5242880, array['image/jpeg','image/png','image/webp']),
  ('report-documents', 'report-documents', false, 5242880, array['image/jpeg','image/png','image/webp','application/pdf']);

create policy "approved foundations upload fundraiser images" on storage.objects
for insert to authenticated with check (
  bucket_id = 'fundraiser-images' and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (select 1 from public.foundations f where f.owner_id = (select auth.uid()) and f.status = 'approved')
);
create policy "approved foundations upload report documents" on storage.objects
for insert to authenticated with check (
  bucket_id = 'report-documents' and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (select 1 from public.foundations f where f.owner_id = (select auth.uid()) and f.status = 'approved')
);
create policy "approved foundations read their report documents" on storage.objects
for select to authenticated using (
  bucket_id = 'report-documents' and (storage.foldername(name))[1] = (select auth.uid())::text
  and exists (select 1 from public.foundations f where f.owner_id = (select auth.uid()) and f.status = 'approved')
);
commit;
