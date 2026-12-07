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
                  background: AppPalette.mintSoft,
                  foreground: AppPalette.mintInk,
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
          background: AppPalette.mintSoft,
          foreground: AppPalette.mintInk,
          accent: AppPalette.mint,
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
          background: AppPalette.lemonSoft,
          foreground: AppPalette.lemonInk,
          accent: summary.expense > summary.spendingBudget
              ? AppPalette.danger
              : AppPalette.coral,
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
    return Material(
      color: background,
      borderRadius: BorderRadius.circular(26),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(26),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 15, 16, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.65),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Icon(icon, size: 18, color: foreground),
                  ),
                  const Spacer(),
                  Icon(
                    Icons.edit_rounded,
                    size: 15,
                    color: foreground.withValues(alpha: 0.7),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: foreground.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: foreground,
                  fontSize: 19,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                caption,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: foreground.withValues(alpha: 0.72),
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: 8,
                  backgroundColor: Colors.white.withValues(alpha: 0.65),
                  color: accent,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                footerLeft,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: foreground,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                footerRight,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: foreground.withValues(alpha: 0.72),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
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
