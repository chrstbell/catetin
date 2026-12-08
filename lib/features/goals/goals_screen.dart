import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/category_icons.dart';
import '../../core/formatters.dart';
import '../../core/month_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/category_budget.dart';
import '../../data/models/month_summary.dart';
import '../../data/models/monthly_goal.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/category_avatar.dart';
import '../../shared/widgets/month_header.dart';
import '../../shared/widgets/section_header.dart';

class GoalsScreen extends ConsumerWidget {
  const GoalsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final month = ref.watch(selectedMonthProvider);
    final summaryAsync = ref.watch(summaryProvider(month));
    final goalAsync = ref.watch(goalProvider(month));

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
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
                    Icons.flag_rounded,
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
                        'Target & Budget',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontSize: 25,
                        ),
                      ),
                      Text(
                        'Tentukan arah uangmu tiap bulan',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const MonthHeader(),
            const SizedBox(height: 14),
            if (summaryAsync.value != null) ...[
              _GoalProgressCard(summary: summaryAsync.value!),
              const SizedBox(height: 14),
            ],
            goalAsync.when(
              loading: () => const Card(
                child: SizedBox(
                  height: 180,
                  child: Center(child: CircularProgressIndicator()),
                ),
              ),
              error: (error, _) => Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text('Gagal memuat target: $error'),
                ),
              ),
              data: (goal) => _GoalForm(
                key: ValueKey(
                  '${dbMonth(month)}-${goal?.savingsTarget}-${goal?.spendingBudget}',
                ),
                month: month,
                goal: goal,
              ),
            ),
            const SizedBox(height: 14),
            _CategoryBudgetsCard(month: month),
          ],
        ),
      ),
    );
  }
}

class _GoalProgressCard extends StatelessWidget {
  const _GoalProgressCard({required this.summary});

  final MonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final ink = isDark ? Colors.white : AppPalette.navy;
    final sub = isDark ? AppPalette.darkBlueInk : AppPalette.blueInk;
    final tile = isDark
        ? Colors.white.withValues(alpha: 0.10)
        : Colors.white.withValues(alpha: 0.82);
    final hasTarget = summary.savingsTarget > 0;
    final percent = summary.savingsProgress;
    final surplus = summary.net >= 0;
    final statusColor = surplus
        ? (isDark ? AppPalette.mint : AppPalette.mintInk)
        : (isDark ? AppPalette.peach : AppPalette.peachInk);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: AppPalette.heroGradient(theme.brightness),
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: tile,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  surplus
                      ? Icons.trending_up_rounded
                      : Icons.trending_down_rounded,
                  size: 19,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Posisi bulan ini',
                  style: theme.textTheme.titleMedium?.copyWith(color: ink),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: tile,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  surplus ? 'Surplus' : 'Defisit',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Text(
            formatRupiah(summary.net),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineMedium?.copyWith(
              fontSize: 31,
              color: surplus ? ink : statusColor,
            ),
          ),
          Text(
            hasTarget
                ? 'Tabungan aktual dari target ${formatRupiah(summary.savingsTarget)}'
                : 'Tabungan aktual bulan ini',
            style: theme.textTheme.bodySmall?.copyWith(color: sub),
          ),
          if (hasTarget) ...[
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: percent.clamp(0, 1).toDouble(),
                minHeight: 10,
                backgroundColor: Colors.white.withValues(alpha: 0.55),
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              '${formatPercent(percent * 100)} dari target',
              style: theme.textTheme.bodySmall?.copyWith(color: sub),
            ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: tile,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _Stat(
                    label: 'Pemasukan',
                    value: formatRupiah(summary.income),
                    color: isDark ? AppPalette.mint : AppPalette.mintInk,
                    ink: ink,
                    sub: sub,
                  ),
                ),
                Expanded(
                  child: _Stat(
                    label: 'Pengeluaran',
                    value: formatRupiah(summary.expense),
                    color: isDark ? AppPalette.peach : AppPalette.peachInk,
                    ink: ink,
                    sub: sub,
                  ),
                ),
                if (summary.safeToSpend != null)
                  Expanded(
                    child: _Stat(
                      label: 'Aman/hari',
                      value: formatRupiah(summary.safeToSpend!),
                      color: isDark ? AppPalette.blueSoft : AppPalette.blue,
                      ink: ink,
                      sub: sub,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.label,
    required this.value,
    required this.color,
    required this.ink,
    required this.sub,
  });

