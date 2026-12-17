import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
import '../../core/formatters.dart';
import '../../core/month_utils.dart';
import '../../data/models/month_summary.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/category_avatar.dart';
import '../../shared/widgets/section_header.dart';

class CompareScreen extends ConsumerStatefulWidget {
  const CompareScreen({super.key});

  @override
  ConsumerState<CompareScreen> createState() => _CompareScreenState();
}

class _CompareScreenState extends ConsumerState<CompareScreen> {
  late final Set<DateTime> _selected;

  @override
  void initState() {
    super.initState();
    final now = monthStart(DateTime.now());
    _selected = {now, previousMonth(now)};
  }

  List<DateTime> get _monthsSorted =>
      _selected.toList()..sort((a, b) => a.compareTo(b));

  void _toggleMonth(DateTime month) {
    if (_selected.contains(month)) {
      if (_selected.length <= 2) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pilih minimal 2 bulan untuk dibandingkan.'),
          ),
        );
        return;
      }
      setState(() => _selected.remove(month));
    } else {
      setState(() => _selected.add(month));
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final available = ref.watch(availableMonthsProvider).value ?? const [];
    final options = <DateTime>{
      ...recentMonths(count: 18),
      ...available,
      ..._selected,
    }.toList()..sort((a, b) => b.compareTo(a));

    final months = _monthsSorted;
    final asyncValues = months
        .map((month) => ref.watch(summaryProvider(month)))
        .toList();
    final hasError = asyncValues.any((value) => value.hasError);
    final isLoading = asyncValues.any((value) => value.isLoading);
    final summaries = asyncValues
        .map((value) => value.value)
        .whereType<MonthSummary>()
        .toList();

    return Scaffold(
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
                      color: AppPalette.lilacSoft,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: const Icon(
                      Icons.compare_arrows_rounded,
                      color: AppPalette.lilac,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Bandingkan',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontSize: 25,
                          ),
                        ),
                        Text(
                          'Pilih bulan sebanyak yang kamu mau',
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
            const SizedBox(height: 14),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: 16),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppPalette.lilacSoft,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            '${_selected.length} dipilih',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: AppPalette.lilac,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          'Minimal 2 bulan',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    ShaderMask(
                      blendMode: BlendMode.dstIn,
                      shaderCallback: (bounds) => const LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [Colors.white, Colors.white, Colors.transparent],
                        stops: [0, 0.9, 1],
                      ).createShader(bounds),
                      child: SizedBox(
                        height: 40,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: options.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final month = options[index];
                            final selected = _selected.any(
                              (item) => isSameMonth(item, month),
                            );
                            return FilterChip(
                              selected: selected,
                              showCheckmark: true,
                              label: Text(
                                '${formatMonthShort(month)} ${(month.year % 100).toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : theme.colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              tooltip: formatMonth(month),
                              onSelected: (_) => _toggleMonth(month),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Ketuk untuk menambah atau melepas bulan.',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: hasError
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.cloud_off_rounded,
                              size: 40,
                              color: theme.colorScheme.error,
                            ),
                            const SizedBox(height: 12),
                            const Text('Gagal memuat perbandingan.'),
                            const SizedBox(height: 12),
                            FilledButton.tonal(
                              onPressed: () => ref.invalidate(summaryProvider),
                              child: const Text('Coba lagi'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                      children: [
                        _SummaryCard(summaries: summaries),
                        const SizedBox(height: 16),
                        _ExpenseBars(summaries: summaries),
                        const SizedBox(height: 16),
                        _CategoryTable(summaries: summaries),
                        const SizedBox(height: 16),
                        _InsightCard(summaries: summaries),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.summaries});

  final List<MonthSummary> summaries;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Ringkasan',
              subtitle: '${summaries.length} bulan · urut kronologis',
            ),
            const SizedBox(height: 12),
            for (var index = 0; index < summaries.length; index++) ...[
              _SummaryBlock(
                summary: summaries[index],
                previous: index == 0 ? null : summaries[index - 1],
              ),
              if (index != summaries.length - 1) const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _SummaryBlock extends StatelessWidget {
  const _SummaryBlock({required this.summary, this.previous});

  final MonthSummary summary;
  final MonthSummary? previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final delta = previous == null || previous!.expense <= 0
        ? null
        : summary.expense - previous!.expense;
    final percent = previous == null || previous!.expense <= 0
        ? null
        : (delta! / previous!.expense) * 100;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  formatMonth(summary.month),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (delta != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: delta > 0
                        ? AppPalette.peachSoft
                        : AppPalette.mintSoft,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    formatSignedRupiah(delta) +
                        (percent == null
                            ? ''
                            : ' (${formatPercent(percent.abs())})'),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: delta > 0
                          ? AppPalette.peachInk
                          : AppPalette.mintInk,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _MiniStat(
                  label: 'Pengeluaran',
                  value: formatRupiah(summary.expense),
                ),
              ),
              Expanded(
                child: _MiniStat(
                  label: 'Pemasukan',
                  value: formatRupiah(summary.income),
                ),
              ),
              Expanded(
                child: _MiniStat(
                  label: 'Selisih',
                  value: formatSignedRupiah(summary.net),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  const _MiniStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _ExpenseBars extends StatelessWidget {
  const _ExpenseBars({required this.summaries});

  final List<MonthSummary> summaries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxExpense = summaries.fold<double>(
      0,
      (max, summary) => summary.expense > max ? summary.expense : max,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Perbandingan pengeluaran',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 14),
            for (final summary in summaries) ...[
              Row(
                children: [
                  SizedBox(
                    width: 42,
                    child: Text(
                      formatMonthShort(summary.month),
                      style: theme.textTheme.labelMedium,
                    ),
                  ),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        height: 14,
                        color: theme.colorScheme.surfaceContainerHighest,
                        alignment: Alignment.centerLeft,
                        child: FractionallySizedBox(
                          widthFactor: maxExpense <= 0
                              ? 0
                              : (summary.expense / maxExpense)
                                    .clamp(0.02, 1)
                                    .toDouble(),
                          child: Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              gradient: const LinearGradient(
                                colors: AppPalette.blueGradient,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SizedBox(
                    width: 86,
                    child: Text(
                      formatCompactRupiah(summary.expense),
                      textAlign: TextAlign.right,
                      style: theme.textTheme.labelSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ],
        ),
      ),
    );
  }
}

class _CategoryTable extends StatelessWidget {
  const _CategoryTable({required this.summaries});

  final List<MonthSummary> summaries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = _buildRows();
    final showDelta = summaries.length > 2;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeader(
              title: 'Rincian per kategori',
              subtitle: showDelta
                  ? 'Geser ke samping untuk melihat semua bulan'
                  : 'Bandingkan pengeluaran tiap kategori.',
            ),
            const SizedBox(height: 12),
            if (rows.isEmpty)
              Text(
                'Belum ada kategori pengeluaran pada bulan yang dipilih.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              )
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  showCheckboxColumn: false,
                  horizontalMargin: 0,
                  columnSpacing: 18,
                  headingRowHeight: 40,
                  dataRowMinHeight: 46,
                  dataRowMaxHeight: 54,
                  columns: [
                    const DataColumn(label: Text('Kategori')),
                    for (final summary in summaries)
                      DataColumn(
                        label: Text(formatMonthShort(summary.month)),
                        numeric: true,
                      ),
                    if (showDelta)
                      const DataColumn(label: Text('Δ'), numeric: true),
                  ],
                  rows: [
                    for (final row in rows)
                      DataRow(
                        cells: [
                          DataCell(
                            Row(
                              children: [
                                CategoryAvatar(
                                  icon: row.icon,
                                  color: row.color,
                                  size: 30,
                                ),
                                const SizedBox(width: 8),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 130,
                                  ),
                                  child: Text(
                                    row.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          for (final summary in summaries)
                            DataCell(
                              Text(
                                _cellText(row.amounts[summary.month] ?? 0),
                                style: _cellStyle(context, row, summary),
                              ),
                            ),
                          if (showDelta)
                            DataCell(
                              Text(
                                _deltaText(
                                  row.amounts[summaries.first.month] ?? 0,
                                  row.amounts[summaries.last.month] ?? 0,
                                ),
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: _deltaColor(context, row),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<_CategoryRow> _buildRows() {
    final map = <String, _CategoryRow>{};
    for (final summary in summaries) {
      for (final item in summary.breakdown) {
        final key = item.categoryId ?? 'none';
        final row = map.putIfAbsent(
          key,
          () => _CategoryRow(
            name: item.name,
            icon: item.icon,
            color: item.color,
            amounts: {},
          ),
        );
        row.amounts[summary.month] =
            (row.amounts[summary.month] ?? 0) + item.amount;
      }
    }
    final rows = map.values.toList()
      ..sort((a, b) => _total(b).compareTo(_total(a)));
    return rows;
  }

  double _total(_CategoryRow row) =>
      row.amounts.values.fold<double>(0, (sum, value) => sum + value);

  TextStyle? _cellStyle(
    BuildContext context,
    _CategoryRow row,
    MonthSummary summary,
  ) {
    final theme = Theme.of(context);
    final value = row.amounts[summary.month] ?? 0;
    final maxValue = row.amounts.values.fold<double>(
      0,
      (max, item) => item > max ? item : max,
    );
    final isMax = value > 0 && value == maxValue;
    return theme.textTheme.bodySmall?.copyWith(
      fontWeight: isMax ? FontWeight.w700 : FontWeight.w500,
      color: isMax ? theme.colorScheme.primary : theme.colorScheme.onSurface,
    );
  }

  Color _deltaColor(BuildContext context, _CategoryRow row) {
    final delta =
        (row.amounts[summaries.last.month] ?? 0) -
        (row.amounts[summaries.first.month] ?? 0);
    if (delta > 0) return AppPalette.peachInk;
    if (delta < 0) return Theme.of(context).colorScheme.tertiary;
    return Theme.of(context).colorScheme.onSurfaceVariant;
  }

  String _cellText(double value) =>
      value <= 0 ? '—' : formatCompactRupiah(value);

  String _deltaText(double first, double last) {
    final delta = last - first;
    if (delta == 0) return '—';
    return '${delta > 0 ? '+' : '-'}${formatCompactRupiah(delta.abs())}';
  }
}

class _CategoryRow {
  _CategoryRow({
    required this.name,
    required this.icon,
    required this.color,
    required this.amounts,
  });

  final String name;
  final String icon;
  final String color;
  final Map<DateTime, double> amounts;
}

class _InsightCard extends StatelessWidget {
  const _InsightCard({required this.summaries});

  final List<MonthSummary> summaries;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (summaries.length < 2) return const SizedBox.shrink();

    final first = summaries.first;
    final last = summaries.last;
    final delta = last.expense - first.expense;
    final percent = first.expense <= 0 ? null : (delta / first.expense) * 100;

    _CategoryRow? biggestRise;
    var biggestRiseValue = 0.0;
    for (final row in _buildCategoryRows()) {
      final rise =
          (row.amounts[last.month] ?? 0) - (row.amounts[first.month] ?? 0);
      if (rise > biggestRiseValue) {
        biggestRiseValue = rise;
        biggestRise = row;
      }
    }

    final highest = summaries.reduce((a, b) => a.expense >= b.expense ? a : b);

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
                    color: AppPalette.lemonSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.lightbulb_rounded,
                    color: AppPalette.lemonInk,
                    size: 19,
                  ),
                ),
                const SizedBox(width: 10),
                Text('Yang bisa kamu lihat', style: theme.textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 12),
            _InsightLine(
              icon: Icons.compare_arrows_rounded,
              text: delta == 0
                  ? 'Pengeluaran ${formatMonth(first.month)} dan '
                        '${formatMonth(last.month)} sama besar.'
                  : 'Dari ${formatMonth(first.month)} ke ${formatMonth(last.month)}, '
                        'pengeluaran ${delta > 0 ? 'naik' : 'turun'} '
                        '${formatRupiah(delta.abs())}'
                        '${percent == null ? '' : ' (${formatPercent(percent.abs())})'}.',
            ),
            const SizedBox(height: 8),
            _InsightLine(
              icon: Icons.local_fire_department_rounded,
              text:
                  'Pengeluaran terbesar ada di ${formatMonth(highest.month)} '
                  'sebesar ${formatRupiah(highest.expense)}.',
            ),
            if (biggestRise != null) ...[
              const SizedBox(height: 8),
              _InsightLine(
                icon: Icons.trending_up_rounded,
                text:
                    'Kategori yang paling naik: ${biggestRise.name} '
                    '(+${formatRupiah(biggestRiseValue)}) dibanding '
                    '${formatMonth(first.month)}.',
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<_CategoryRow> _buildCategoryRows() {
    final map = <String, _CategoryRow>{};
    for (final summary in summaries) {
      for (final item in summary.breakdown) {
        final key = item.categoryId ?? 'none';
        final row = map.putIfAbsent(
          key,
          () => _CategoryRow(
            name: item.name,
            icon: item.icon,
            color: item.color,
            amounts: {},
          ),
        );
        row.amounts[summary.month] =
            (row.amounts[summary.month] ?? 0) + item.amount;
      }
    }
    return map.values.toList();
  }
}

class _InsightLine extends StatelessWidget {
  const _InsightLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            icon,
            size: 16,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
      ],
    );
  }
}
