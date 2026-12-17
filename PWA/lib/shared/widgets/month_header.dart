import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/app_theme.dart';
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

    final isDark = theme.brightness == Brightness.dark;
    final systemTint = AppTheme.usesSystemTint(context);
    return Container(
      margin: margin,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark
              ? theme.colorScheme.outlineVariant
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppPalette.navy.withValues(alpha: 0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
      ),
      child: Row(
        children: [
          _ArrowButton(
            icon: Icons.chevron_left_rounded,
            tooltip: 'Bulan sebelumnya',
            onTap: () => ref.read(selectedMonthProvider.notifier).shift(-1),
          ),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(14),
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
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: systemTint
                            ? theme.colorScheme.primaryContainer
                            : AppPalette.blueSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        Icons.calendar_month_rounded,
                        size: 17,
                        color: systemTint
                            ? theme.colorScheme.onPrimaryContainer
                            : AppPalette.blue,
                      ),
                    ),
                    const SizedBox(width: 9),
                    Flexible(
                      child: Text(
                        formatMonth(month),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          _ArrowButton(
            icon: Icons.chevron_right_rounded,
            tooltip: 'Bulan berikutnya',
            onTap: () => ref.read(selectedMonthProvider.notifier).shift(1),
          ),
        ],
      ),
    );
  }
}

class _ArrowButton extends StatelessWidget {
  const _ArrowButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Tooltip(
      message: tooltip,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.55,
            ),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            size: 22,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
