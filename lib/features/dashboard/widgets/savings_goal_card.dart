import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../data/models/month_summary.dart';

class SavingsGoalCard extends StatelessWidget {
  const SavingsGoalCard({
    super.key,
    required this.summary,
    required this.onEdit,
  });

  final MonthSummary summary;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasSavings = summary.savingsTarget > 0;
    final hasBudget = summary.spendingBudget > 0;

    if (!hasSavings && !hasBudget) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: theme.colorScheme.outlineVariant.withValues(alpha: 0.55),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const _IconBubble(
                  icon: Icons.savings_rounded,
                  background: AppPalette.blueSoft,
                  foreground: AppPalette.blueInk,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Target hemat',
                        style: theme.textTheme.titleMedium,
                      ),
                      Text(
                        'Belum diatur untuk bulan ini',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Atur target',
                  onPressed: onEdit,
                  icon: const Icon(Icons.edit_rounded),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Tetapkan target tabungan dan batas pengeluaran supaya uangmu '
              'punya arah yang jelas.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.tonal(
              onPressed: onEdit,
              child: const Text('Atur target sekarang'),
            ),
          ],
        ),
      );
    }

    final tiles = <Widget>[
      if (hasSavings)
        _GoalTile(
          icon: Icons.savings_rounded,
          background: AppPalette.blueSoft,
          foreground: AppPalette.blueInk,
          accent: AppPalette.blue,
          label: 'Target hemat',
          value: formatRupiah(summary.net),
          caption: 'dari ${formatRupiah(summary.savingsTarget)}',
          progress: summary.savingsProgress.clamp(0, 1).toDouble(),
          footerLeft: '${formatPercent(summary.savingsProgress * 100)} target',
          footerRight: summary.net >= summary.savingsTarget
              ? 'Lebih ${formatRupiah(summary.net - summary.savingsTarget)}'
              : 'Kurang ${formatRupiah(summary.savingsTarget - summary.net)}',
          onTap: onEdit,
        ),
      if (hasBudget)
        _GoalTile(
          icon: Icons.account_balance_wallet_rounded,
          background: AppPalette.peachSoft,
          foreground: AppPalette.peachInk,
          accent: summary.expense > summary.spendingBudget
              ? AppPalette.danger
              : AppPalette.peach,
          label: 'Budget',
          value: formatRupiah(summary.expense),
          caption: 'dari ${formatRupiah(summary.spendingBudget)}',
          progress: (summary.budgetProgress ?? 0).clamp(0, 1).toDouble(),
          footerLeft: summary.budgetRemaining >= 0
              ? 'Sisa ${formatRupiah(summary.budgetRemaining)}'
              : 'Lewat ${formatRupiah(-summary.budgetRemaining)}',
          footerRight: summary.safeToSpend != null
              ? '${formatRupiah(summary.safeToSpend!)}/hari'
              : 'Bulan ini',
          onTap: onEdit,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = tiles.length == 1 || constraints.maxWidth < 340;
        if (stack) {
          return Column(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                tiles[i],
                if (i != tiles.length - 1) const SizedBox(height: 12),
              ],
            ],
          );
        }
        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[0]),
              const SizedBox(width: 12),
              Expanded(child: tiles[1]),
            ],
          ),
        );
      },
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.icon,
    required this.background,
    required this.foreground,
    required this.accent,
    required this.label,
    required this.value,
    required this.caption,
    required this.progress,
    required this.footerLeft,
    required this.footerRight,
    required this.onTap,
  });

  final IconData icon;
  final Color background;
  final Color foreground;
  final Color accent;
  final String label;
  final String value;
  final String caption;
  final double progress;
  final String footerLeft;
  final String footerRight;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isDark
              ? theme.colorScheme.outlineVariant
              : theme.colorScheme.outlineVariant.withValues(alpha: 0.55),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: AppPalette.navy.withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 13),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: background,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Icon(icon, size: 18, color: foreground),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.edit_rounded,
                      size: 15,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontSize: 19,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  caption,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  footerLeft,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurface,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  footerRight,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconBubble extends StatelessWidget {
  const _IconBubble({
    required this.icon,
    required this.background,
    required this.foreground,
  });

  final IconData icon;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, color: foreground, size: 22),
    );
  }
}
