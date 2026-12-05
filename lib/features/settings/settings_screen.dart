import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:home_widget/home_widget.dart';
import 'package:package_info_plus/package_info_plus.dart';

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

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
          children: [
            Text('Lainnya', style: theme.textTheme.headlineSmall),
            const SizedBox(height: 14),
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
                    leading: const Icon(Icons.palette_outlined),
                    title: const Text('Tema'),
                    subtitle: Text(_themeLabel(themeMode)),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _pickTheme(context, ref, themeMode),
                  ),
                  const Divider(height: 1, indent: 56),
                  SwitchListTile(
                    secondary: const Icon(Icons.notifications_active_outlined),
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
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.widgets_outlined),
                    title: const Text('Widget homescreen'),
                    subtitle: const Text(
                      'Total pengeluaran & target hemat bulan ini.',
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
                    leading: const Icon(Icons.category_outlined),
                    title: const Text('Kategori'),
                    subtitle: const Text(
                      'Tambah, ubah, atau arsipkan kategori.',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => context.push('/categories'),
                  ),
                  const Divider(height: 1, indent: 56),
                  ListTile(
                    leading: const Icon(Icons.flag_outlined),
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
                    leading: const Icon(Icons.info_outline_rounded),
                    title: const Text('Duit Bulanan'),
                    subtitle: const Text(
                      'Pencatat pengeluaran bulanan dengan pembanding antar bulan.',
                    ),
                    trailing: FutureBuilder<PackageInfo>(
                      future: PackageInfo.fromPlatform(),
                      builder: (context, snapshot) => Text(
                        'v${snapshot.data?.version ?? '—'}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                  const Divider(height: 1, indent: 56),
                  const ListTile(
                    leading: Icon(Icons.storage_rounded),
                    title: Text('Penyimpanan'),
                    subtitle: Text('Supabase · data terisolasi per pengguna'),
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
      await HomeWidget.requestPinWidget(
        androidName: WidgetService.androidProvider,
      );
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
    final controller = TextEditingController(text: profile?.displayName ?? '');
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Nama tampilan'),
        content: TextField(
          controller: controller,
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
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (result == null || result.isEmpty) {
      controller.dispose();
      return;
    }
    try {
      await ref.read(profileRepositoryProvider).updateDisplayName(result);
      ref.invalidate(profileProvider);
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menyimpan nama: $error')));
      }
    } finally {
      controller.dispose();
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
    final label = profile?.label ?? 'Pengguna';
    final initial = label.trim().isEmpty
        ? 'D'
        : label.trim().substring(0, 1).toUpperCase();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: theme.colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(18),
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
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
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        label.toUpperCase(),
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          letterSpacing: 1.1,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
