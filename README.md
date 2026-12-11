<p align="center">
  <img src="docs/icon.png" width="112" alt="Ikon Catetin">
</p>

# Catetin

Aplikasi Android pencatat pengeluaran bulanan: catat pemasukan & pengeluaran, atur target hemat dan budget per kategori, bandingkan beberapa bulan sekaligus, dan pantau semuanya lewat widget homescreen.

Data disimpan di **Supabase** (PostgreSQL + Auth + Edge Function) sehingga bisa dipakai lintas perangkat. Aplikasi memakai **Flutter**, dan APK dirilis otomatis lewat **GitHub Actions**.

<p align="center">
  <img src="docs/screenshot-login.png" width="240" alt="Layar masuk Catetin">
  <img src="docs/screenshot-dashboard.png" width="240" alt="Dashboard Catetin">
  <img src="docs/screenshot-widget.png" width="240" alt="Widget homescreen Catetin">
</p>

## Fitur

- **Catat transaksi** pengeluaran/pemasukan dengan kategori, tanggal, dan catatan.
- **Kategori bebas**: tambah, ubah, pilih ikon & warna, arsipkan tanpa menghapus riwayat.
- **Dashboard bulanan**: total pengeluaran, pemasukan, selisih, sisa budget, dan "aman dibelanjakan per hari".
- **Target & budget**: target tabungan bulanan, batas pengeluaran bulanan, dan budget per kategori.
- **Bandingkan bulan**: pilih minimal 2 bulan (tanpa batas), lihat selisih nominal/persen, rincian per kategori, dan insight otomatis.
- **Grafik tren** 6 bulan terakhir.
- **Notifikasi push (FCM)** saat total pengeluaran bulan ini melewati total bulan sebelumnya.
- **Widget homescreen**: total pengeluaran bulan ini, pemasukan, progres target hemat, dan sisa budget; tersedia versi panjang 4x2 dan kotak persegi 2x2.
- **Offline-first**: transaksi saat offline masuk antrean lokal lalu dikirim otomatis ketika online.
- **Tema terang/gelap & Material You**: mode "Ikuti sistem" memakai warna wallpaper HP (Android 12+), sedangkan Terang/Gelap tetap memakai palet biru khas aplikasi.
- **Akun & keamanan**: ubah nama tampilan, email, dan kata sandi; perubahan email/kata sandi dikonfirmasi lewat kode OTP per digit.
- **Penyimpanan & pembaruan**: lihat rincian data/cache/APK, bersihkan cache, hapus data dengan konfirmasi, atur cek pembaruan otomatis, dan baca catatan rilis tiap versi.
- **Bahasa Indonesia & format Rupiah**.
- **RLS Supabase** — setiap pengguna hanya bisa mengakses datanya sendiri.

## Unduh APK

Buka tab **Releases** di repository GitHub ini, lalu unduh file `catetin-vX.Y.Z.apk` dari rilis terbaru. Izinkan "instal dari sumber tidak dikenal" saat diminta.

> Build publik memakai project Supabase milik pemilik repo. Kalau ingin data sendiri, ikuti panduan build di bawah.

## Tumpukan teknologi

| Bagian | Teknologi |
| --- | --- |
| Aplikasi | Flutter 3.47 / Dart 3.13, Material 3 |
| State | Riverpod 3 |
| Navigasi | go_router 18 |
| Database & Auth | Supabase (PostgreSQL, Auth email/password, Edge Functions) |
| Push | Firebase Cloud Messaging + flutter_local_notifications |
| Widget | `home_widget` + `AppWidgetProvider` native Android |
| Rilis | GitHub Actions → GitHub Releases |

---

## Setup Supabase

