import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_widget/home_widget.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_theme.dart';
import '../../core/pwa_service.dart';
import '../../core/storage_info.dart';
import '../../data/local/widget_service.dart';
import '../../data/models/profile.dart';
import '../../data/notifications/push_service.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/confirm_dialog.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value;
    final themeMode = ref.watch(themeModeProvider);
    final pushEnabled = ref.watch(pushEnabledProvider);
    final pushAvailable = PushService.available;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
          children: [
            Row(
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppTheme.usesSystemTint(context)
                        ? theme.colorScheme.primaryContainer
                        : AppPalette.blueSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.tune_rounded,
                    color: AppTheme.usesSystemTint(context)
                        ? theme.colorScheme.onPrimaryContainer
                        : AppPalette.blue,
                    size: 23,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Lainnya',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 25,
                        ),
                      ),
                      Text(
                        'Atur sesuai seleramu',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _ProfileCard(
              profile: profile,
              onEdit: () => context.push('/account'),
            ),
            const SizedBox(height: 18),
            _SectionLabel(label: 'Preferensi'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const _TileIcon(
                      icon: Icons.palette_rounded,
                      background: AppPalette.lilacSoft,
                      foreground: AppPalette.lilac,
                    ),
                    title: const Text('Tema'),
                    subtitle: Text(_themeLabel(themeMode)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _pickTheme(context, ref, themeMode),
                  ),
                  const Divider(height: 1, indent: 68),
                  if (kIsWeb)
                    const SwitchListTile(
                      secondary: _TileIcon(
                        icon: Icons.notifications_active_rounded,
                        background: AppPalette.lemonSoft,
                        foreground: AppPalette.lemonInk,
                      ),
                      title: Text('Notifikasi'),
                      subtitle: Text('Menyusul untuk versi web.'),
                      value: false,
                      onChanged: null,
                    )
                  else
                    SwitchListTile(
                      secondary: const _TileIcon(
                        icon: Icons.notifications_active_rounded,
                        background: AppPalette.lemonSoft,
                        foreground: AppPalette.lemonInk,
                      ),
                      title: const Text('Notifikasi'),
                      subtitle: Text(
                        kIsWeb
                            ? (pushAvailable
                                  ? 'Kabar saat pengeluaran naik & budget hampir habis.'
                                  : 'Belum didukung di browser ini. Di iPhone, pasang dulu ke layar utama.')
                            : (PushService.firebaseReady
                                  ? 'Pengingat saat pengeluaran melewati batas atau budget hampir habis.'
                                  : 'Belum aktif. Pasang google-services.json saat build.'),
                      ),
                      value: pushEnabled && pushAvailable,
                      onChanged: pushAvailable
                          ? (value) async {
                              final messenger = ScaffoldMessenger.of(context);
                              final ok = await ref
                                  .read(pushEnabledProvider.notifier)
                                  .setEnabled(value);
                              if (!ok && value) {
                                final message = PushService.lastError.isNotEmpty
                                    ? PushService.lastError
                                    : 'Notifikasi belum bisa diaktifkan.';
                                messenger.showSnackBar(
                                  SnackBar(content: Text(message)),
                                );
                              }
                            }
                          : null,
                    ),
                  const Divider(height: 1, indent: 68),
                  if (kIsWeb)
                    ListTile(
                      leading: const _TileIcon(
                        icon: Icons.add_to_home_screen_rounded,
                        background: AppPalette.blueSoft,
                        foreground: AppPalette.blue,
                      ),
                      title: const Text('Pasang ke layar utama'),
                      subtitle: Text(
                        PwaService.isStandalone
                            ? 'Catetin sudah terpasang dan dibuka seperti aplikasi.'
                            : 'Buka Catetin seperti aplikasi, tanpa buka browser.',
                      ),
                      trailing: PwaService.isStandalone
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: AppPalette.mint,
                            )
                          : const Icon(Icons.chevron_right_rounded),
                      onTap: PwaService.isStandalone
                          ? null
                          : () => _installPwa(context),
                    )
                  else
                    ListTile(
                      leading: const _TileIcon(
                        icon: Icons.widgets_rounded,
                        background: AppPalette.blueSoft,
                        foreground: AppPalette.blue,
                      ),
                      title: const Text('Widget homescreen'),
                      subtitle: const Text(
                        'Versi panjang dan kotak persegi 2x2.',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _pinWidget(context),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionLabel(label: 'Kelola'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const _TileIcon(
                      icon: Icons.category_rounded,
                      background: AppPalette.peachSoft,
                      foreground: AppPalette.peachInk,
                    ),
                    title: const Text('Kategori'),
                    subtitle: const Text(
                      'Tambah, ubah, atau arsipkan kategori.',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/categories'),
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    leading: const _TileIcon(
                      icon: Icons.flag_rounded,
                      background: AppPalette.mintSoft,
                      foreground: AppPalette.mintInk,
                    ),
                    title: const Text('Target & budget'),
                    subtitle: const Text(
                      'Atur target hemat dan batas belanja.',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.go('/goals'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            _SectionLabel(label: 'Tentang'),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        'assets/branding/catetin_icon.png',
                        width: 40,
                        height: 40,
                        fit: BoxFit.cover,
                      ),
                    ),
                    title: const Text('Catetin'),
                    subtitle: const Text(
                      'Catat pengeluaran bulanan dan bandingkan tiap bulan.',
                    ),
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    leading: const _TileIcon(
                      icon: Icons.system_update_alt_rounded,
                      background: AppPalette.lilacSoft,
                      foreground: AppPalette.lilac,
                    ),
                    title: const Text('Pembaruan aplikasi'),
                    subtitle: FutureBuilder<PackageInfo>(
                      future: PackageInfo.fromPlatform(),
                      builder: (context, snapshot) => Text(
                        'Versi ${snapshot.data?.version ?? '—'} · '
                        '${kIsWeb ? 'catatan rilis & pembaruan otomatis' : 'catatan rilis & opsi pemasangan'}',
                      ),
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/updates'),
                  ),
                  const Divider(height: 1, indent: 68),
                  if (!kIsWeb) const _StorageTile(),
                ],
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              onPressed: () => _signOut(context, ref),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(
                  color: theme.colorScheme.error.withValues(alpha: 0.4),
                ),
              ),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Keluar dari akun'),
            ),
          ],
        ),
      ),
    );
  }

  String _themeLabel(ThemeMode mode) => switch (mode) {
    ThemeMode.light => 'Terang',
    ThemeMode.dark => 'Gelap',
    ThemeMode.system => 'Ikuti sistem',
  };

  Future<void> _pickTheme(
    BuildContext context,
    WidgetRef ref,
    ThemeMode current,
  ) async {
    final selected = await showModalBottomSheet<ThemeMode>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) => SafeArea(
        child: RadioGroup<ThemeMode>(
          groupValue: current,
          onChanged: (value) {
            if (value != null) Navigator.of(context).pop(value);
          },
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              ListTile(
                title: Text(
                  'Tema',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(
                  kIsWeb
                      ? 'Ikuti sistem: terang atau gelap mengikuti perangkatmu.'
                      : 'Ikuti sistem memakai warna wallpaper HP (Android 12+).',
                ),
              ),
              for (final mode in ThemeMode.values)
                RadioListTile<ThemeMode>(
                  value: mode,
                  title: Text(_themeLabel(mode)),
                ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
    if (selected != null) {
      await ref.read(themeModeProvider.notifier).setMode(selected);
    }
  }

  Future<void> _installPwa(BuildContext context) async {
    if (PwaService.canInstall) {
      final accepted = await PwaService.promptInstall();
      if (accepted && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catetin dipasang ke layar utama.')),
        );
      }
      return;
    }

    if (!context.mounted) return;
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Pasang ke layar utama',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  isIOS
                      ? 'Lewat Safari di iPhone/iPad:'
                      : 'Lewat menu browser yang kamu pakai:',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 14),
                if (isIOS) ...[
                  const _InstallStep(
                    index: 1,
                    text:
                        'Buka Catetin di Safari, lalu tekan tombol Bagikan '
                        '(kotak dengan panah ke atas).',
                  ),
                  const _InstallStep(
                    index: 2,
                    text: 'Pilih "Tambah ke Layar Utama".',
                  ),
                  const _InstallStep(
                    index: 3,
                    text:
                        'Tekan "Tambah". Ikon Catetin akan muncul di layar '
                        'utama seperti aplikasi biasa.',
                  ),
                ] else ...[
                  const _InstallStep(
                    index: 1,
                    text: 'Buka menu browser (biasanya tiga titik di kanan atas).',
                  ),
                  const _InstallStep(
                    index: 2,
                    text: 'Pilih "Instal aplikasi" atau "Tambahkan ke layar utama".',
                  ),
                  const _InstallStep(
                    index: 3,
                    text:
                        'Tekan "Instal". Ikon Catetin akan muncul di layar '
                        'utama seperti aplikasi biasa.',
                  ),
                ],
                const SizedBox(height: 8),
                Text(
                  'Data dan akunmu tetap sama dengan aplikasi Android.',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pinWidget(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final androidName = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            ListTile(
              title: Text(
                'Pilih widget',
                style: Theme.of(sheetContext).textTheme.titleMedium,
              ),
              subtitle: const Text(
                'Tambahkan ke homescreen lewat tombol pasang.',
              ),
            ),
            ListTile(
              leading: const _TileIcon(
                icon: Icons.view_agenda_rounded,
                background: AppPalette.blueSoft,
                foreground: AppPalette.blue,
              ),
              title: const Text('Ringkasan panjang'),
              subtitle: const Text(
                'Pengeluaran, pemasukan, target, dan budget.',
              ),
              onTap: () =>
                  Navigator.of(sheetContext).pop(WidgetService.androidProvider),
            ),
            ListTile(
              leading: const _TileIcon(
                icon: Icons.crop_square_rounded,
                background: AppPalette.mintSoft,
                foreground: AppPalette.mintInk,
              ),
              title: const Text('Kotak persegi'),
              subtitle: const Text(
                'Ukuran 2x2, total pengeluaran sekali lihat.',
              ),
              onTap: () =>
                  Navigator.of(sheetContext)
                      .pop(WidgetService.androidSquareProvider),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (androidName == null) return;

    try {
      final supported = await HomeWidget.isRequestPinWidgetSupported();
      if (supported != true) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text(
              'Launcher ini belum bisa memasang widget otomatis. '
              'Tambahkan manual dari daftar widget di homescreen.',
            ),
          ),
        );
        return;
      }
      await HomeWidget.requestPinWidget(androidName: androidName);
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal memasang widget: $error')),
      );
    }
  }

  Future<void> _signOut(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmAction(
      context,
      title: 'Keluar dari akun?',
      message: 'Kamu bisa masuk lagi kapan saja. Data tetap tersimpan.',
      confirmLabel: 'Keluar',
    );
    if (!confirmed) return;
    final client = ref.read(supabaseProvider);
    await PushService.disable(client);
    ref.invalidate(pushEnabledProvider);
    await WidgetService.clear();
    await ref.read(authRepositoryProvider).signOut();
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.onEdit});

  final Profile? profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final systemTint = AppTheme.usesSystemTint(context);
    final label = profile?.label ?? 'Pengguna';
    final initial = label.trim().isEmpty
        ? 'D'
        : label.trim().substring(0, 1).toUpperCase();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    color: systemTint
                        ? scheme.primaryContainer
                        : AppPalette.blueSoft,
                    borderRadius: BorderRadius.circular(19),
                    border: Border.all(
                      color: theme.colorScheme.surface,
                      width: 2,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    initial,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: systemTint
                          ? scheme.onPrimaryContainer
                          : AppPalette.blueInk,
                      fontSize: 24,
                    ),
                  ),
                ),
                Positioned(
                  right: -2,
                  bottom: -2,
                  child: Container(
                    width: 17,
                    height: 17,
                    decoration: BoxDecoration(
                      color: AppPalette.mint,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.surface,
                        width: 2.4,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    profile?.email ?? 'Tidak ada email',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Ubah akun',
              onPressed: onEdit,
              icon: const Icon(Icons.edit_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 0, 6, 8),
      child: Row(
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: AppTheme.usesSystemTint(context)
                  ? theme.colorScheme.primary
                  : AppPalette.blue,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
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

class _InstallStep extends StatelessWidget {
  const _InstallStep({required this.index, required this.text});

  final int index;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: theme.colorScheme.primaryContainer,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$index',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(text, style: theme.textTheme.bodySmall),
            ),
          ),
        ],
      ),
    );
  }
}

/// Menampilkan ukuran aplikasi + data + cache yang benar-benar terpakai
/// di penyimpanan HP, dihitung ulang saat ditekan.
class _StorageTile extends StatefulWidget {
  const _StorageTile();

  @override
  State<_StorageTile> createState() => _StorageTileState();
}

class _StorageTileState extends State<_StorageTile> {
  late Future<AppStorageInfo> _future;

  @override
  void initState() {
    super.initState();
    _future = StorageService.measure();
  }

  void _refresh() {
    setState(() => _future = StorageService.measure());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return FutureBuilder<AppStorageInfo>(
      future: _future,
      builder: (context, snapshot) {
        final info = snapshot.data;
        return ListTile(
          leading: const _TileIcon(
            icon: Icons.sd_storage_rounded,
            background: AppPalette.mintSoft,
            foreground: AppPalette.mintInk,
          ),
          title: const Text('Penyimpanan aplikasi'),
          subtitle: info == null
              ? const Text('Menghitung ukuran...')
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${info.totalLabel} terpakai di HP'),
                    Text(
                      info.breakdown,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () async {
            await context.push('/storage');
            if (mounted) _refresh();
          },
        );
      },
    );
  }
}
