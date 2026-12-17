import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../data/models/category.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/category_avatar.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/empty_state.dart';
import 'category_editor_sheet.dart';

class CategoriesScreen extends ConsumerStatefulWidget {
  const CategoriesScreen({super.key});

  @override
  ConsumerState<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends ConsumerState<CategoriesScreen> {
  String _type = 'expense';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(categoriesProvider);
    final categories = (categoriesAsync.value ?? const <Category>[])
        .where((category) => category.type == _type)
        .toList();
    final active = categories.where((c) => !c.isArchived).toList();
    final archived = categories.where((c) => c.isArchived).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 18,
        title: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppPalette.blueSoft,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.category_rounded,
                color: AppPalette.blue,
                size: 21,
              ),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Kategori', style: theme.textTheme.titleLarge),
                Text(
                  _type == 'expense' ? 'Pengeluaran' : 'Pemasukan',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCategoryEditor(context, initialType: _type),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Kategori'),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 110),
          children: [
            SegmentedButton<String>(
              segments: const [
                ButtonSegment(
                  value: 'expense',
                  label: Text('Pengeluaran'),
                  icon: Icon(Icons.arrow_upward_rounded),
                ),
                ButtonSegment(
                  value: 'income',
                  label: Text('Pemasukan'),
                  icon: Icon(Icons.arrow_downward_rounded),
                ),
              ],
              selected: {_type},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                setState(() => _type = selection.first);
              },
            ),
            const SizedBox(height: 14),
            if (categoriesAsync.isLoading)
              const Padding(
                padding: EdgeInsets.all(40),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (categoriesAsync.hasError)
              EmptyState(
                icon: Icons.cloud_off_rounded,
                title: 'Gagal memuat kategori',
                message: categoriesAsync.error.toString(),
                actionLabel: 'Coba lagi',
                onAction: () => ref.invalidate(categoriesProvider),
              )
            else ...[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppPalette.blueTint,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                      color: AppPalette.blueInk,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Kategori tidak dihapus permanen, jadi riwayat transaksi '
                        'tetap utuh. Pakai arsip kalau ingin menyembunyikannya '
                        'dari pilihan baru.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: AppPalette.blueInk,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              if (active.isEmpty)
                const EmptyState(
                  icon: Icons.category_rounded,
                  title: 'Belum ada kategori',
                  message: 'Bikin kategori pertamamu lewat tombol di kanan bawah.',
                  compact: true,
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: Column(
                      children: [
                        for (var index = 0; index < active.length; index++) ...[
                          _CategoryRow(
                            category: active[index],
                            onEdit: () => showCategoryEditor(
                              context,
                              category: active[index],
                            ),
                            onArchive: () => _setArchived(active[index], true),
                          ),
                          if (index != active.length - 1)
                            const Divider(height: 1, indent: 54),
                        ],
                      ],
                    ),
                  ),
                ),
              if (archived.isNotEmpty) ...[
                const SizedBox(height: 18),
                Row(
                  children: [
                    const Icon(
                      Icons.archive_rounded,
                      size: 16,
                      color: AppPalette.inkSoft,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Diarsipkan',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    child: Column(
                      children: [
                        for (
                          var index = 0;
                          index < archived.length;
                          index++
                        ) ...[
                          _CategoryRow(
                            category: archived[index],
                            onEdit: () => showCategoryEditor(
                              context,
                              category: archived[index],
                            ),
                            onArchive: () =>
                                _setArchived(archived[index], false),
                          ),
                          if (index != archived.length - 1)
                            const Divider(height: 1, indent: 54),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _setArchived(Category category, bool archived) async {
    if (archived) {
      final confirmed = await confirmAction(
        context,
        title: 'Arsipkan ${category.name}?',
        message: 'Kategori akan disembunyikan dari pilihan transaksi baru. Riwayat lama tetap aman.',
        confirmLabel: 'Arsipkan',
        destructive: false,
      );
      if (!confirmed) return;
    }
    try {
      await ref
          .read(categoryRepositoryProvider)
          .setArchived(category.id, archived);
      ref.invalidate(categoriesProvider);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengubah kategori: $error')),
      );
    }
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.category,
    required this.onEdit,
    required this.onArchive,
  });

  final Category category;
  final VoidCallback onEdit;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: CategoryAvatar(icon: category.icon, color: category.color),
      title: Text(category.name),
      subtitle: category.isArchived
          ? Text(
              'Diarsipkan',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            )
          : null,
      onTap: onEdit,
      trailing: PopupMenuButton<String>(
        onSelected: (value) {
          if (value == 'edit') onEdit();
          if (value == 'archive') onArchive();
        },
        itemBuilder: (context) => [
          const PopupMenuItem(
            value: 'edit',
            child: Row(
              children: [
                Icon(Icons.edit_rounded, size: 18),
                SizedBox(width: 10),
                Text('Ubah'),
              ],
            ),
          ),
          PopupMenuItem(
            value: 'archive',
            child: Row(
              children: [
                Icon(
                  category.isArchived
                      ? Icons.unarchive_rounded
                      : Icons.archive_rounded,
                  size: 18,
                ),
                const SizedBox(width: 10),
                Text(category.isArchived ? 'Aktifkan' : 'Arsipkan'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
