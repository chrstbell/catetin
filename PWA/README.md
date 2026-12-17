# Catetin PWA

Versi web/PWA dari aplikasi Flutter Android **Catetin** (`tracking bulanan`), supaya bisa dipakai di iPhone/iPad (lewat **Add to Home Screen** di Safari), Android, maupun browser desktop tanpa perlu akun Apple Developer.

Seluruh kode versi web ada di folder **`PWA/`** ini dan berdiri sendiri (punya `pubspec.yaml`, `lib/`, `web/`, `test/`, `assets/` sendiri). Aplikasi Android di folder root repo terpisah dan hanya ikut menikmati perubahan backend/fitur catatan rilis yang diminta; perubahan khusus web tidak mengubah perilaku aplikasi Android.

Alamat GitHub Pages (setelah workflow berjalan):

**https://chrstbell.github.io/catetin/**

> Kalau repo di-fork/di-rename, alamatnya mengikuti `https://<username>.github.io/<nama-repo>/`. Workflow sudah otomatis memakai nama repo untuk `--base-href`.

---

## Fitur

Sama seperti aplikasi Android:

- Login/daftar dengan email + kata sandi, dan **Lanjut dengan Google** (khusus web)
- Dashboard ringkasan bulanan, transaksi, bandingkan bulan, target & budget, kategori, tema terang/gelap/ikuti sistem
- Akun & data tersimpan di Supabase yang sama dengan aplikasi Android (login dengan akun yang sama akan melihat data yang sama)
- Bisa dipasang ke layar utama dan tampil layar penuh seperti aplikasi (standalone)
- Ikon, splash screen iOS, dan tampilan mengikuti palet warna Catetin
- Bisa dibuka saat offline setelah kunjungan online pertama (service worker menyimpan berkas aplikasi)

Yang berbeda dari aplikasi Android (karena memang tidak ada di web):

- **Widget homescreen** → diganti menu **Pasang ke layar utama**
- **Pembaruan otomatis** → tidak ada tombol "Periksa sekarang"; versi web selalu memakai berkas terbaru saat dibuka (service worker mengambil berkas inti dari jaringan lebih dulu)
- **Notifikasi push web** → aktif lewat Web Push (service worker + VAPID): kabar saat pengeluaran bulan ini melewati bulan lalu, dan pengingat saat budget bulanan hampir habis (mulai 80%) lengkap dengan sisa rupiahnya. Aktifkan di **Lainnya → Notifikasi**; di iPhone perlu dipasang ke layar utama dulu dan memberi izin notifikasi.

---

## Cara memasang di iPhone/iPad (tanpa akun Apple Developer)

1. Buka **https://chrstbell.github.io/catetin/** di **Safari** (iPhone/iPad).
2. Tekan tombol **Bagikan** (kotak dengan panah ke atas).
3. Pilih **Tambah ke Layar Utama** (Add to Home Screen).
4. Tekan **Tambah**. Ikon Catetin akan muncul di layar utama seperti aplikasi biasa.
5. Buka dari ikon tersebut; aplikasi tampil layar penuh tanpa address bar.

Anda juga bisa membuka menu **Lainnya → Pasang ke layar utama** di dalam aplikasi untuk melihat panduan ini.

**Android (Chrome/Edge):** buka alamat yang sama, lalu menu browser → **Instal aplikasi** / **Tambahkan ke layar utama**. Kalau browser mendukung, menu **Pasang ke layar utama** di aplikasi akan memunculkan dialog pemasangan bawaan.

> Login Google memakai jendela OAuth. Di iOS, setelah memilih akun Google, halaman akan kembali ke aplikasi dan sesi langsung masuk.

---

## Setup Google Sign-In (sekali saja, gratis)

Tombol **Lanjut dengan Google** hanya aktif kalau provider Google diaktifkan di proyek Supabase. Kalau belum, tombol otomatis disembunyikan dan login email + kata sandi tetap berjalan normal.

### 1. Google Cloud Console