1. Buat project baru di [supabase.com](https://supabase.com).
2. Buka **SQL Editor**, lalu jalankan seluruh isi
   [`supabase/migrations/202612050001_init.sql`](supabase/migrations/202612050001_init.sql).
   File ini membuat tabel, RLS, trigger profil + kategori bawaan, dan RPC
   `available_months()`.
3. Di **Project Settings → API**, catat:
   - `Project URL` → `SUPABASE_URL`
   - `anon public key` (atau publishable key) → `SUPABASE_ANON_KEY`
4. Atur **Authentication → Providers → Email**:
   - Aktifkan email/password.
   - Kalau tidak ingin konfirmasi email saat daftar, matikan **Confirm email**.
5. (Opsional) **Authentication → URL Configuration**: isi Site URL dengan
   `io.supabase.catetin://login-callback` bila nanti menambah deep link.
6. **Ganti email & kata sandi dari dalam aplikasi** butuh dua template email:
   - **Authentication → Email Templates → Reauthentication**: biarkan
     `{{ .Token }}` di dalamnya (bawaan Supabase sudah berisi kode).
   - **Authentication → Email Templates → Change Email Address**: tambahkan
     `{{ .Token }}` ke isi email, misalnya
     `Kode konfirmasi email baru: {{ .Token }}`. Tanpa ini, email hanya
     berisi tautan dan kotak OTP tidak akan pernah menerima kode (tautan
     tetap bisa dipakai: buka tautannya, lalu kembali ke aplikasi).
   - Panjang kode mengikuti **Authentication → Providers → Email →
     Email OTP Length** (proyek ini **6 digit**, minimal 6). Kalau diubah,
     build ulang dengan `--dart-define=OTP_LENGTH=<jumlah digit>` supaya
     jumlah kotak OTP ikut menyesuaikan.
7. **Batas email bawaan Supabase hanya 2 email per jam per proyek**, jadi
   percobaan ganti email + ganti kata sandi berturut-turut bisa kena
   `429 / over_email_send_rate_limit`. Untuk pemakaian nyata, pasang
   **custom SMTP** (Resend, SendGrid, Brevo, dll.) di
   **Authentication → SMTP Settings**, lalu atur batasnya di
   **Authentication → Rate Limits**. Aplikasi juga memberi jeda 60 detik
   pada tombol kirim/kirim ulang untuk mencegah spam tak sengaja.

### Mengisi form custom SMTP

Nyalakan **Enable custom SMTP** di **Authentication → SMTP Settings**, lalu
isi sesuai penyedia. Contoh nilai yang sudah terbukti:

| Field | Gmail (paling cepat) | Resend | Brevo |
| --- | --- | --- | --- |
| Sender email | alamat Gmail kamu | `onboarding@resend.dev` saat tes | email yang diverifikasi di Brevo |
| Sender name | `Catetin` | `Catetin` | `Catetin` |
| Host | `smtp.gmail.com` | `smtp.resend.com` | `smtp-relay.brevo.com` |
| Port | `465` | `465` | `587` |
| Username | alamat Gmail penuh | `resend` | email login Brevo |
| Password | **App Password** 16 huruf | API key `re_...` | SMTP key Brevo |

Catatan per penyedia:

- **Gmail**: wajib aktifkan verifikasi 2 langkah dulu, lalu buat
  **App Password** di <https://myaccount.google.com/apppasswords>. Password
  Gmail biasa tidak bisa dipakai. Sender email harus sama dengan akun Gmail
  tersebut. Batas ±500 email/hari.
- **Resend**: daftar di <https://resend.com>, buat API key. Dengan
  `onboarding@resend.dev` email **hanya terkirim ke email pemilik akun
  Resend**; untuk semua pengguna, verifikasi domain sendiri lalu pakai
  alamat `no-reply@domainmu`.
- **Brevo**: daftar di <https://brevo.com>, verifikasi sender di
  **Senders & Domains**, lalu buat SMTP key di **SMTP & API**. Gratis
  ±300 email/hari.

Setelah disimpan, batas otomatis naik jadi **30 email/jam** (bisa diubah di
**Authentication → Rate Limits → Emails per hour**). Coba lagi OTP di
aplikasi; kalau email masuk ke Spam, tandai "Bukan spam" supaya pengiriman
berikutnya lancar. Kredensial SMTP hanya disimpan di dashboard Supabase —
jangan pernah dimasukkan ke aplikasi atau repo.

### Deploy Edge Function notifikasi

Fungsi `notify-threshold` menghitung total bulan berjalan vs bulan sebelumnya,
lalu mengirim FCM hanya sekali per bulan per pengguna.

```bash
supabase login
supabase link --project-ref <project-ref>
supabase functions deploy notify-threshold
```

Set secrets:

```bash
supabase secrets set FCM_SERVICE_ACCOUNT="$(cat service-account.json)"
# opsional, untuk Database Webhook:
supabase secrets set WEBHOOK_SECRET="string-acak-panjang"
```

`SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, dan `SUPABASE_ANON_KEY` sudah
tersedia otomatis di runtime Edge Function.

Fungsi ini dipanggil otomatis oleh aplikasi setiap kali menyimpan pengeluaran.
Kalau ingin lebih andal, tambahkan **Database Webhook** di
**Database → Webhooks**:

- Table: `transactions`
- Events: `INSERT`
- URL: `https://<project-ref>.supabase.co/functions/v1/notify-threshold`
- HTTP Headers:
  - `Authorization: Bearer <anon-key>`
  - `x-webhook-secret: <WEBHOOK_SECRET>`

Fungsi mengabaikan transaksi pemasukan, mengabaikan pengiriman ganda, dan
menghapus token FCM yang sudah tidak valid.

### Setup Firebase (push notification)

Push bersifat opsional. Tanpa Firebase aplikasi tetap berjalan; hanya
notifikasi push yang tidak aktif.

1. Buat project di [Firebase Console](https://console.firebase.google.com).
2. Tambahkan aplikasi Android dengan package name:
   `com.catetin.app`.
3. Unduh `google-services.json`, letakkan di `android/app/google-services.json`.
   File ini **tidak di-commit**.
4. Di **Project Settings → Service accounts**, buat private key JSON. Isi file
   tersebut dipakai sebagai `FCM_SERVICE_ACCOUNT` untuk Edge Function.
5. Di Supabase, Edge Function memakai FCM HTTP v1, jadi tidak perlu server key
   lama.

Kalau `google-services.json` tidak ada, Gradle otomatis melewati plugin
`com.google.gms.google-services` (lihat `android/app/build.gradle.kts`).

Setelah file terpasang, build ulang APK dan login. Aplikasi akan meminta izin
notifikasi (Android 13+), mengambil token FCM, lalu menyimpannya ke tabel
`devices`. Untuk mengetes:

1. Pastikan ada baris baru di **Table Editor → devices** setelah login.
2. Catat pengeluaran bulan ini hingga melebihi total pengeluaran bulan lalu.
3. Edge Function `notify-threshold` mengirim notifikasi sekali per bulan;
   pengiriman tercatat di tabel `notification_log`.

Untuk tes cepat tanpa mengubah data, buka **Firebase Console → Messaging**,
pilih **Send test message**, lalu tempel token FCM dari tabel `devices`.

---

## Build lokal

Prasyarat: Flutter 3.47+, Android SDK, Java 17.

```bash
flutter pub get

# isi env.json dulu (contoh ada di env.example.json)
flutter build apk --release --dart-define-from-file=env.json \
  --dart-define=GITHUB_REPO=chrstbell/tracking-bulanan
```

`GITHUB_REPO` hanya perlu diisi kalau ingin fitur "Pembaruan aplikasi"
di dalam app aktif. Ganti `owner/repo` sesuai repository-mu.

APK ada di `build/app/outputs/flutter-apk/app-release.apk`.

Untuk development:

```bash
flutter run --dart-define=SUPABASE_URL=https://xxx.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOi...
```

Tanpa `SUPABASE_URL`/`SUPABASE_ANON_KEY`, aplikasi menampilkan layar panduan
konfigurasi alih-alih crash.

### Signing release

Buat keystore:

```bash
keytool -genkey -v -keystore upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Buat `android/key.properties`:

```properties
storePassword=...
keyPassword=...
keyAlias=upload
storeFile=upload-keystore.jks
```

Simpan keystore baik-baik. Tanpa keystore yang sama, APK baru tidak bisa
menggantikan APK lama sebagai update.

---

## Rilis otomatis lewat GitHub Actions

Workflow ada di [`.github/workflows/release.yml`](.github/workflows/release.yml).
Setiap push tag `v*` akan menjalankan analyze + test, membangun APK release, dan
membuat GitHub Release berisi APK. Workflow juga mengisi `GITHUB_REPO` otomatis,
jadi fitur pembaruan di dalam app langsung aktif.

Tambahkan **Settings → Secrets and variables → Actions**:

| Secret | Wajib | Isi |
| --- | --- | --- |
| `SUPABASE_URL` | ya | URL project Supabase |
| `SUPABASE_ANON_KEY` | ya | anon/publishable key |
| `GOOGLE_SERVICES_JSON` | tidak | isi file `google-services.json` |
| `ANDROID_KEYSTORE_BASE64` | disarankan | hasil `base64 -w0 upload-keystore.jks` |
| `ANDROID_KEYSTORE_PASSWORD` | disarankan | password keystore |
| `ANDROID_KEY_ALIAS` | disarankan | alias key |
| `ANDROID_KEY_PASSWORD` | disarankan | password key |

Di Windows, isi `ANDROID_KEYSTORE_BASE64` dengan hasil perintah ini (satu baris
panjang, tanpa spasi/enter):

```powershell
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\app\duit-release.jks"))
```

Di macOS/Linux: `base64 -w0 android/app/duit-release.jks`.

Buat rilis (tag harus sama dengan `version:` di `pubspec.yaml`, misalnya
versi `1.6.1+9` → tag `v1.6.1`):

```bash
git tag v1.6.1
git push origin v1.6.1
```

Atau jalankan workflow manual dari tab **Actions** (tanpa tag, hasilnya hanya
artefak, bukan Release).

### Rilis manual (tanpa Actions)

1. Build APK release seperti di bagian **Build lokal**.
2. Buka repository di GitHub → **Releases** → **Draft a new release**.
3. Buat tag baru (mis. `v1.6.1`), isi judul dan catatan rilis.
4. Unggah `app-release.apk` sebagai lampiran, lalu **Publish release**.
5. Pastikan APK ditandatangani dengan keystore yang sama setiap rilis supaya
   bisa dipasang sebagai pembaruan, bukan aplikasi baru.

---

## Supabase keep-alive

Supabase Free bisa mem-pause project setelah lama tidak ada aktivitas. Workflow
[`.github/workflows/supabase-keepalive.yml`](.github/workflows/supabase-keepalive.yml)
otomatis memanggil Auth API dan Database API **2 kali sehari** (08:00 dan
20:00 WIB) supaya project tetap aktif.

Workflow memakai secret yang sama seperti rilis:

- `SUPABASE_URL`
- `SUPABASE_ANON_KEY`

Bisa juga dijalankan manual dari tab **Actions → Supabase keep-alive → Run
workflow**. Jadwal GitHub Actions memakai UTC dan kadang bisa mundur beberapa
menit saat jam sibuk.

---

## Struktur singkat

```
lib/
  core/                 # env, tema, format Rupiah, util bulan, ikon kategori
  data/
    local/              # antrean offline + sinkronisasi widget
    models/             # Category, Txn, MonthlyGoal, CategoryBudget, MonthSummary
    notifications/      # FCM + notifikasi lokal
    repositories/       # Supabase & auth
  features/
    auth/ dashboard/ transactions/ compare/ goals/ categories/ settings/ shell/
  providers/            # seluruh graph Riverpod
  shared/               # widget bersama
  app_router.dart
  app.dart
  main.dart
supabase/
  migrations/           # skema + RLS + seed kategori
  functions/            # Edge Function notifikasi FCM
android/                # widget native, manifest, signing, Gradle
```

### Widget homescreen

Widget ditulis native di
`android/app/src/main/kotlin/com/catetin/app/CatetinWidgetProvider.kt`
(versi panjang 4x2) dan `CatetinWidgetSquareProvider.kt` (kotak persegi 2x2).
Data dikirim dari Flutter lewat `lib/data/local/widget_service.dart` dengan kunci
`duit_month`, `duit_spent`, `duit_spent_compact`, `duit_income`, `duit_goal`,
`duit_caption`, `duit_progress`.

Pasang lewat menu **Lainnya → Widget homescreen** (kalau launcher mendukung
pin otomatis), atau tambahkan manual dari daftar widget Android.

---

## Catatan keamanan

- Aplikasi hanya memakai **anon/publishable key**, bukan service role key.
- Semua tabel memakai RLS; pengguna hanya bisa membaca/menulis baris dengan
  `user_id = auth.uid()`.
- `FCM_SERVICE_ACCOUNT` hanya disimpan sebagai secret Edge Function, tidak pernah
  masuk aplikasi atau repository.
- `google-services.json`, `key.properties`, keystore, dan `env.json` sudah
  di-`.gitignore`.

## Roadmap ide

- Transaksi berulang otomatis (langganan, cicilan).
- Template transaksi cepat.
- Ekspor CSV / cetak laporan.
- Pencarian & filter lanjutan.
- Sinkronisasi realtime antar perangkat.
- Pengingat harian untuk mencatat.

## Lisensi

MIT — bebas dipakai dan dimodifikasi.
