import 'package:flutter/material.dart';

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
    final hasGoal = summary.savingsTarget > 0 || summary.spendingBudget > 0;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.savings_rounded,
                    size: 20,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Target hemat', style: theme.textTheme.titleMedium),
                      Text(
                        hasGoal
                            ? 'Tabungan bulan ini'
                            : 'Belum diatur untuk bulan ini',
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
            if (!hasGoal) ...[
              const SizedBox(height: 12),
              Text(
                'Tetapkan target tabungan dan batas pengeluaran supaya '
                'uangmu punya arah yang jelas.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: FilledButton.tonal(
                  onPressed: onEdit,
                  child: const Text('Atur target sekarang'),
                ),
              ),
            ] else ...[
              if (summary.savingsTarget > 0) ...[
                const SizedBox(height: 16),
                _AmountRow(
                  label: 'Tersimpan',
                  value: formatRupiah(summary.net),
                  secondary: 'dari ${formatRupiah(summary.savingsTarget)}',
                ),
                const SizedBox(height: 8),
                _ProgressBar(
                  value: summary.savingsProgress.clamp(0, 1).toDouble(),
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(height: 6),
                Text(
                  '${formatPercent(summary.savingsProgress * 100)} dari target',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (summary.spendingBudget > 0) ...[
                const SizedBox(height: 16),
                _AmountRow(
                  label: 'Budget pengeluaran',
                  value: formatRupiah(summary.expense),
                  secondary: 'dari ${formatRupiah(summary.spendingBudget)}',
                ),
                const SizedBox(height: 8),
                _ProgressBar(
                  value: (summary.budgetProgress ?? 0).clamp(0, 1).toDouble(),
                  color:
                      summary.spendingBudget > 0 &&
                          summary.expense > summary.spendingBudget
                      ? theme.colorScheme.error
                      : const Color(0xFFE5A33B),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        summary.budgetRemaining >= 0
                            ? 'Sisa ${formatRupiah(summary.budgetRemaining)}'
                            : 'Lewat ${formatRupiah(-summary.budgetRemaining)}',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: summary.budgetRemaining >= 0
                              ? theme.colorScheme.onSurfaceVariant
                              : theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (summary.safeToSpend != null)
                      Text(
                        'Aman ${formatRupiah(summary.safeToSpend!)}/hari',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ],
              if (summary.savingsTarget <= 0 && summary.spendingBudget > 0) ...[
                const SizedBox(height: 12),
                Text(
                  'Tambahkan target tabungan supaya progress hemat ikut terhitung.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}

class _AmountRow extends StatelessWidget {
  const _AmountRow({
    required this.label,
    required this.value,
    required this.secondary,
  });

  final String label;
  final String value;
  final String secondary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 2),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                secondary,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.value, required this.color});

  final double value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: value,
        minHeight: 9,
        backgroundColor: theme.colorScheme.surfaceContainerHighest,
        color: color,
      ),
    );
  }
}
