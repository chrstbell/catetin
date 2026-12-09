import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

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

/// Pemeriksa dan pengunduh pembaruan APK langsung dari GitHub Releases.
///
/// Isi `owner/repo` saat build:
/// `flutter build apk --dart-define=GITHUB_REPO=owner/repo`
class UpdateService {
  const UpdateService._();

  static const String _repo = String.fromEnvironment('GITHUB_REPO');

  static const MethodChannel _channel = MethodChannel('duit_bulanan/update');

  /// Fitur pembaruan hanya aktif bila repositori rilis sudah dikonfigurasi.
  static bool get enabled => _repo.isNotEmpty;

  static Future<AppUpdateInfo?> check() async {
    if (!enabled) return null;
    final current = await PackageInfo.fromPlatform();
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(
        Uri.parse('https://api.github.com/repos/$_repo/releases/latest'),
      );
      request.headers.set(
        HttpHeaders.acceptHeader,
        'application/vnd.github+json',
      );
      request.headers.set(HttpHeaders.userAgentHeader, 'DuitBulanan');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) return null;
      final body = await response.transform(utf8.decoder).join();
      final json = jsonDecode(body) as Map<String, dynamic>;

      final tag = (json['tag_name'] as String? ?? '').trim();
      final version = tag.replaceFirst(RegExp('^v', caseSensitive: false), '');
      if (version.isEmpty || !_isNewer(version, current.version)) return null;

      final assets = json['assets'] as List<dynamic>? ?? const [];
      String? apkUrl;
      for (final asset in assets) {
        final map = asset as Map<String, dynamic>;
        final name = (map['name'] as String? ?? '').toLowerCase();
        final url = map['browser_download_url'] as String?;
        if (url != null && name.endsWith('.apk')) {
          apkUrl = url;
          break;
        }
      }
      if (apkUrl == null) return null;

      return AppUpdateInfo(
        version: version,
        notes: (json['body'] as String? ?? '').trim(),
        apkUrl: apkUrl,
        releaseUrl: json['html_url'] as String? ?? '',
      );
    } catch (_) {
      return null;
    } finally {
      client.close(force: true);
    }
  }

  static Future<File> download(
    AppUpdateInfo info, {
    void Function(double progress)? onProgress,
  }) async {
    final base = await getTemporaryDirectory();
    final directory = Directory('${base.path}/updates');
    await directory.create(recursive: true);
    final file = File('${directory.path}/duit-bulanan-${info.version}.apk');
    if (await file.exists()) await file.delete();

    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.getUrl(Uri.parse(info.apkUrl));
      request.headers.set(HttpHeaders.userAgentHeader, 'DuitBulanan');
      final response = await request.close();
      if (response.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final total = response.contentLength;
      final sink = file.openWrite();
      var received = 0;
      try {
        await for (final chunk in response) {
          sink.add(chunk);
          received += chunk.length;
          if (total > 0) onProgress?.call(received / total);
        }
      } finally {
        await sink.flush();
        await sink.close();
      }
      return file;
    } catch (_) {
      if (await file.exists()) await file.delete();
      rethrow;
    } finally {
      client.close(force: true);
    }
  }

  /// Apakah pengguna sudah mengizinkan pemasangan APK dari aplikasi ini.
  static Future<bool> canInstall() async {
    if (!Platform.isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>('canInstall') ?? true;
    } on MissingPluginException {
      return true;
    }
  }

  static Future<void> openInstallSettings() async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod<void>('openInstallSettings');
  }

  static Future<void> install(File apk) async {
    await _channel.invokeMethod<void>('installApk', {'path': apk.path});
  }

  static bool _isNewer(String candidate, String current) {
    int parse(String value) {
      final core = value.split('+').first.split('-').first;
      final parts = core.split('.');
      var result = 0;
      for (var index = 0; index < 3; index++) {
        final part = index < parts.length
            ? int.tryParse(parts[index].replaceAll(RegExp('[^0-9]'), '')) ?? 0
            : 0;
        result = result * 1000 + part;
      }
      return result;
    }

    return parse(candidate) > parse(current);
  }
}
