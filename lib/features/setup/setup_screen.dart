import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../shared/widgets/blob_mascot.dart';

/// Ditampilkan kalau aplikasi di-build tanpa kredensial Supabase.
class SetupRequiredApp extends StatelessWidget {
  const SetupRequiredApp({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Duit Bulanan',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: _SetupBody(message: message),
    );
  }
}

/// Dipisah supaya `Theme.of(context)` membaca tema dari [MaterialApp] di atas,
/// bukan tema bawaan framework.
class _SetupBody extends StatelessWidget {
  const _SetupBody({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const SizedBox(height: 24),
            Center(
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 104,
                    height: 104,
                    decoration: const BoxDecoration(
                      color: AppPalette.blueSoft,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const BlobMascot(
                    size: 92,
                    color: AppPalette.blue,
                    ink: AppPalette.navy,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Konfigurasi Supabase',
              textAlign: TextAlign.center,
              style: theme.textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              'Aplikasi ini butuh URL dan anon key Supabase saat build. '
              'Kalau kamu memakai APK dari GitHub Releases, hubungi pemilik '
              'build atau bangun sendiri dengan perintah di bawah.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: scheme.errorContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  message!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onErrorContainer,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 24),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const SelectableText(
                'flutter build apk --release \\\n'
                '  --dart-define=SUPABASE_URL=https://xxxx.supabase.co \\\n'
                '  --dart-define=SUPABASE_ANON_KEY=eyJhbGciOi...',
                style: TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Panduan lengkap ada di README repository: setup tabel, '
              'Edge Function notifikasi, Firebase, dan GitHub Actions.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
