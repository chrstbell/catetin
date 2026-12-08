import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../core/month_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/txn.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/category_avatar.dart';
import '../../shared/widgets/confirm_dialog.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/month_header.dart';
import '../../shared/widgets/transaction_tile.dart';
import 'transaction_editor_sheet.dart';

class TransactionsScreen extends ConsumerStatefulWidget {
  const TransactionsScreen({super.key});

  @override
  ConsumerState<TransactionsScreen> createState() => _TransactionsScreenState();
}

class _TransactionsScreenState extends ConsumerState<TransactionsScreen> {
  String _typeFilter = 'all';
  String? _categoryFilter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final month = ref.watch(selectedMonthProvider);
    final transactionsAsync = ref.watch(transactionsProvider(month));
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final categoryMap = {
      for (final category in categories) category.id: category,
    };
    final transactions = transactionsAsync.value ?? const <Txn>[];

    final filtered = transactions.where((txn) {
      final matchesType = _typeFilter == 'all' || txn.type == _typeFilter;
      final matchesCategory =
          _categoryFilter == null || txn.categoryId == _categoryFilter;
      return matchesType && matchesCategory;
    }).toList();

    final expense = filtered
        .where((txn) => txn.isExpense)
        .fold<double>(0, (total, txn) => total + txn.amount);
    final income = filtered
        .where((txn) => !txn.isExpense)
        .fold<double>(0, (total, txn) => total + txn.amount);

