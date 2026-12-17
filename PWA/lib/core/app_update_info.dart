/// Informasi rilis terbaru yang diunduh dari GitHub Releases.
class AppUpdateInfo {
  const AppUpdateInfo({
    required this.version,
    required this.notes,
    required this.apkUrl,
    required this.releaseUrl,
  });

  final String version;
  final String notes;
  final String apkUrl;
  final String releaseUrl;
}
