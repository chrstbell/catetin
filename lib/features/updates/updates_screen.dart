import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_theme.dart';
import '../../core/changelog.dart';
import '../../core/update_service.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/update_prompt.dart';

/// Halaman pembaruan: opsi pemeriksaan otomatis, tombol periksa manual,
/// dan catatan rilis tiap versi.
class UpdatesScreen extends ConsumerStatefulWidget {
  const UpdatesScreen({super.key});

  @override
  ConsumerState<UpdatesScreen> createState() => _UpdatesScreenState();
}

class _UpdatesScreenState extends ConsumerState<UpdatesScreen> {
  static const int _visibleReleaseCount = 3;
  bool _showAllReleases = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final autoCheck = ref.watch(autoUpdateCheckProvider);
    final notify = ref.watch(updateNotifyProvider);
    final visibleNotes = _showAllReleases
        ? appReleaseNotes
        : appReleaseNotes.take(_visibleReleaseCount).toList();
    final hiddenCount = appReleaseNotes.length - visibleNotes.length;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(12, 6, 16, 32),
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                tooltip: 'Kembali',
                onPressed: () => context.pop(),
                icon: const Icon(Icons.arrow_back_rounded),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'Pembaruan',
                style: theme.textTheme.displaySmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.2,
                ),
              ),
            ),
            const SizedBox(height: 20),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) {
                final version = snapshot.data?.version ?? '—';
                final build = snapshot.data?.buildNumber ?? '';
                return _AppUpdateCard(version: version, buildNumber: build);
              },
            ),
            const SizedBox(height: 22),
            const _SectionLabel('Umum'),
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    secondary: const _TileIcon(
                      icon: Icons.autorenew_rounded,
                      background: AppPalette.blueSoft,
                      foreground: AppPalette.blue,
                    ),
                    title: const Text('Otomatis memeriksa pembaruan'),
                    subtitle: const Text(
                      'Cek versi baru setiap aplikasi dibuka.',
                    ),
                    value: autoCheck,
                    onChanged: (value) => ref
                        .read(autoUpdateCheckProvider.notifier)
                        .setEnabled(value),
                  ),
                  const Divider(height: 1, indent: 68),
                  SwitchListTile(
                    secondary: const _TileIcon(
                      icon: Icons.notifications_active_rounded,
                      background: AppPalette.lemonSoft,
                      foreground: AppPalette.lemonInk,
                    ),
                    title: const Text('Beri tahu kalau ada versi baru'),
                    subtitle: const Text(
                      'Tampilkan pemberitahuan begitu pembaruan tersedia.',
                    ),
                    value: notify,
                    onChanged: (value) => ref
                        .read(updateNotifyProvider.notifier)
                        .setEnabled(value),
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    leading: const _TileIcon(
                      icon: Icons.system_update_alt_rounded,
                      background: AppPalette.mintSoft,
                      foreground: AppPalette.mintInk,
                    ),
                    title: const Text('Periksa sekarang'),
                    subtitle: Text(
                      UpdateService.enabled
                          ? 'Cek manual ke server rilis.'
                          : 'Server rilis belum dihubungkan di build ini.',
                    ),
                    trailing: const Icon(Icons.refresh_rounded),
                    onTap: () => checkForUpdatesManually(context),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _SectionLabel('Catatan rilis'),
            for (final note in visibleNotes) ...[
              _ReleaseCard(note: note),
              const SizedBox(height: 10),
            ],
            if (appReleaseNotes.length > _visibleReleaseCount) ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () =>
                      setState(() => _showAllReleases = !_showAllReleases),
                  icon: Icon(
                    _showAllReleases
                        ? Icons.expand_less_rounded
                        : Icons.expand_more_rounded,
                  ),
                  label: Text(
                    _showAllReleases
                        ? 'Sembunyikan catatan rilis lainnya'
                        : 'Tampilkan $hiddenCount catatan rilis lainnya',
                  ),
                ),
              ),
              const SizedBox(height: 12),
            ],
            const SizedBox(height: 6),
            FutureBuilder<PackageInfo>(
              future: PackageInfo.fromPlatform(),
              builder: (context, snapshot) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  'Versi terpasang: Catetin '
                  '${snapshot.data?.version ?? '—'}.',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AppUpdateCard extends StatelessWidget {
  const _AppUpdateCard({required this.version, required this.buildNumber});

  final String version;
  final String buildNumber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final systemTint = AppTheme.usesSystemTint(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: systemTint
                    ? theme.colorScheme.primaryContainer
                    : AppPalette.blueSoft,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(
                Icons.verified_rounded,
                size: 28,
                color: systemTint
                    ? theme.colorScheme.onPrimaryContainer
                    : AppPalette.blue,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pembaruan aplikasi',
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Catatan rilis dan opsi pemasangan',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '· Diperbarui ke Catetin $version'
                    '${buildNumber.isEmpty ? '' : ' ($buildNumber)'}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReleaseCard extends StatelessWidget {
  const _ReleaseCard({required this.note});

  final ReleaseNote note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              runSpacing: 4,
              children: [
                Text(
                  'Versi ${note.version}',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    note.date,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            for (final item in note.items)
              Padding(
                padding: const EdgeInsets.only(bottom: 7),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: BoxDecoration(
                          color: theme.colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        item,
                        style: theme.textTheme.bodySmall?.copyWith(
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        label,
        style: theme.textTheme.labelLarge?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _TileIcon extends StatelessWidget {
  const _TileIcon({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(icon, color: foreground, size: 20),
    );
  }
}
