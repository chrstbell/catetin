import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_theme.dart';
import '../../core/storage_info.dart';
import '../../shared/widgets/confirm_dialog.dart';

/// Halaman penyimpanan: ukuran data, cache, dan APK yang benar-benar
/// terpakai di HP, lengkap dengan tombol bersihkan.
class StorageScreen extends StatefulWidget {
  const StorageScreen({super.key});

  @override
  State<StorageScreen> createState() => _StorageScreenState();
}

class _StorageScreenState extends State<StorageScreen> {
  AppStorageInfo? _info;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final info = await StorageService.measure();
    if (!mounted) return;
    setState(() {
      _info = info;
      _loading = false;
    });
  }

  Future<void> _reload() async {
    setState(() => _loading = true);
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final info = _info;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _reload,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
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
                  'Penyimpanan',
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.2,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              if (info == null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 60),
                  child: Center(
                    child: Text(
                      _loading ? 'Menghitung ukuran...' : 'Ukuran tidak tersedia.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _UsageHeadline(info: info),
                ),
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: _UsageBar(info: info),
                ),
                const SizedBox(height: 26),
                const _SectionLabel('Rincian pemakaian'),
                _StorageRow(
                  icon: Icons.cleaning_services_rounded,
                  title: 'Cache',
                  caption: 'File sementara, aman dibersihkan.',
                  sizeLabel: info.cacheLabel,
                  fraction: info.fractionOf(info.cacheBytes),
                  accent: theme.colorScheme.tertiary,
                  onDelete: () => _clearCache(info),
                ),
                _StorageRow(
                  icon: Icons.folder_rounded,
                  title: 'Data aplikasi',
                  caption: 'Pengaturan, sesi login, dan antrean offline.',
                  sizeLabel: info.dataLabel,
                  fraction: info.fractionOf(info.dataBytes),
                  accent: theme.colorScheme.secondary,
                  onDelete: () => _clearData(),
                ),
                _StorageRow(
                  icon: Icons.android_rounded,
                  title: 'Aplikasi (APK)',
                  caption: 'Terhapus otomatis saat aplikasi dicopot.',
                  sizeLabel: info.appLabel,
                  fraction: info.fractionOf(info.appBytes),
                  accent: theme.colorScheme.primary,
                ),
                const SizedBox(height: 24),
                _InfoNote(
                  text:
                      'Cache boleh dihapus kapan saja tanpa mengubah data. '
                      'Menghapus data aplikasi akan mengeluarkan kamu dari '
                      'akun dan mereset pengaturan di HP ini. Transaksi '
                      'yang sudah tersimpan di server tetap aman.',
                ),
                const SizedBox(height: 10),
                Center(
                  child: TextButton.icon(
                    onPressed: _loading ? null : _reload,
                    icon: const Icon(Icons.refresh_rounded, size: 18),
                    label: const Text('Hitung ulang'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _clearCache(AppStorageInfo info) async {
    final messenger = ScaffoldMessenger.of(context);
    final freed = await StorageService.clearCache();
    if (!mounted) return;
    _reload();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          freed > 0
              ? 'Cache ${formatStorageSize(freed)} berhasil dibersihkan.'
              : 'Cache sudah bersih.',
        ),
      ),
    );
  }

  Future<void> _clearData() async {
    final confirmed = await confirmAction(
      context,
      title: 'Hapus data aplikasi?',
      message:
          'Semua pengaturan, sesi login, dan antrean offline di HP ini akan '
          'dihapus, lalu aplikasi dimulai ulang. Transaksi yang sudah '
          'tersimpan di server tetap aman.',
      confirmLabel: 'Hapus data',
    );
    if (!confirmed || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    final cleared = await StorageService.clearData();
    if (!cleared && mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menghapus data aplikasi.')),
      );
    }
  }
}

class _UsageHeadline extends StatelessWidget {
  const _UsageHeadline({required this.info});

  final AppStorageInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: info.totalLabel,
                  style: theme.textTheme.displaySmall?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.2,
                  ),
                ),
                TextSpan(
                  text: ' terpakai',
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              'Total',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              info.deviceTotalLabel,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _UsageBar extends StatelessWidget {
  const _UsageBar({required this.info});

  final AppStorageInfo info;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final total = info.totalBytes;
    int flex(int bytes) => bytes <= 0 || total == 0
        ? 0
        : (bytes * 1000 / total).round().clamp(1, 1000);

    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: SizedBox(
        height: 16,
        child: ColoredBox(
          color: scheme.surfaceContainerHighest,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (info.dataBytes > 0)
                Expanded(
                  flex: flex(info.dataBytes),
                  child: ColoredBox(color: scheme.secondary),
                ),
              if (info.cacheBytes > 0)
                Expanded(
                  flex: flex(info.cacheBytes),
                  child: ColoredBox(color: scheme.tertiary),
                ),
              if (info.appBytes > 0)
                Expanded(
                  flex: flex(info.appBytes),
                  child: ColoredBox(color: scheme.primary),
                ),
            ],
          ),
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
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 6),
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

class _StorageRow extends StatelessWidget {
  const _StorageRow({
    required this.icon,
    required this.title,
    required this.caption,
    required this.sizeLabel,
    required this.fraction,
    required this.accent,
    this.onDelete,
  });

  final IconData icon;
  final String title;
  final String caption;
  final String sizeLabel;
  final double fraction;
  final Color accent;
  final Future<void> Function()? onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 34,
            child: Padding(
              padding: const EdgeInsets.only(top: 10),
              child: Icon(icon, size: 22, color: accent),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      sizeLabel,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  caption,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: fraction,
                    minHeight: 5,
                    color: accent,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          SizedBox(
            width: 42,
            child: onDelete == null
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Icon(
                      Icons.lock_outline_rounded,
                      size: 19,
                      color: theme.colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                  )
                : IconButton(
                    tooltip: 'Hapus $title',
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: title == 'Data aplikasi'
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _InfoNote extends StatelessWidget {
  const _InfoNote({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final systemTint = AppTheme.usesSystemTint(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: systemTint
            ? theme.colorScheme.primaryContainer
            : AppPalette.blueTint,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 18,
            color: systemTint
                ? theme.colorScheme.onPrimaryContainer
                : AppPalette.blueInk,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              text,
              style: theme.textTheme.bodySmall?.copyWith(
                color: systemTint
                    ? theme.colorScheme.onPrimaryContainer
                    : AppPalette.blueInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
