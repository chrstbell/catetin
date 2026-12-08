import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/category_icons.dart';
import '../../core/formatters.dart';
import '../../core/month_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/txn.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/category_avatar.dart';
import '../../shared/widgets/confirm_dialog.dart';

Future<Txn?> showTransactionEditor(
  BuildContext context, {
  Txn? txn,
  String? initialType,
}) {
  return showModalBottomSheet<Txn>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (context) =>
        TransactionEditorSheet(txn: txn, initialType: initialType),
  );
}

class TransactionEditorSheet extends ConsumerStatefulWidget {
  const TransactionEditorSheet({super.key, this.txn, this.initialType});

  final Txn? txn;
  final String? initialType;

  @override
  ConsumerState<TransactionEditorSheet> createState() =>
      _TransactionEditorSheetState();
}

class _TransactionEditorSheetState
    extends ConsumerState<TransactionEditorSheet> {
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;
  late String _type;
  late DateTime _occurredOn;
  String? _categoryId;
  bool _saving = false;
  String? _error;

  bool get _isEditing => widget.txn != null;

  @override
  void initState() {
    super.initState();
    final txn = widget.txn;
    _type = txn?.type ?? widget.initialType ?? 'expense';
    _occurredOn = txn?.occurredOn ?? dateOnly(DateTime.now());
    _categoryId = txn?.categoryId;
    _amountController = TextEditingController(
      text: txn == null ? '' : formatThousands(txn.amount),
    );
    _noteController = TextEditingController(text: txn?.note ?? '');
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseAmount(_amountController.text).toDouble();
    if (amount <= 0) {
      setState(() => _error = 'Nominal harus lebih dari 0.');
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });

    final repo = ref.read(transactionRepositoryProvider);
    try {
      final Txn result;
      if (_isEditing) {
        result = await repo.update(
          widget.txn!.copyWith(
            categoryId: _categoryId,
            clearCategory: _categoryId == null,
            type: _type,
            amount: amount,
            note: _noteController.text,
            clearNote: _noteController.text.trim().isEmpty,
            occurredOn: _occurredOn,
          ),
        );
      } else {
        result = await repo.create(
          type: _type,
          amount: amount,
          categoryId: _categoryId,
          note: _noteController.text,
          occurredOn: _occurredOn,
        );
      }
      ref.invalidate(transactionsProvider);
      ref.invalidate(availableMonthsProvider);
      ref.invalidate(trendProvider);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop(result);
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            result.isPending
                ? 'Tersimpan offline. Akan disinkronkan otomatis.'
                : 'Transaksi tersimpan.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Gagal menyimpan: $error';
      });
    }
  }

  Future<void> _delete() async {
    final txn = widget.txn;
    if (txn == null) return;
    final confirmed = await confirmAction(
      context,
      title: 'Hapus transaksi?',
      message: 'Transaksi ini akan dihapus permanen.',
    );
    if (!confirmed) return;
    setState(() => _saving = true);
    try {
      await ref.read(transactionRepositoryProvider).delete(txn);
      ref.invalidate(transactionsProvider);
      ref.invalidate(availableMonthsProvider);
      ref.invalidate(trendProvider);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        const SnackBar(content: Text('Transaksi dihapus.')),
      );
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Gagal menghapus: $error';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categoriesAsync = ref.watch(categoriesProvider);
    final categories = (categoriesAsync.value ?? const <Category>[])
        .where((category) => !category.isArchived && category.type == _type)
        .toList();

    // Pastikan kategori yang sedang dipakai tetap muncul walau sudah diarsipkan.
    final selected = _categoryId;
    if (selected != null &&
        !categories.any((category) => category.id == selected)) {
      final all = categoriesAsync.value ?? const <Category>[];
      final current = all.where((category) => category.id == selected);
      if (current.isNotEmpty) categories.add(current.first);
    }

    final isIncome = _type == 'income';
    final isDark = theme.brightness == Brightness.dark;
    final accent = isIncome
        ? (isDark ? AppPalette.mint : AppPalette.mintInk)
        : (isDark ? AppPalette.peach : AppPalette.peachInk);
    final accentSoft = isIncome
        ? (isDark
              ? AppPalette.mint.withValues(alpha: 0.16)
              : AppPalette.mintSoft)
        : (isDark
              ? AppPalette.peach.withValues(alpha: 0.16)
              : AppPalette.peachSoft);

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.92,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: accentSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _isEditing ? Icons.edit_rounded : Icons.add_rounded,
                      color: accent,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      _isEditing ? 'Ubah transaksi' : 'Catat transaksi',
                      style: theme.textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TypeSwitch(
                      value: _type,
                      onChanged: (value) {
                        setState(() {
                          _type = value;
                          _categoryId = null;
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
                      decoration: BoxDecoration(
                        color: accentSoft,
                        borderRadius: BorderRadius.circular(22),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isIncome ? 'Nominal masuk' : 'Nominal keluar',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: accent.withValues(alpha: 0.85),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          TextField(
                            controller: _amountController,
                            autofocus: !_isEditing,
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly,
                              const RupiahInputFormatter(),
                            ],
                            style: theme.textTheme.displaySmall?.copyWith(
                              fontSize: 34,
                              color: accent,
                            ),
                            decoration: InputDecoration(
                              filled: false,
                              contentPadding: const EdgeInsets.symmetric(
                                vertical: 4,
                              ),
                              prefixText: 'Rp ',
                              prefixStyle: theme.textTheme.headlineSmall
                                  ?.copyWith(
                                    color: accent.withValues(alpha: 0.7),
                                  ),
                              hintText: '0',
                              hintStyle: TextStyle(
                                color: accent.withValues(alpha: 0.4),
                              ),
                              border: InputBorder.none,
                              enabledBorder: InputBorder.none,
                              focusedBorder: InputBorder.none,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Kategori',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (categoriesAsync.isLoading && categories.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: LinearProgressIndicator(),
                      )
                    else if (categories.isEmpty)
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.4),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          'Belum ada kategori. Tambahkan lewat Pengaturan → Kategori.',
                          style: theme.textTheme.bodySmall,
                        ),
                      )
                    else
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final category in categories)
                            _CategoryPill(
                              category: category,
                              selected: _categoryId == category.id,
                              onTap: () {
                                setState(() {
                                  _categoryId = _categoryId == category.id
                                      ? null
                                      : category.id;
                                });
                              },
                            ),
                        ],
                      ),
                    const SizedBox(height: 20),
                    Text(
                      'Tanggal',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppPalette.blueSoft,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.event_rounded,
                                color: AppPalette.blue,
                                size: 17,
                              ),
                            ),
                            const SizedBox(width: 11),
                            Text(
                              formatDate(_occurredOn),
                              style: theme.textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _noteController,
                      maxLines: 2,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: const InputDecoration(
                        labelText: 'Catatan (opsional)',
                        hintText: 'Contoh: makan siang bareng tim',
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.errorContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          _error!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onErrorContainer,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        child: _saving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(_isEditing ? 'Simpan perubahan' : 'Simpan'),
                      ),
                    ),
                    if (_isEditing) ...[
                      const SizedBox(height: 8),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: _saving ? null : _delete,
                          style: TextButton.styleFrom(
                            foregroundColor: theme.colorScheme.error,
                          ),
                          icon: const Icon(Icons.delete_outline_rounded),
                          label: const Text('Hapus transaksi'),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurredOn,
      firstDate: DateTime(2015),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      helpText: 'Pilih tanggal transaksi',
    );
    if (picked != null) {
      setState(() => _occurredOn = dateOnly(picked));
    }
  }
}

