import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/app_theme.dart';
import '../../core/pwa_service.dart';
import '../../core/update_service.dart';

const String _promptedVersionKey = 'update_prompted_version';

/// Cek pembaruan diam-diam saat aplikasi dibuka dan tampilkan dialog hanya
/// sekali per versi rilis. [notify] dimatikan kalau pengguna tidak ingin
/// diberi tahu soal versi baru.
Future<void> autoCheckForUpdates(
  BuildContext context, {
  bool notify = true,
}) async {
  if (!UpdateService.enabled) return;
  final info = await UpdateService.check();
  if (info == null || !context.mounted || !notify) return;
  final prefs = await SharedPreferences.getInstance();
  if (prefs.getString(_promptedVersionKey) == info.version) return;
  await prefs.setString(_promptedVersionKey, info.version);
  if (!context.mounted) return;
  await showUpdatePrompt(context, info);
}

/// Dipanggil dari menu Setelan saat pengguna menekan "Periksa pembaruan".
Future<void> checkForUpdatesManually(BuildContext context) async {
  if (kIsWeb) {
    // Versi web diperbarui lewat service worker; muat ulang untuk mengambil
    // berkas terbaru.
    PwaService.reloadApp();
    return;
  }
  if (!UpdateService.enabled) {
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Pemeriksaan pembaruan belum aktif di build ini.',
        ),
      ),
    );
    return;
  }
  final messenger = ScaffoldMessenger.of(context);
  final info = await UpdateService.check();
  if (!context.mounted) return;
  if (info == null) {
    messenger.showSnackBar(
      const SnackBar(content: Text('Kamu sudah memakai versi terbaru.')),
    );
    return;
  }
  await showUpdatePrompt(context, info);
}

Future<void> showUpdatePrompt(
  BuildContext context,
  AppUpdateInfo info,
) async {
  final current = await PackageInfo.fromPlatform();
  if (!context.mounted) return;
  final notes = info.notes.isEmpty
      ? 'Perbaikan dan peningkatan terbaru untuk Catetin.'
      : info.notes;
  final accepted = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Pembaruan tersedia'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Versi ${info.version} sudah tersedia. Kamu memakai versi ${current.version}.',
            style: Theme.of(dialogContext).textTheme.bodyMedium,
          ),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppPalette.blueTint,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: SingleChildScrollView(
                  child: Text(
                    notes,
                    style: Theme.of(dialogContext).textTheme.bodySmall,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Nanti'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Perbarui'),
        ),
      ],
    ),
  );
  if (accepted != true || !context.mounted) return;
  await _downloadAndInstall(context, info);
}

Future<void> _downloadAndInstall(
  BuildContext context,
  AppUpdateInfo info,
) async {
  final allowed = await UpdateService.canInstall();
  if (!context.mounted) return;
  if (!allowed) {
    final goToSettings = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Izinkan pemasangan'),
        content: const Text(
          'Android perlu izin "Instal aplikasi tidak dikenal" untuk aplikasi '
          'ini sebelum pembaruan bisa dipasang.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Buka pengaturan'),
          ),
        ],
      ),
    );
    if (goToSettings == true) await UpdateService.openInstallSettings();
    return;
  }

  final progress = ValueNotifier<double>(0);
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => PopScope(
        canPop: false,
        child: AlertDialog(
          title: const Text('Mengunduh pembaruan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Tunggu sebentar, pembaruannya sedang diunduh.'),
              const SizedBox(height: 14),
              ValueListenableBuilder<double>(
                valueListenable: progress,
                builder: (context, value, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: value <= 0 ? null : value,
                        minHeight: 8,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      value <= 0
                          ? 'Menyiapkan unduhan...'
                          : '${(value * 100).clamp(0, 100).toStringAsFixed(0)}%',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  final navigator = Navigator.of(context, rootNavigator: true);
  final messenger = ScaffoldMessenger.of(context);
  try {
    final path = await UpdateService.download(
      info,
      onProgress: (value) => progress.value = value,
    );
    if (context.mounted) navigator.pop();
    await UpdateService.install(path);
  } catch (error) {
    if (context.mounted) navigator.pop();
    messenger.showSnackBar(
      SnackBar(content: Text('Gagal mengunduh pembaruan: $error')),
    );
  } finally {
    progress.dispose();
  }
}
