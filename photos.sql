-- Run after reviewing. Private bucket, owner-only access. No public URLs.
begin;
insert into storage.buckets(id,name,public,file_size_limit,allowed_mime_types) values ('sporliviq-progress','sporliviq-progress',false,5000000,array['image/jpeg','image/png','image/webp']);
create policy progress_read on storage.objects for select to authenticated using(bucket_id='sporliviq-progress' and (storage.foldername(name))[1]=auth.uid()::text);
create policy progress_add on storage.objects for insert to authenticated with check(bucket_id='sporliviq-progress' and (storage.foldername(name))[1]=auth.uid()::text);
create policy progress_delete on storage.objects for delete to authenticated using(bucket_id='sporliviq-progress' and (storage.foldername(name))[1]=auth.uid()::text);
commit;
