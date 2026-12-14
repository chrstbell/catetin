<div align="center">

<img src="docs/icon.png" width="120" alt="Ikon Catetin">

<h1>Catetin</h1>

**Catat kecilnya, biar bulannya tenang.**

Aplikasi Android pencatat pengeluaran bulanan yang rapi, ringan, dan enak dipakai.

<br>

<a href="https://github.com/chrstbell/catetin/releases/latest"><img src="https://img.shields.io/github/v/release/chrstbell/catetin?style=for-the-badge&label=Unduh%20APK&color=4674fd&logo=android&logoColor=white" alt="Unduh APK versi terbaru"></a>
<a href="https://github.com/chrstbell/catetin/releases"><img src="https://img.shields.io/github/downloads/chrstbell/catetin/total?style=for-the-badge&labelColor=0d1117" alt="Total unduhan"></a>
<a href="https://github.com/chrstbell/catetin/blob/main/LICENSE"><img src="https://img.shields.io/github/license/chrstbell/catetin?style=for-the-badge&labelColor=0d1117" alt="Lisensi MIT"></a>

<sub>Android 7+ · gratis · pembaruan dari dalam aplikasi</sub>

</div>

<br>

<div align="center">

<img src="docs/screenshot-login.png" width="230" alt="Layar masuk Catetin">
<img src="docs/screenshot-dashboard.png" width="230" alt="Dashboard Catetin">

<br><br>

<img src="docs/screenshot-widget-card.png" width="420" alt="Widget homescreen Catetin">

</div>

<br>

<div align="center">

<h2>Unduh</h2>

<p><sub>Versi terbaru untuk Android 7 ke atas</sub></p>

<p>
  <a href="https://github.com/chrstbell/catetin/releases/latest">
    <img src="https://img.shields.io/github/v/release/chrstbell/catetin?style=for-the-badge&label=Unduh%20APK&color=4674fd&logo=android&logoColor=white" alt="Unduh APK">
  </a>
</p>

<p><sub>atau buka <a href="https://github.com/chrstbell/catetin/releases">semua rilis</a> untuk melihat catatan versi</sub></p>

</div>

**Cara pasang**

1. Tekan tombol **Unduh APK** di atas.
2. Unduh file `catetin-....apk`.
3. Saat diminta, izinkan **"Instal aplikasi tidak dikenal"**.
4. Buka Catetin, lalu daftar dengan email dan kata sandi.

> [!NOTE]
> Build publik memakai project Supabase milik pemilik repo, jadi kamu bisa
> langsung mendaftar tanpa mengatur apa pun. Kalau ingin memakai database
> sendiri, ikuti [panduan developer](docs/DEVELOPMENT.md).

<br>

<div align="center">

<h2>Fitur</h2>

</div>

- **Catat transaksi** pemasukan dan pengeluaran dengan kategori, tanggal, dan catatan.
- **Kategori bebas** — tambah, ubah, pilih ikon dan warna, arsipkan tanpa menghapus riwayat.
- **Dashboard bulanan** — total pengeluaran, pemasukan, selisih, sisa budget, dan angka "aman dibelanjakan per hari".
- **Target dan budget** — target tabungan bulanan, batas pengeluaran, dan budget per kategori.
- **Bandingkan bulan** — pilih dua bulan atau lebih, lihat selisih nominal/persen, rincian per kategori, dan insight otomatis.
- **Grafik tren** enam bulan terakhir.
- **Widget homescreen** — versi panjang 4x2 dan kotak persegi 2x2.
- **Notifikasi push** saat pengeluaran bulan ini melewati total bulan sebelumnya.
- **Offline-first** — transaksi tetap tercatat saat sinyal hilang, lalu dikirim otomatis ketika online.
- **Tema terang, gelap, dan Material You** — ikuti warna wallpaper HP di Android 12+.
- **Akun dan keamanan** — ubah nama, email, dan kata sandi dengan konfirmasi kode OTP.
- **Bahasa Indonesia** dengan format Rupiah.

<br>

<div align="center">

<h2>Pertanyaan umum</h2>

</div>

<details>
<summary><b>Apakah datanya aman?</b></summary>
<p>Data disimpan di Supabase dengan Row Level Security. Setiap akun hanya bisa membaca dan menulis datanya sendiri. Aplikasi cuma memakai publishable key, bukan service key.</p>
</details>

<details>
<summary><b>Apakah butuh internet?</b></summary>
<p>Tidak selalu. Transaksi yang dibuat saat offline masuk antrean lokal dan dikirim otomatis ketika koneksi kembali.</p>
</details>

<details>
<summary><b>Bagaimana cara memperbarui aplikasi?</b></summary>
<p>Buka menu <b>Lainnya → Pembaruan aplikasi</b> di dalam Catetin. Kalau ada versi baru, aplikasi menawarkan unduhan dan pemasangan langsung.</p>
</details>

<details>
<summary><b>Kenapa APK tidak bisa dipasang?</b></summary>
<p>Biasanya karena di HP masih ada Catetin versi lama dengan tanda tangan berbeda. Hapus dulu aplikasi lamanya, lalu pasang APK dari rilis terbaru. Data di Supabase tetap aman.</p>
</details>

<details>
<summary><b>Apakah ini open source?</b></summary>
<p>Ya, kode tersedia di repository ini dengan lisensi MIT. Panduan build ada di <a href="docs/DEVELOPMENT.md">docs/DEVELOPMENT.md</a>.</p>
</details>

<br>

<div align="center">

<h2>Untuk developer</h2>

<p>Ingin build sendiri, mengubah kode, atau mengatur Supabase dan notifikasi?</p>

<p>Semua langkahnya ada di <a href="docs/DEVELOPMENT.md"><b>docs/DEVELOPMENT.md</b></a>.</p>

<p>
  <a href="https://github.com/chrstbell/catetin/actions"><img src="https://img.shields.io/badge/Actions-Lihat-2088FF?style=flat-square&logo=githubactions&logoColor=white" alt="GitHub Actions"></a>
  <a href="https://github.com/chrstbell/catetin/releases"><img src="https://img.shields.io/badge/Releases-Lihat-4674fd?style=flat-square&logo=github&logoColor=white" alt="Releases"></a>
  <a href="https://github.com/chrstbell/catetin/issues"><img src="https://img.shields.io/badge/Issues-Lapor-181717?style=flat-square&logo=github&logoColor=white" alt="Issues"></a>
</p>

</div>

<br>

---

<div align="center">

<sub>Dibuat dengan Flutter · Data oleh Supabase · Dirilis lewat GitHub Actions</sub>

<br><br>

<b>Catetin — catat kecilnya, biar bulannya tenang.</b>

</div>
