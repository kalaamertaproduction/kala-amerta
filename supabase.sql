-- Jalankan SELURUHNYA di Supabase > SQL Editor. Aman dijalankan berulang kali.
-- 1) Pastikan penyimpanan foto dokumentasi bersifat publik (penyebab umum foto "gagal dimuat")
insert into storage.buckets(id,name,public) values('galeri','galeri',true)
  on conflict (id) do update set public=true;
drop policy if exists g_sel on storage.objects;
create policy g_sel on storage.objects for select using (bucket_id='galeri');
drop policy if exists g_ins on storage.objects;
create policy g_ins on storage.objects for insert to authenticated with check (bucket_id='galeri' and is_admin());
drop policy if exists g_upd on storage.objects;
create policy g_upd on storage.objects for update to authenticated using (bucket_id='galeri' and is_admin());
drop policy if exists g_del on storage.objects;
create policy g_del on storage.objects for delete to authenticated using (bucket_id='galeri' and is_admin());
-- 2) Admin boleh menghapus data booking dan berkas bukti pembayaran
drop policy if exists bk_del on booking;
create policy bk_del on booking for delete to authenticated using (is_admin());
drop policy if exists bukti_del on storage.objects;
create policy bukti_del on storage.objects for delete to authenticated using (bucket_id='bukti' and is_admin());
notify pgrst, 'reload schema';