  final String label;
  final String value;
  final Color color;
  final Color ink;
  final Color sub;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(color: sub),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelMedium?.copyWith(
            color: ink,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _GoalForm extends ConsumerStatefulWidget {
  const _GoalForm({super.key, required this.month, this.goal});

  final DateTime month;
  final MonthlyGoal? goal;

  @override
  ConsumerState<_GoalForm> createState() => _GoalFormState();
}

class _GoalFormState extends ConsumerState<_GoalForm> {
  late final TextEditingController _savingsController;
  late final TextEditingController _budgetController;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _savingsController = TextEditingController(
      text: (widget.goal?.savingsTarget ?? 0) > 0
          ? formatThousands(widget.goal!.savingsTarget)
          : '',
    );
    _budgetController = TextEditingController(
      text: (widget.goal?.spendingBudget ?? 0) > 0
          ? formatThousands(widget.goal!.spendingBudget)
          : '',
    );
  }

  @override
  void dispose() {
    _savingsController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final goal = MonthlyGoal(
      id: widget.goal?.id,
      month: widget.month,
      savingsTarget: parseAmount(_savingsController.text).toDouble(),
      spendingBudget: parseAmount(_budgetController.text).toDouble(),
    );
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(goalRepositoryProvider).upsert(goal);
      ref.invalidate(goalProvider(widget.month));
      ref.invalidate(summaryProvider(widget.month));
      messenger.showSnackBar(
        const SnackBar(content: Text('Target bulan ini disimpan.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menyimpan target: $error')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Target ${formatMonth(widget.month)}',
              subtitle: 'Isi 0 atau kosongkan kalau tidak ingin diatur.',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _savingsController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                const RupiahInputFormatter(),
              ],
              decoration: const InputDecoration(
                labelText: 'Target hemat',
                prefixText: 'Rp ',
                prefixIcon: Icon(Icons.savings_rounded, size: 20),
                helperMaxLines: 2,
                helperText:
                    'Pemasukan dikurangi pengeluaran minimal sebesar ini.',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _budgetController,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                const RupiahInputFormatter(),
              ],
              decoration: const InputDecoration(
                labelText: 'Budget pengeluaran',
                prefixText: 'Rp ',
                prefixIcon: Icon(
                  Icons.account_balance_wallet_rounded,
                  size: 20,
                ),
                helperText: 'Batas maksimal pengeluaran bulan ini.',
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_rounded, size: 19),
                label: const Text('Simpan target'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryBudgetsCard extends ConsumerWidget {
  const _CategoryBudgetsCard({required this.month});

  final DateTime month;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final budgets = ref.watch(budgetsProvider(month)).value ?? const [];
    final summary = ref.watch(summaryProvider(month)).value;
    final expenseCategories = categories
        .where((category) => category.isExpense && !category.isArchived)
        .toList();
    final budgetMap = {for (final budget in budgets) budget.categoryId: budget};
    final Map<String, double> spentMap = {
      for (final item in summary?.breakdown ?? const <CategoryBreakdown>[])
        if (item.categoryId != null) item.categoryId!: item.amount,
    };

    final totalBudget = budgets.fold<double>(
      0,
      (sum, budget) => sum + budget.amount,
    );
    final totalSpent = spentMap.values.fold<double>(
      0,
      (sum, value) => sum + value,
    );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppPalette.lilacSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.category_rounded,
                    size: 19,
                    color: AppPalette.lilac,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Budget per kategori',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        totalBudget > 0
                            ? '${formatRupiah(totalSpent)} dari ${formatRupiah(totalBudget)}'
                            : 'Atur batas belanja tiap kategori.',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            if (expenseCategories.isEmpty)
              Text(
                'Belum ada kategori pengeluaran.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              for (final category in expenseCategories) ...[
                _BudgetRow(
                  category: category,
                  budget: budgetMap[category.id],
                  spent: spentMap[category.id] ?? 0,
                  onTap: () => _editBudget(
                    context,
                    ref,
                    category,
                    budgetMap[category.id],
                  ),
                ),
                if (category != expenseCategories.last)
                  const SizedBox(height: 12),
              ],
          ],
        ),
      ),
    );
  }

