-- Jalankan seluruhnya di Supabase > SQL Editor
create table if not exists booking(
 id uuid primary key default gen_random_uuid(),
 tanggal_acara date not null, nama text not null, whatsapp text not null, email text not null,
 kabupaten text not null, kecamatan text not null, kelurahan text not null,
 paket text not null check (paket in ('Kala Cinta','Kala Rindu','Kala Hati','Custom Wedding')),
 metode_bayar text not null check (metode_bayar in ('Down Payment','Cash')),
 bank text default '-', dibuat_pada timestamptz default now());
create table if not exists dokumentasi(id uuid primary key default gen_random_uuid(), url_foto text not null, keterangan text default '', dibuat_pada timestamptz default now());
create table if not exists pengaturan(id int primary key default 1, logo_url text default '', nama_usaha text default 'Kala Amerta Production', email_tujuan text default 'kalaamerta.production@gmail.com');
insert into pengaturan(id) values(1) on conflict do nothing;

create or replace function is_admin() returns boolean language sql stable as
$$ select lower(coalesce(auth.jwt()->>'email',''))='kalaamerta.production@gmail.com' $$;

create or replace function statistik() returns json language sql security definer set search_path=public as $$
 select json_build_object(
  'minggu',(select count(*) from booking where dibuat_pada>=date_trunc('week',now())),
  'bulan',(select count(*) from booking where dibuat_pada>=date_trunc('month',now())),
  'semester',(select count(*) from booking where dibuat_pada>=case when extract(month from now())<=6 then date_trunc('year',now()) else date_trunc('year',now())+interval '6 months' end),
  'tahun',(select count(*) from booking where dibuat_pada>=date_trunc('year',now()))) $$;
grant execute on function statistik() to anon, authenticated;

alter table booking enable row level security;
alter table dokumentasi enable row level security;
alter table pengaturan enable row level security;
create policy bk_ins on booking for insert to authenticated with check (lower(email)=lower(auth.jwt()->>'email'));
create policy bk_sel on booking for select to authenticated using (lower(email)=lower(auth.jwt()->>'email') or is_admin());
create policy bk_upd on booking for update to authenticated using (is_admin());
create policy bk_del on booking for delete to authenticated using (is_admin());
create policy dk_sel on dokumentasi for select to anon, authenticated using (true);
create policy dk_ins on dokumentasi for insert to authenticated with check (is_admin());
create policy dk_del on dokumentasi for delete to authenticated using (is_admin());
create policy pg_sel on pengaturan for select to anon, authenticated using (true);
create policy pg_upd on pengaturan for update to authenticated using (is_admin());

insert into storage.buckets(id,name,public) values('galeri','galeri',true) on conflict do nothing;
create policy g_sel on storage.objects for select using (bucket_id='galeri');
create policy g_ins on storage.objects for insert to authenticated with check (bucket_id='galeri' and is_admin());
create policy g_upd on storage.objects for update to authenticated using (bucket_id='galeri' and is_admin());
create policy g_del on storage.objects for delete to authenticated using (bucket_id='galeri' and is_admin());
