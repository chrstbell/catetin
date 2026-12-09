import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_widget/home_widget.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/app_theme.dart';
import '../../data/local/widget_service.dart';
import '../../data/models/profile.dart';
import '../../data/notifications/push_service.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/update_prompt.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final profile = ref.watch(profileProvider).value;
    final themeMode = ref.watch(themeModeProvider);
    final pushEnabled = ref.watch(pushEnabledProvider);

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
                    color: AppPalette.blueSoft,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.tune_rounded,
                    color: AppPalette.blue,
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
                        'Atur aplikasi sesuai seleramu',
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
              onEdit: () => _editName(context, ref, profile),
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
                  SwitchListTile(
                    secondary: const _TileIcon(
                      icon: Icons.notifications_active_rounded,
                      background: AppPalette.lemonSoft,
                      foreground: AppPalette.lemonInk,
                    ),
                    title: const Text('Notifikasi'),
                    subtitle: Text(
                      PushService.firebaseReady
                          ? 'Pengingat saat pengeluaran melewati batas.'
                          : 'Belum aktif. Pasang google-services.json saat build.',
                    ),
                    value: pushEnabled && PushService.firebaseReady,
                    onChanged: PushService.firebaseReady
                        ? (value) => ref
                              .read(pushEnabledProvider.notifier)
                              .setEnabled(value)
                        : null,
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    leading: const _TileIcon(
                      icon: Icons.widgets_rounded,
                      background: AppPalette.blueSoft,
                      foreground: AppPalette.blue,
                    ),
                    title: const Text('Widget homescreen'),
                    subtitle: const Text(
                      'Versi panjang dan versi kotak ringkas.',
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
                    leading: const _TileIcon(
                      icon: Icons.info_rounded,
                      background: AppPalette.blueSoft,
                      foreground: AppPalette.blue,
                    ),
                    title: const Text('Duit Bulanan'),
                    subtitle: const Text(
                      'Pencatat pengeluaran bulanan dengan pembanding antar bulan.',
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
                        'Versi ${snapshot.data?.version ?? '—'} · periksa sekarang',
                      ),
                    ),
                    trailing: const Icon(Icons.refresh_rounded),
                    onTap: () => checkForUpdatesManually(context),
                  ),
                  const Divider(height: 1, indent: 68),
                  ListTile(
                    leading: const _TileIcon(
                      icon: Icons.storage_rounded,
                      background: AppPalette.mintSoft,
                      foreground: AppPalette.mintInk,
                    ),
                    title: const Text('Penyimpanan'),
                    subtitle: const Text(
                      'Supabase · data terisolasi per pengguna',
                    ),
                  ),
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
            const SizedBox(height: 10),
            Center(
              child: Text(
                'Dibuat dengan Flutter & Supabase',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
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
              subtitle: const Text('Pengeluaran, pemasukan, target, dan budget.'),
              onTap: () =>
                  Navigator.of(sheetContext).pop(WidgetService.androidProvider),
            ),
            ListTile(
              leading: const _TileIcon(
                icon: Icons.crop_square_rounded,
                background: AppPalette.mintSoft,
                foreground: AppPalette.mintInk,
              ),
              title: const Text('Kotak ringkas'),
              subtitle: const Text('2x2, cukup total pengeluaran dan sisa.'),
              onTap: () => Navigator.of(
                sheetContext,
              ).pop(WidgetService.androidSquareProvider),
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
              'Launcher ini belum mendukung pemasangan widget otomatis. '
              'Tambahkan manual dari daftar widget homescreen.',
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

  Future<void> _editName(
    BuildContext context,
    WidgetRef ref,
    Profile? profile,
  ) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) =>
          _RenameDialog(initialName: profile?.displayName ?? ''),
    );
    if (result == null || result.isEmpty) return;
    try {
      await ref.read(profileRepositoryProvider).updateDisplayName(result);
      ref.invalidate(profileProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan nama: $error')));
      }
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

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    // Controller dimiliki dialog agar baru dilepas setelah animasi tutup selesai.
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nama tampilan'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textCapitalization: TextCapitalization.words,
        decoration: const InputDecoration(hintText: 'Nama kamu'),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Batal'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.profile, required this.onEdit});

  final Profile? profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
                    color: AppPalette.blueSoft,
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
                      color: AppPalette.blueInk,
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
              tooltip: 'Ubah nama',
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
            decoration: const BoxDecoration(
              color: AppPalette.blue,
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
