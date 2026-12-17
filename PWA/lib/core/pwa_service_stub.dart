/// Versi non-web (Android dkk.): tidak ada pemasangan PWA.
class PwaService {
  const PwaService._();

  static bool get isStandalone => false;

  static bool get canInstall => false;

  static Future<bool> promptInstall() async => false;

  static void reloadApp() {}
}