class _TypeSwitch extends StatelessWidget {
  const _TypeSwitch({required this.value, required this.onChanged});

  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(
          alpha: 0.55,
        ),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SwitchButton(
              label: 'Pengeluaran',
              icon: Icons.arrow_upward_rounded,
              selected: value == 'expense',
              color: isDark ? AppPalette.peach : AppPalette.peachInk,
              onTap: () => onChanged('expense'),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: _SwitchButton(
              label: 'Pemasukan',
              icon: Icons.arrow_downward_rounded,
              selected: value == 'income',
              color: isDark ? AppPalette.mint : AppPalette.mintInk,
              onTap: () => onChanged('income'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitchButton extends StatelessWidget {
  const _SwitchButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.color,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? theme.colorScheme.surface
              : Colors.transparent,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? color : theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                color: selected ? color : theme.colorScheme.onSurfaceVariant,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final Category category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = colorFromHex(category.color);
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
        decoration: BoxDecoration(
          color: selected
              ? tint.withValues(alpha: 0.18)
              : theme.colorScheme.surfaceContainerHighest.withValues(
                  alpha: 0.45,
                ),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? tint
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.45),
            width: selected ? 1.6 : 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CategoryAvatar(
              icon: category.icon,
              color: category.color,
              size: 28,
            ),
            const SizedBox(width: 8),
            Text(
              category.name,
              style: theme.textTheme.labelLarge?.copyWith(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
              ),
            ),
            if (selected) ...[
              const SizedBox(width: 5),
              Icon(Icons.check_circle_rounded, size: 15, color: tint),
            ],
          ],
        ),
      ),
    );
  }
}