    final selectedCategory = _categoryFilter == null
        ? null
        : categoryMap[_categoryFilter];

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTransactionEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Catat'),
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
              child: Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: AppPalette.blueSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.receipt_long_rounded,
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
                          'Transaksi',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 25,
                          ),
                        ),
                        Text(
                          'Semua catatan uangmu di sini',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 14, 16, 0),
              child: MonthHeader(),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (bounds) => const LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [Colors.white, Colors.white, Colors.transparent],
                  stops: [0, 0.92, 1],
                ).createShader(bounds),
                child: SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(right: 24),
                    children: [
                      ChoiceChip(
                        label: const Text('Semua'),
                        selected: _typeFilter == 'all',
                        onSelected: (_) => setState(() => _typeFilter = 'all'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Pengeluaran'),
                        selected: _typeFilter == 'expense',
                        onSelected: (_) =>
                            setState(() => _typeFilter = 'expense'),
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Pemasukan'),
                        selected: _typeFilter == 'income',
                        onSelected: (_) => setState(() => _typeFilter = 'income'),
                      ),
                      const SizedBox(width: 8),
                      ActionChip(
                        avatar: Icon(
                          selectedCategory == null
                              ? Icons.filter_list_rounded
                              : Icons.category_rounded,
                          size: 18,
                        ),
                        label: Text(selectedCategory?.name ?? 'Kategori'),
                        onPressed: () => _pickCategory(categories),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(transactionsProvider);
                  ref.invalidate(availableMonthsProvider);
                  try {
                    await ref.read(transactionsProvider(month).future);
                  } catch (_) {}
                },
                child: transactionsAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (error, _) => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    children: [
                      EmptyState(
                        icon: Icons.cloud_off_rounded,
                        title: 'Gagal memuat transaksi',
                        message: error.toString(),
                        actionLabel: 'Coba lagi',
                        onAction: () => ref.invalidate(transactionsProvider),
                      ),
                    ],
                  ),
                  data: (_) => ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
                    children: [
                      _MonthTotals(expense: expense, income: income),
                      const SizedBox(height: 14),
                      if (filtered.isEmpty)
                        const EmptyState(
                          icon: Icons.receipt_long_rounded,
                          title: 'Tidak ada transaksi',
                          message:
                              'Belum ada transaksi yang cocok dengan filter ini.',
                        )
                      else
                        ..._buildGroups(filtered, categoryMap),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickCategory(List<Category> categories) async {
    const allValue = '__all__';
    final result = await showModalBottomSheet<String>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      builder: (context) {
        final theme = Theme.of(context);
        final active = categories.where((c) => !c.isArchived).toList();
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(vertical: 12),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: Text(
                  'Filter kategori',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              ListTile(
                leading: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppPalette.blueSoft,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.apps_rounded,
                    color: AppPalette.blue,
                    size: 20,
                  ),
                ),
                title: const Text('Semua kategori'),
                trailing: _categoryFilter == null
                    ? Icon(
                        Icons.check_circle_rounded,
                        color: theme.colorScheme.primary,
                      )
                    : null,
                onTap: () => Navigator.of(context).pop(allValue),
              ),
              for (final category in active)
                ListTile(
                  leading: CategoryAvatar(
                    icon: category.icon,
                    color: category.color,
                    size: 40,
                  ),
                  title: Text(category.name),
                  trailing: _categoryFilter == category.id
                      ? Icon(
                          Icons.check_circle_rounded,
                          color: theme.colorScheme.primary,
                        )
                      : null,
                  onTap: () => Navigator.of(context).pop(category.id),
                ),
            ],
          ),
        );
      },
    );
    if (result == null) return;
    setState(() {
      _categoryFilter = result == allValue ? null : result;
    });
  }

  List<Widget> _buildGroups(
    List<Txn> items,
    Map<String, Category> categoryMap,
  ) {
    final grouped = <DateTime, List<Txn>>{};
    for (final txn in items) {
      grouped.putIfAbsent(dateOnly(txn.occurredOn), () => []).add(txn);
    }
    final dates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    final widgets = <Widget>[];
    for (final date in dates) {
      final dayItems = grouped[date]!;
      final dayExpense = dayItems
          .where((txn) => txn.isExpense)
          .fold<double>(0, (total, txn) => total + txn.amount);
      final dayIncome = dayItems
          .where((txn) => !txn.isExpense)
          .fold<double>(0, (total, txn) => total + txn.amount);

      widgets.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 2, 6, 8),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  formatDayHeader(date),
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              if (dayExpense > 0)
                Text(
                  '-${formatRupiah(dayExpense)}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              if (dayIncome > 0) ...[
                if (dayExpense > 0) const SizedBox(width: 8),
                Text(
                  '+${formatRupiah(dayIncome)}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: Theme.of(context).colorScheme.tertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
      );

      widgets.add(
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: [
                for (var index = 0; index < dayItems.length; index++) ...[
                  Dismissible(
                    key: ValueKey(dayItems[index].id),
                    direction: DismissDirection.endToStart,
                    background: Container(
                      alignment: Alignment.centerRight,
                      padding: const EdgeInsets.only(right: 20),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.errorContainer,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Icon(
                        Icons.delete_outline_rounded,
                        color: Theme.of(context).colorScheme.onErrorContainer,
                      ),
                    ),
                    confirmDismiss: (_) => confirmAction(
                      context,
                      title: 'Hapus transaksi?',
                      message: 'Transaksi ini akan dihapus permanen.',
                    ),
                    onDismissed: (_) => _delete(dayItems[index]),
                    child: TransactionTile(
                      txn: dayItems[index],
                      category: dayItems[index].categoryId == null
                          ? null
                          : categoryMap[dayItems[index].categoryId],
                      onTap: () =>
                          showTransactionEditor(context, txn: dayItems[index]),
                    ),
                  ),
                  if (index != dayItems.length - 1)
                    const Divider(height: 1, indent: 56),
                ],
              ],
            ),
          ),
        ),
      );
      widgets.add(const SizedBox(height: 14));
    }
    return widgets;
  }

  Future<void> _delete(Txn txn) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(transactionRepositoryProvider).delete(txn);
      ref.invalidate(transactionsProvider);
      ref.invalidate(availableMonthsProvider);
      ref.invalidate(trendProvider);
      messenger.showSnackBar(
        const SnackBar(content: Text('Transaksi dihapus.')),
      );
    } catch (error) {
      ref.invalidate(transactionsProvider);
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menghapus: $error')),
      );
    }
  }
}

class _MonthTotals extends StatelessWidget {
  const _MonthTotals({required this.expense, required this.income});

  final double expense;
  final double income;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(26),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _TotalItem(
              label: 'Pengeluaran',
              value: formatRupiah(expense),
              background: isDark
                  ? AppPalette.peach.withValues(alpha: 0.16)
                  : AppPalette.peachSoft,
              foreground: isDark ? AppPalette.peach : AppPalette.peachInk,
              icon: Icons.arrow_upward_rounded,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _TotalItem(
              label: 'Pemasukan',
              value: formatRupiah(income),
              background: isDark
                  ? AppPalette.mint.withValues(alpha: 0.16)
                  : AppPalette.mintSoft,
              foreground: isDark ? AppPalette.mint : AppPalette.mintInk,
              icon: Icons.arrow_downward_rounded,
            ),
          ),
        ],
      ),
    );
  }
}

class _TotalItem extends StatelessWidget {
  const _TotalItem({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
    required this.icon,
  });

  final String label;
  final String value;
  final Color background;
  final Color foreground;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: foreground),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: foreground.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 3),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
