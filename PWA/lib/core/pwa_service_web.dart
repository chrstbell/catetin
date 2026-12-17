import 'dart:js_interop';

@JS('catetinPwa.standalone')
external bool get _standalone;

@JS('catetinPwa.canInstall')
external bool get _canInstall;

@JS('catetinPwa.install')
external JSPromise<JSBoolean> _install();

@JS('catetinPwa.reload')
external void _reload();

/// Jembatan ke helper PWA kecil di `web/index.html`.
class PwaService {
  const PwaService._();

  /// True kalau aplikasi dibuka dari ikon layar utama (mode standalone).
  static bool get isStandalone => _standalone;

  /// True kalau browser sudah menawarkan pemasangan (Chrome/Edge/Android).
  static bool get canInstall => _canInstall;

  /// Memunculkan dialog pemasangan bawaan browser.
  static Future<bool> promptInstall() async {
    try {
      final accepted = await _install().toDart;
      return accepted.toDart;
    } catch (_) {
      return false;
    }
  }

  /// Memuat ulang halaman untuk mengambil versi terbaru dari service worker.
  static void reloadApp() => _reload();
}