  Future<void> _editBudget(
    BuildContext context,
    WidgetRef ref,
    Category category,
    CategoryBudget? current,
  ) async {
    await showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => _BudgetEditorSheet(
        month: month,
        category: category,
        current: current,
      ),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.category,
    required this.budget,
    required this.spent,
    required this.onTap,
  });

  final Category category;
  final CategoryBudget? budget;
  final double spent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final amount = budget?.amount ?? 0;
    final progress = amount <= 0
        ? 0.0
        : (spent / amount).clamp(0, 1).toDouble();
    final over = amount > 0 && spent > amount;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHighest.withValues(
            alpha: 0.34,
          ),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            CategoryAvatar(
              icon: category.icon,
              color: category.color,
              size: 36,
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    amount > 0
                        ? '${formatRupiah(spent)} / ${formatRupiah(amount)}'
                        : 'Atur budget',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: over
                          ? theme.colorScheme.error
                          : theme.colorScheme.onSurfaceVariant,
                      fontWeight: amount > 0
                          ? FontWeight.w700
                          : FontWeight.w500,
                    ),
                  ),
                  if (amount > 0) ...[
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        backgroundColor: theme.colorScheme.surface,
                        color: over
                            ? theme.colorScheme.error
                            : colorFromHex(category.color),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.chevron_right_rounded,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetEditorSheet extends ConsumerStatefulWidget {
  const _BudgetEditorSheet({
    required this.month,
    required this.category,
    this.current,
  });

  final DateTime month;
  final Category category;
  final CategoryBudget? current;

  @override
  ConsumerState<_BudgetEditorSheet> createState() => _BudgetEditorSheetState();
}

class _BudgetEditorSheetState extends ConsumerState<_BudgetEditorSheet> {
  late final TextEditingController _controller;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: (widget.current?.amount ?? 0) > 0
          ? formatThousands(widget.current!.amount)
          : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final amount = parseAmount(_controller.text).toDouble();
    if (amount <= 0) {
      Navigator.of(context).pop();
      return;
    }
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(goalRepositoryProvider)
          .upsertBudget(
            CategoryBudget(
              categoryId: widget.category.id,
              month: widget.month,
              amount: amount,
            ),
          );
      ref.invalidate(budgetsProvider(widget.month));
      if (mounted) Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Budget ${widget.category.name} disimpan.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menyimpan budget: $error')),
      );
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref
          .read(goalRepositoryProvider)
          .deleteBudget(widget.category.id, widget.month);
      ref.invalidate(budgetsProvider(widget.month));
      if (mounted) Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text('Budget ${widget.category.name} dihapus.')),
      );
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text('Gagal menghapus budget: $error')),
      );
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              CategoryAvatar(
                icon: widget.category.icon,
                color: widget.category.color,
                size: 44,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Budget ${widget.category.name}',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontSize: 20,
                      ),
                    ),
                    Text(
                      formatMonth(widget.month),
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              const RupiahInputFormatter(),
            ],
            decoration: const InputDecoration(
              labelText: 'Batas pengeluaran',
              prefixText: 'Rp ',
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Simpan'),
            ),
          ),
          if (widget.current != null) ...[
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: _saving ? null : _delete,
                style: TextButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
                child: const Text('Hapus budget kategori ini'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
