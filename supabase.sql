-- Jalankan di Supabase > SQL Editor SEBELUM mengganti index.html. Aman dijalankan berulang kali.
-- Menyimpan data lengkap booking (WhatsApp/Instagram per pria-wanita, dresscode, venue, sapaan, orang tua, dll.)
alter table booking add column if not exists detail jsonb default '{}'::jsonb;
notify pgrst, 'reload schema';
