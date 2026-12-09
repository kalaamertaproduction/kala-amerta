# Panduan Memasang Website Kala Amerta Production (GitHub + Vercel + Supabase)

## Isi folder
index.html, sw.js, manifest.json, icon.svg, api/kirim-email.js, supabase.sql

## 1. Supabase (database permanen)
1. Daftar di supabase.com, buat Project baru.
2. Buka **SQL Editor**, tempel seluruh isi `supabase.sql`, klik Run.
3. **Authentication > Users > Add user**: email `kalaamerta.production@gmail.com` dengan password pilihan Anda (jangan memakai password yang sudah ditulis di chat), centang Auto Confirm.
4. **Authentication > Email Templates > Magic Link**: tambahkan `{{ .Token }}` di isi email agar pemesan menerima kode 6 digit.
5. Email bawaan Supabase dibatasi beberapa email per jam. Untuk pemakaian nyata, aktifkan **Authentication > SMTP Settings** dengan SMTP Resend.
6. **Project Settings > API**: salin *Project URL* dan *anon public key*.

## 2. Resend (pengirim email bukti pemesanan)
1. Daftar di resend.com, buat **API Key**.
2. Agar bisa mengirim ke email pemesan mana pun, **verifikasi domain** Anda di Resend. Tanpa domain, Resend hanya mengizinkan kirim ke email pemilik akun. Email pengirim contoh: `Kala Amerta <booking@domainanda.com>`.

## 3. Isi konfigurasi di index.html
Ubah tiga baris ini:
```
const IS_PREVIEW=false;
const SUPABASE_URL="https://xxxx.supabase.co";
const SUPABASE_ANON_KEY="anon-key-anda";
```
Anon key memang boleh ada di kode; keamanan dijaga oleh aturan RLS di `supabase.sql`.

## 4. GitHub
1. Buat repository baru di github.com (misalnya `kala-amerta`).
2. Unggah semua isi folder ini (**Add file > Upload files**), pastikan folder `api` ikut, lalu Commit.

## 5. Vercel (link permanen)
1. Masuk vercel.com dengan akun GitHub, **Add New > Project**, pilih repository tadi, klik Deploy.
2. **Settings > Environment Variables**, tambahkan:
   - `SUPABASE_URL`, `SUPABASE_ANON_KEY` (sama seperti langkah 3)
   - `RESEND_API_KEY`
   - `FROM_EMAIL` (contoh: `Kala Amerta <booking@domainanda.com>`)
   - `ADMIN_EMAIL` = `kalaamerta.production@gmail.com`
3. **Deployments > Redeploy** agar variabel terbaca.
4. Link `https://nama-project.vercel.app` siap dibagikan. Setiap kali Anda mengubah kode di GitHub, Vercel memperbarui otomatis, dan data di Supabase tetap aman.
5. Di Supabase **Authentication > URL Configuration**, isi Site URL dengan link Vercel Anda.

## 6. Cara memakai
- **Admin:** menu Pengaturan, masuk dengan email admin dan password dari langkah 3. Unggah logo di sana, lalu foto di menu Dokumentasi.
- **Pemesan:** menu Booking, masukkan email, ambil kode di inbox, isi formulir, klik **Cetak Pemesanan**. Bukti terkirim ke email pemesan dan admin.
- **Pasang di HP:** buka link di Chrome, tekan tombol "Pasang Aplikasi" atau menu browser > Add to Home screen.
