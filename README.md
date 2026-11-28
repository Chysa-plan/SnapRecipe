# SnapRecipe

Aplikasi Android **SnapRecipe** (*generator resep pintar berbasis bahan di kulkas*) yang dibangun menggunakan **Flutter (Material 3)**, **Provider**, dan **Supabase**.

## Fitur Utama

1. **Kulkas Saya (Pantry Multi-Select)**: Pilih bahan makanan yang tersedia berdasarkan kategori (*Protein, Karbohidrat, Sayuran, Bumbu, Pelengkap*) yang tersinkronisasi per akun di Supabase.
2. **Rekomendasi Resep Otomatis**: Pencocokan bahan via fungsi PostgreSQL RPC `match_recipes` lengkap dengan persentase kecocokan dan jumlah bahan utama yang masih kurang.
3. **Mode Hemat Kos**: Filter khusus untuk menampilkan resep yang hanya membutuhkan **1–2 bahan utama**.
4. **Panduan Memasak Interaktif**: Foto resep, daftar bahan utama & opsional (ditandai otomatis jika tersedia di kulkas), langkah memasak ber-checkbox, serta tombol **Selesai Memasak**.
5. **Tersimpan (Bookmark & Riwayat Masak)**: Simpan resep favorit dan lihat catatan riwayat memasak lengkap dengan stempel waktu.

---

## 1. Setup Database Supabase

1. Buat proyek baru di [Supabase](https://supabase.com/) (Free Plan).
2. Buka **SQL Editor** di dashboard Supabase Anda.
3. Salin seluruh isi file [`supabase/database_schema.sql`](supabase/database_schema.sql) lalu klik **Run**.
4. Skrip ini otomatis membuat:
   - 8 tabel (`profiles`, `ingredients`, `recipes`, `recipe_ingredients`, `recipe_steps`, `user_pantry`, `bookmarks`, `cooking_history`)
   - Trigger `handle_new_user()` saat pendaftaran akun baru
   - Kebijakan **Row Level Security (RLS)** di seluruh tabel & Storage bucket `recipe-images`
   - Fungsi RPC `match_recipes`
   - *Seed data* awal berisi 32 bahan dan 10 resep Indonesia
5. *(Opsional untuk demo mahasiswa)*: Di menu **Authentication -> Providers -> Email**, nonaktifkan **Confirm email** jika ingin pengguna langsung masuk setelah mendaftar tanpa verifikasi email.

---

## 2. Build APK Otomatis via GitHub Actions

Proyek ini sudah dilengkapi workflow [`.github/workflows/build_apk.yml`](.github/workflows/build_apk.yml) dengan **Java 17** dan **Flutter `stable`**.

1. Push proyek ini ke repositori GitHub Anda.
2. Buka **Settings -> Secrets and variables -> Actions** pada repositori GitHub.
3. Tambahkan dua *Repository Secrets*:
   - `SUPABASE_URL`: Project URL dari Supabase (*Project Settings -> API*)
   - `SUPABASE_ANON_KEY`: `anon` / `public` key dari Supabase
4. Jalankan workflow **Build Flutter Release APK** (otomatis saat push ke `main`/`master` atau klik **Run workflow** secara manual).
5. Setelah selesai, unduh artefak **`snaprecipe-release-apk`** (`app-release.apk`) untuk dipasang di perangkat Android.

---

## 3. Menjalankan di Lokal (Opsional jika Flutter SDK Terpasang)

1. Salin `dart_defines.example.json` menjadi `dart_defines.json` lalu isi URL dan Anon Key Supabase Anda:
   ```json
   {
     "SUPABASE_URL": "https://PROJECT_REF.supabase.co",
     "SUPABASE_ANON_KEY": "YOUR_SUPABASE_ANON_KEY"
   }
   ```
2. Jalankan perintah berikut:
   ```bash
   flutter pub get
   flutter analyze
   flutter test
   flutter run --dart-define-from-file=dart_defines.json
   ```
