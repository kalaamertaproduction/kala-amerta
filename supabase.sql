-- Jalankan SELURUHNYA di Supabase > SQL Editor. Aman dijalankan berulang kali.
alter table booking add column if not exists bukti_path text;
insert into storage.buckets(id,name,public) values('bukti','bukti',false) on conflict do nothing;

drop policy if exists bukti_ins on storage.objects;
create policy bukti_ins on storage.objects for insert to authenticated
  with check (bucket_id='bukti' and (storage.foldername(name))[1]=auth.uid()::text);
drop policy if exists bukti_sel on storage.objects;
create policy bukti_sel on storage.objects for select to authenticated
  using (bucket_id='bukti' and ((storage.foldername(name))[1]=auth.uid()::text or is_admin()));

drop policy if exists ag_sel on agenda;
create policy ag_sel on agenda for select to anon, authenticated using (true);

create or replace view agenda_tim_publik as select id, agenda_id, peran, nama from agenda_tim;
grant select on agenda_tim_publik to anon, authenticated;

notify pgrst, 'reload schema';
