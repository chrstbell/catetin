import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/category_icons.dart';
import '../../core/formatters.dart';
import '../../core/month_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/txn.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/confirm_dialog.dart';

Future<Txn?> showTransactionEditor(
  BuildContext context, {
  Txn? txn,
  String? initialType,
}) {
  return showModalBottomSheet<Txn>(
    context: context,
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
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
                        setState(() {
                          _type = selection.first;
                          _categoryId = null;
                        });
                      },
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Nominal',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _amountController,
                      autofocus: !_isEditing,
                      keyboardType: TextInputType.number,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        const RupiahInputFormatter(),
                      ],
                      style: theme.textTheme.displaySmall?.copyWith(
                        fontSize: 36,
                      ),
                      decoration: InputDecoration(
                        prefixText: 'Rp ',
                        prefixStyle: theme.textTheme.headlineSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        hintText: '0',
                      ),
                    ),
                    const SizedBox(height: 22),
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
                            ChoiceChip(
                              selected: _categoryId == category.id,
                              onSelected: (value) {
                                setState(() {
                                  _categoryId = value ? category.id : null;
                                });
                              },
                              avatar: Icon(
                                iconForCategory(category.icon),
                                size: 18,
                                color: colorFromHex(category.color),
                              ),
                              label: Text(category.name),
                            ),
                        ],
                      ),
                    const SizedBox(height: 22),
                    Text(
                      'Tanggal',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: _pickDate,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerHighest
                              .withValues(alpha: 0.45),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.event_rounded,
                              color: theme.colorScheme.primary,
                            ),
                            const SizedBox(width: 12),
                            Text(formatDate(_occurredOn)),
                            const Spacer(),
                            Icon(
                              Icons.chevron_right_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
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
                          borderRadius: BorderRadius.circular(12),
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
