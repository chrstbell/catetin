/// Catatan rilis yang tampil di halaman Pembaruan.
class ReleaseNote {
  const ReleaseNote({
    required this.version,
    required this.date,
    required this.items,
  });

  final String version;
  final String date;
  final List<String> items;
}

/// Urut dari versi terbaru. Perbarui daftar ini setiap kali versi naik.
const List<ReleaseNote> appReleaseNotes = [
  ReleaseNote(
    version: '1.7.0 (PWA)',
    date: '17 Desember 2026',
    items: [
      'Versi web Catetin hadir dengan notifikasi push: kabar saat pengeluaran bulan ini naik dari bulan lalu, dan pengingat saat budget hampir habis beserta sisa rupiahnya.',
      'Bisa dipasang ke layar utama iPhone/iPad lewat Safari dan Android lewat Chrome/Edge, lalu dipakai layar penuh seperti aplikasi.',
      'Tetap bisa dibuka saat offline dan otomatis memakai versi terbaru setiap kali dibuka.',
      'Catatan rilis kini menampilkan 3 versi terbaru; versi lainnya bisa disembunyikan atau ditampilkan lewat satu tombol.',
    ],
  ),
  ReleaseNote(
    version: '1.6.1',
    date: '11 Desember 2026',
    items: [
      'Kode verifikasi email kini 6 digit, lebih cepat diketik.',
      'Teks di seluruh aplikasi dirapikan supaya lebih enak dibaca.',
    ],
  ),
  ReleaseNote(
    version: '1.6.0',
    date: '11 Desember 2026',
    items: [
      'Nama baru: Catetin, lengkap dengan logo baru di ikon aplikasi, splash, halaman masuk, dan widget.',
      'Seluruh teks, judul aplikasi, notifikasi, dan widget memakai nama Catetin.',
    ],
  ),
  ReleaseNote(
    version: '1.5.1',
    date: '10 Desember 2026',
    items: [
      'Widget kotak kembali ke ukuran 2x2 dan kini benar-benar persegi, bukan persegi panjang.',
      'Tombol kirim ulang kode OTP diberi jeda 60 detik supaya tidak menabrak batas email Supabase.',
      'Pesan saat batas email tercapai kini menjelaskan cara mengatasinya.',
    ],
  ),
  ReleaseNote(
    version: '1.5.0',
    date: '10 Desember 2026',
    items: [
      'Halaman Penyimpanan baru: rincian data, cache, dan APK, bisa dibersihkan langsung.',
      'Hapus data aplikasi kini memakai konfirmasi karena akan mengeluarkan akun dan mereset pengaturan.',
      'Halaman Pembaruan baru dengan switch pemeriksaan otomatis dan pemberitahuan versi baru.',
      'Catatan rilis tiap versi kini bisa dibaca dari dalam aplikasi.',
    ],
  ),
  ReleaseNote(
    version: '1.4.0',
    date: '9 Desember 2026',
    items: [
      'Mode tema "Ikuti sistem" kini memakai warna wallpaper HP (Material You, Android 12+).',
      'Widget kotak ringkas diperkecil jadi 1x1.',
      'Ukuran penyimpanan aplikasi tampil nyata di halaman Lainnya.',
      'Halaman Akun baru: ubah nama, email, dan kata sandi dengan kode OTP per digit.',
      'Kredit "Dibuat dengan Flutter & Supabase" dihapus dari halaman Lainnya.',
    ],
  ),
  ReleaseNote(
    version: '1.3.0',
    date: '8 Desember 2026',
    items: [
      'Widget kotak 2x2 untuk total pengeluaran bulan ini.',
      'Perbaikan dialog ganti nama dan format selisih bulan.',
      'Pemeriksaan pembaruan langsung dari dalam aplikasi.',
    ],
  ),
  ReleaseNote(
    version: '1.2.0',
    date: '5 Desember 2026',
    items: [
      'Tema baru biru tulang dengan aksen lilac, mint, dan peach.',
      'Perbaikan tata letak dashboard di layar kecil.',
      'Panduan pengujian notifikasi FCM.',
    ],
  ),
  ReleaseNote(
    version: '1.1.0',
    date: '2 Desember 2026',
    items: [
      'Tampilan baru bergaya Aptivo dengan font Nunito.',
      'Perbaikan pemanggilan widget homescreen.',
      'Format selisih bulan lebih rapi.',
    ],
  ),
  ReleaseNote(
    version: '1.0.0',
    date: '1 Desember 2026',
    items: [
      'Rilis pertama: catat transaksi, kategori bebas, dashboard bulanan.',
      'Target & budget, bandingkan bulan, dan grafik tren 6 bulan.',
      'Widget homescreen, antrean offline, dan notifikasi push.',
    ],
  ),
];