1. Buka [Google Cloud Console](https://console.cloud.google.com/) → pilih/buat project.
2. **APIs & Services → OAuth consent screen**:
   - User type: **External**
   - Isi nama aplikasi (mis. `Catetin`), email dukungan, dan email developer.
   - Scopes: cukup `email`, `profile`, `openid` (tidak perlu verifikasi Google karena hanya scope dasar).
   - Kalau status masih **Testing**, tambahkan akun Google yang akan dipakai sebagai **Test users** (atau tekan **Publish app** kalau sudah siap).
3. **APIs & Services → Credentials → Create Credentials → OAuth client ID**:
   - Application type: **Web application**
   - **Authorized JavaScript origins** (disarankan):
     - `https://chrstbell.github.io`
     - `http://localhost:8099` (untuk uji lokal)
   - **Authorized redirect URIs** (wajib, alamat callback Supabase, bukan alamat GitHub Pages):
     - `https://<project-ref>.supabase.co/auth/v1/callback`
     - Ganti `<project-ref>` dengan ID proyek Supabase Anda.
   - Salin **Client ID** dan **Client Secret**.

### 2. Supabase Dashboard

1. **Authentication → Providers → Google**: aktifkan, tempel **Client ID** dan **Client Secret** dari langkah di atas, lalu **Save**.
2. **Authentication → URL Configuration**:
   - **Site URL**: `https://chrstbell.github.io/catetin/`
   - **Redirect URLs**, tambahkan:
     - `https://chrstbell.github.io/catetin/`
     - `http://localhost:8099/` (untuk uji lokal; sesuaikan port/base-href yang dipakai)
   - Kalau memakai pola wildcard, pastikan memakai garis miring di akhir (`https://chrstbell.github.io/catetin/**`).

Setelah provider Google aktif, muat ulang halaman web Catetin dan tombol **Lanjut dengan Google** akan muncul di bawah tombol Masuk/Daftar.

> Tidak perlu billing/akun Apple Developer untuk semua langkah di atas.

---

## Deploy ke GitHub Pages

Workflow ada di `.github/workflows/web.yml` (di root repo, karena GitHub Actions hanya membaca folder itu).

- Otomatis berjalan saat **push ke branch `main`** yang mengubah file di `PWA/` atau file workflow itu sendiri, saat push **tag `v*`**, dan bisa dijalankan manual dari tab **Actions → Deploy Web PWA → Run workflow**.
- Secrets yang dipakai sama dengan workflow APK:
  - `SUPABASE_URL`
  - `SUPABASE_ANON_KEY`
- Langkah workflow: `flutter pub get` → `flutter analyze` → `flutter test` → `flutter build web --release --no-web-resources-cdn --base-href "/<nama-repo>/"` → ganti penanda cache `__BUILD_ID__` di `sw.js` dengan SHA commit → upload & deploy ke GitHub Pages.
- **Sekali saja**: buka repo **Settings → Pages**, pastikan **Build and deployment → Source** adalah **GitHub Actions** (workflow juga mencoba mengaktifkannya otomatis). Simpan juga URL halaman di atas ke Redirect URLs Supabase seperti langkah Google Sign-In.
- Kalau repo berstatus **private**, GitHub Pages membutuhkan paket GitHub berbayar; ubah repo menjadi public atau gunakan paket yang mendukung Pages.

---

## Setup notifikasi Web Push (PWA)

Edge Function `notify-threshold` mengirim dua jenis notifikasi ke perangkat Android (FCM) dan web/PWA (Web Push):

1. **Pengeluaran bulan ini naik** — total pengeluaran bulan berjalan melewati total bulan sebelumnya.
2. **Budget bulan ini hampir habis** — pengeluaran mencapai 80% dari **batas pengeluaran bulanan** di menu Target & budget, lengkap dengan sisa rupiahnya. Jika sudah melewati 100%, judulnya menjadi "Budget bulan ini terlewati".

Masing-masing dikirim sekali per bulan per akun.

Web Push membutuhkan tiga secret di Edge Function (kunci publik sudah tertanam di `lib/core/env.dart`; kunci privat **jangan** di-commit):

```bash
supabase login
supabase link --project-ref <project-ref>
supabase secrets set \
  VAPID_PUBLIC_KEY="BJpO7ogp6RqdYwLq54juoXcoOKvtb9CadONVbxtVhISD276tCj9Ym5ivZ17_4_gzL-g9Rjp-19G4ookVCcx4DKA" \
  VAPID_PRIVATE_KEY="<kunci privat VAPID proyek>" \
  VAPID_SUBJECT="https://github.com/chrstbell/catetin"
supabase functions deploy notify-threshold
```

Subscription browser disimpan di tabel `devices` yang sudah ada (`platform = 'web'`), jadi tidak perlu migrasi SQL baru. Setelah deploy, buka Catetin → **Lainnya → Notifikasi**, aktifkan sakelarnya, dan izinkan notifikasi. Di iPhone/iPad, pasang dulu ke layar utama lewat Safari (iOS 16.4+), lalu aktifkan dari menu yang sama.

---

## Build & uji lokal

Prasyarat: Flutter SDK (versi yang dipakai proyek: `3.47.5`, channel stable).

```powershell
cd PWA
flutter pub get
flutter analyze
flutter test
```

Build release web (disarankan untuk menguji PWA/service worker, karena `flutter run` mode debug tidak menguji alur pemasangan):

```powershell
# base-href "/" supaya gampang diuji dengan server statis biasa
flutter build web --release --no-web-resources-cdn `
  --dart-define=SUPABASE_URL="https://<project-ref>.supabase.co" `
  --dart-define=SUPABASE_ANON_KEY="<anon-key>"
cd build\web
python -m http.server 8099
```

Buka `http://localhost:8099/`. Untuk meniru GitHub Pages (subpath `/catetin/`), build dengan `--base-href "/catetin/"` dan sajikan `build/web` pada path tersebut.

Catatan pengujian lokal:

- Daftarkan `http://localhost:8099/` (atau `http://localhost:8099/catetin/`) di Supabase **Redirect URLs** agar login Google lokal bekerja, dan di Google Cloud **Authorized JavaScript origins**.
- Service worker hanya aktif di `https://` atau `localhost`. Kalau cache lama terasa mengganggu saat pengembangan, buka DevTools → Application → Storage → Clear site data.
- Tanpa `--dart-define` Supabase, aplikasi akan menampilkan layar pengaturan (sama seperti aplikasi Android).

---

## Cara kerja singkat versi web

- **Entry point**: `lib/main.dart`. Inisialisasi Firebase/notifikasi lokal dilewati di web (`kIsWeb`); notifikasi web memakai Web Push.
- **Tema & layout**: `lib/app.dart` membatasi lebar konten maksimal 560dp di tengah saat dibuka di layar lebar, supaya proporsinya tetap seperti aplikasi ponsel.
- **Login Google**: `lib/features/auth/login_screen.dart` + `lib/data/repositories/auth_repository.dart`. Hanya tampil di web (`kIsWeb`) dan hanya jika `/auth/v1/settings` Supabase menunjukkan provider `google` aktif. Redirect OAuth memakai `${Uri.base.origin}${Uri.base.path}` supaya kembali ke `/catetin/` dengan benar.
- **Pemisahan kode Android vs web**:
  - `lib/core/update_service.dart` → `update_service_io.dart` (Android) / `update_service_stub.dart` (web)
  - `lib/core/storage_info.dart` → `storage_service_io.dart` / `storage_service_stub.dart`
  - `lib/data/local/widget_service.dart` → `widget_service_io.dart` / `widget_service_stub.dart`
  - `lib/data/notifications/push_service.dart` → `push_service_io.dart` (Android) / `push_service_web.dart` (web)
  - `lib/core/pwa_service.dart` → `pwa_service_stub.dart` (Android) / `pwa_service_web.dart` (web, jembatan ke `window.catetinPwa` di `web/index.html`)
  - Plugin Android-only (`home_widget`, `dart:io`, dsb.) tidak pernah di-import di build web.
- **PWA**:
  - `web/index.html`: meta iOS, `theme-color` terang/gelap, splash screen, helper `window.catetinPwa` (install prompt, standalone, reload), `push_bridge.js` (berlangganan Web Push), dan registrasi service worker.
  - `web/manifest.json`: nama, ikon 192/512 + maskable, mode standalone, orientasi portrait.
  - `web/sw.js`: service worker. Cache berisi shell aplikasi + font + CanvasKit (varian sesuai browser), berkas inti diambil network-first supaya pembaruan cepat terlihat, aset lain cache-first. Nama cache memakai `BUILD_ID` yang diisi SHA commit saat deploy, jadi rilis baru tidak memakai cache lama. Juga menangani event `push` dan klik notifikasi.
  - `web/flutter_bootstrap.js`: memuat aplikasi tanpa service worker bawaan Flutter (supaya tidak bentrok dengan `sw.js`).
  - Build memakai `--no-web-resources-cdn` agar CanvasKit & resource disajikan dari origin sendiri, sehingga bisa di-cache untuk mode offline.
  - **Catatan rilis**: `lib/core/changelog.dart` menampilkan 3 versi terbaru secara default; versi lain bisa ditampilkan/disembunyikan lewat tombol di halaman Pembaruan.

### Memelihara salinan web

Karena folder ini salinan mandiri dari kode aplikasi, jika suatu saat fitur aplikasi Android di root repo diubah/ditambah, salin perubahan yang relevan ke `PWA/lib` (dan `PWA/test` bila perlu). Perubahan khusus web cukup dilakukan di sini dan tidak menyentuh aplikasi Android.

---

## Batasan saat ini

- Notifikasi Web Push butuh setup secret VAPID & deploy ulang Edge Function `notify-threshold` sekali (lihat bagian Setup notifikasi Web Push); di iPhone/iPad Web Push butuh iOS 16.4+ dan PWA yang sudah dipasang ke layar utama.
- Widget homescreen Android tidak tersedia di web.
- Pemasangan di iOS harus manual lewat Safari (Share → Add to Home Screen); tidak ada dialog instalasi otomatis seperti Android/Chrome.
- Mode offline membutuhkan satu kali kunjungan online agar service worker selesai memasang cache, dan data transaksi tetap membutuhkan koneksi ke Supabase.
