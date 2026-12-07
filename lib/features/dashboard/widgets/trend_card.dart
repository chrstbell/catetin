import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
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
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 16),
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
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppPalette.lilacSoft,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      'Max ${formatCompactRupiah(maxExpense)}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppPalette.lilac,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 150,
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
        ? 8.0
        : 14 + (ratio.clamp(0, 1).toDouble() * 76);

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
                  fontWeight: highlighted ? FontWeight.w800 : FontWeight.w600,
                ),
              ),
            ),
          Container(
            height: 94,
            width: double.infinity,
            alignment: Alignment.bottomCenter,
            decoration: BoxDecoration(
              color: AppPalette.creamDeep.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.all(3),
            child: Container(
              height: height,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(9),
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: highlighted
                      ? const [AppPalette.coral, Color(0xFFFF9A83)]
                      : [
                          AppPalette.coral.withValues(alpha: 0.55),
                          AppPalette.coral.withValues(alpha: 0.28),
                        ],
                ),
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
              fontWeight: highlighted ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
