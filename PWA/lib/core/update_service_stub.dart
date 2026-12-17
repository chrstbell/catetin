// Pemeriksa pembaruan untuk platform tanpa APK (web/PWA).
//
// Versi web selalu diperbarui otomatis lewat service worker saat dibuka,
// jadi semua pemeriksaan unduhan dimatikan.
import 'app_update_info.dart';

class UpdateService {
  const UpdateService._();

  static bool get enabled => false;

  static Future<AppUpdateInfo?> check() async => null;

  static Future<String> download(
    AppUpdateInfo info, {
    void Function(double progress)? onProgress,
  }) async {
    throw UnsupportedError('Pembaruan APK tidak tersedia di versi web.');
  }

  static Future<bool> canInstall() async => false;

  static Future<void> openInstallSettings() async {}

  static Future<void> install(String path) async {}
}
