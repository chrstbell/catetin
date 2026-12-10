import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';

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
          deviceTotalBytes: (result['deviceTotal'] as num?)?.toInt() ?? 0,
        );
      }
    } on MissingPluginException {
      // Lanjut ke perkiraan lintas platform.
    } on PlatformException {
      // Lanjut ke perkiraan lintas platform.
    }
    return _measureFromDirectories();
  }

  /// Menghapus semua cache dan mengembalikan jumlah byte yang dibebaskan.
  static Future<int> clearCache() async {
    try {
      return await _channel.invokeMethod<int>('clearCache') ?? 0;
    } on MissingPluginException {
      return _clearCacheDirectories();
    } on PlatformException {
      return 0;
    }
  }

  /// Menghapus seluruh data lokal aplikasi. Di Android aplikasi akan
  /// dimulai ulang sendiri supaya semua pengaturan ikut bersih.
  static Future<bool> clearData() async {
    try {
      return await _channel.invokeMethod<bool>('clearData') ?? false;
    } on MissingPluginException {
      return false;
    } on PlatformException {
      return false;
    }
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

  static Future<int> _clearCacheDirectories() async {
    try {
      final directories = <Directory>[];
      for (final loader in <Future<Directory> Function()>[
        getApplicationCacheDirectory,
        getTemporaryDirectory,
      ]) {
        final directory = await loader();
        if (!directories.any((item) => item.path == directory.path)) {
          directories.add(directory);
        }
      }
      var freed = 0;
      for (final directory in directories) {
        freed += await _directoryBytes(directory);
        if (await directory.exists()) {
          for (final entity in directory.listSync()) {
            entity.deleteSync(recursive: true);
          }
        }
      }
      return freed;
    } catch (_) {
      return 0;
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
