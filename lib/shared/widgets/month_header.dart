import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/formatters.dart';
import '../../core/month_utils.dart';
import '../../providers/app_providers.dart';
import 'month_picker_sheet.dart';

/// Header pemilih bulan yang terhubung ke [selectedMonthProvider].
class MonthHeader extends ConsumerWidget {
  const MonthHeader({super.key, this.margin});

  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final month = ref.watch(selectedMonthProvider);
    final available = ref.watch(availableMonthsProvider).value ?? const [];
    final months = <DateTime>{
      month,
      monthStart(DateTime.now()),
      ...recentMonths(count: 24),
      ...available,
    }.toList()..sort((a, b) => b.compareTo(a));

    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Bulan sebelumnya',
            onPressed: () => ref.read(selectedMonthProvider.notifier).shift(-1),
            icon: const Icon(Icons.chevron_left_rounded),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: () async {
                final picked = await showMonthPicker(
                  context,
                  months: months,
                  selected: month,
                );
                if (picked != null) {
                  ref.read(selectedMonthProvider.notifier).select(picked);
                }
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.calendar_month_rounded,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatMonth(month),
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Bulan berikutnya',
            onPressed: () => ref.read(selectedMonthProvider.notifier).shift(1),
            icon: const Icon(Icons.chevron_right_rounded),
          ),
        ],
      ),
    );
  }
}
