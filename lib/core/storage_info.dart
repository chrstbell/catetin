import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

/// Ukuran penyimpanan aplikasi yang benar-benar terpakai di perangkat.
class AppStorageInfo {
  const AppStorageInfo({
    required this.appBytes,
    required this.dataBytes,
    required this.cacheBytes,
  });

  const AppStorageInfo.empty()
    : appBytes = 0,
      dataBytes = 0,
      cacheBytes = 0;

  final int appBytes;
  final int dataBytes;
  final int cacheBytes;

  int get totalBytes => appBytes + dataBytes + cacheBytes;

  /// Contoh: `12,4 MB`.
  String get totalLabel => formatStorageSize(totalBytes);

  /// Contoh: `Aplikasi 8,1 MB · Data 3,6 MB · Cache 0,7 MB`.
  String get breakdown =>
      'Aplikasi ${formatStorageSize(appBytes)} · '
      'Data ${formatStorageSize(dataBytes)} · '
      'Cache ${formatStorageSize(cacheBytes)}';
}

class StorageService {
  const StorageService._();

  static const MethodChannel _channel = MethodChannel('duit_bulanan/storage');

  /// Membaca ukuran APK + data + cache aplikasi. Kalau kanal native tidak
  /// tersedia (mis. saat unit test), dipakai perkiraan dari folder aplikasi.
  static Future<AppStorageInfo> measure() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'appStorage',
      );
      if (result != null) {
        return AppStorageInfo(
          appBytes: (result['app'] as num?)?.toInt() ?? 0,
          dataBytes: (result['data'] as num?)?.toInt() ?? 0,
          cacheBytes: (result['cache'] as num?)?.toInt() ?? 0,
        );
      }
    } on MissingPluginException {
      // Lanjut ke perkiraan lintas platform.
    } on PlatformException {
      // Lanjut ke perkiraan lintas platform.
    }
    return _measureFromDirectories();
  }

  static Future<AppStorageInfo> _measureFromDirectories() async {
    try {
      final directories = <Directory>[];
      for (final loader in <Future<Directory> Function()>[
        getApplicationSupportDirectory,
        getApplicationDocumentsDirectory,
        getApplicationCacheDirectory,
        getTemporaryDirectory,
      ]) {
        final directory = await loader();
        if (!directories.any((item) => item.path == directory.path)) {
          directories.add(directory);
        }
      }
      var total = 0;
      for (final directory in directories) {
        total += await _directoryBytes(directory);
      }
      return AppStorageInfo(appBytes: 0, dataBytes: total, cacheBytes: 0);
    } catch (_) {
      return const AppStorageInfo.empty();
    }
  }

  static Future<int> _directoryBytes(Directory directory) async {
    if (!await directory.exists()) return 0;
    var total = 0;
    await for (final entity in directory.list(recursive: true)) {
      if (entity is File) {
        try {
          total += await entity.length();
        } catch (_) {
          // File bisa terhapus di tengah perhitungan.
        }
      }
    }
    return total;
  }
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
