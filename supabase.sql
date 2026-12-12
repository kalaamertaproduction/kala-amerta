-- Jalankan SELURUHNYA di Supabase > SQL Editor SETELAH index.html baru ter-deploy. Aman dijalankan berulang kali.
-- 1) Posisi foto dokumentasi (geser) dan mode tampil
alter table dokumentasi add column if not exists pos_x int default 50,
  add column if not exists pos_y int default 50,
  add column if not exists fit text default 'cover';
drop policy if exists dk_upd on dokumentasi;
create policy dk_upd on dokumentasi for update to authenticated using (is_admin()) with check (is_admin());

-- 2) Harga untuk pemasukan & kas
alter table paket add column if not exists harga numeric default 0;
alter table agenda add column if not exists harga numeric;

-- 3) Harga acara tidak boleh terbaca publik: pengunjung hanya boleh membaca kolom ini
revoke select on agenda from anon;
grant select (id, tanggal, alamat, paket, dibuat_pada) on agenda to anon;

notify pgrst, 'reload schema';
