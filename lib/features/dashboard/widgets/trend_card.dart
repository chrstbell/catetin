import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../core/month_utils.dart';
import '../../../data/models/month_summary.dart';

class TrendCard extends StatelessWidget {
  const TrendCard({super.key, required this.months});

  final List<MonthSummary> months;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final maxExpense = months.fold<double>(
      0,
      (max, month) => month.expense > max ? month.expense : max,
    );
    final current = monthStart(DateTime.now());

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Tren 6 bulan',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (maxExpense > 0)
                  Text(
                    'Tertinggi ${formatCompactRupiah(maxExpense)}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 132,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final month in months)
                    Expanded(
                      child: _TrendBar(
                        month: month,
                        maxExpense: maxExpense,
                        highlighted: isSameMonth(month.month, current),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TrendBar extends StatelessWidget {
  const _TrendBar({
    required this.month,
    required this.maxExpense,
    required this.highlighted,
  });

  final MonthSummary month;
  final double maxExpense;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = maxExpense <= 0 ? 0.0 : month.expense / maxExpense;
    final height = month.expense <= 0
        ? 6.0
        : 12 + (ratio.clamp(0, 1).toDouble() * 74);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (month.expense > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                formatCompactRupiah(month.expense)
                    .replaceFirst('Rp ', '')
                    .replaceFirst(' jt', 'jt')
                    .replaceFirst(' rb', 'rb'),
                maxLines: 1,
                overflow: TextOverflow.clip,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 9,
                  color: highlighted
                      ? theme.colorScheme.primary
                      : theme.colorScheme.onSurfaceVariant,
                  fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          Container(
            height: height,
            width: double.infinity,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: highlighted
                    ? [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withValues(alpha: 0.6),
                      ]
                    : [
                        theme.colorScheme.primary.withValues(alpha: 0.28),
                        theme.colorScheme.primary.withValues(alpha: 0.16),
                      ],
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            formatMonthShort(month.month),
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10,
              color: highlighted
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
              fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
