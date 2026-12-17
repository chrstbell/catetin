/// Ukuran penyimpanan aplikasi yang benar-benar terpakai di perangkat.
class AppStorageInfo {
  const AppStorageInfo({
    required this.appBytes,
    required this.dataBytes,
    required this.cacheBytes,
    this.deviceTotalBytes = 0,
  });

  const AppStorageInfo.empty()
    : appBytes = 0,
      dataBytes = 0,
      cacheBytes = 0,
      deviceTotalBytes = 0;

  /// Ukuran APK, data (pengaturan + database), dan cache aplikasi.
  final int appBytes;
  final int dataBytes;
  final int cacheBytes;

  /// Kapasitas total penyimpanan HP. Nol kalau tidak bisa dibaca.
  final int deviceTotalBytes;

  int get totalBytes => appBytes + dataBytes + cacheBytes;

  /// Contoh: `12,4 MB`.
  String get totalLabel => formatStorageSize(totalBytes);
  String get appLabel => formatStorageSize(appBytes);
  String get dataLabel => formatStorageSize(dataBytes);
  String get cacheLabel => formatStorageSize(cacheBytes);

  String get deviceTotalLabel =>
      deviceTotalBytes > 0 ? formatStorageSize(deviceTotalBytes) : '—';

  /// Porsi salah satu bagian terhadap total aplikasi (0..1).
  double fractionOf(int bytes) =>
      totalBytes == 0 ? 0 : (bytes / totalBytes).clamp(0, 1);

  /// Contoh: `Data 3,6 MB · Cache 0,7 MB · APK 8,1 MB`.
  String get breakdown =>
      'Data $dataLabel · Cache $cacheLabel · APK $appLabel';
}

/// `12345678` -> `11,8 MB`, `734003` -> `717 KB`.
String formatStorageSize(int bytes) {
  const kilobyte = 1024;
  const megabyte = kilobyte * 1024;
  const gigabyte = megabyte * 1024;
  String decimal(double value) =>
      value.toStringAsFixed(1).replaceAll('.', ',').replaceAll(',0', '');

  if (bytes >= gigabyte) return '${decimal(bytes / gigabyte)} GB';
  if (bytes >= megabyte) return '${decimal(bytes / megabyte)} MB';
  if (bytes >= kilobyte) return '${decimal(bytes / kilobyte)} KB';
  return '$bytes B';
}
