import 'package:flutter/material.dart';

import '../../../core/app_theme.dart';
import '../../../core/formatters.dart';
import '../../../data/models/month_summary.dart';

class SpendingHeroCard extends StatelessWidget {
  const SpendingHeroCard({super.key, required this.summary, this.previous});

  final MonthSummary summary;
  final MonthSummary? previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimary;
    final delta = _deltaPercent();
    final hasIncome = summary.income > 0;

    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.primary,
        borderRadius: BorderRadius.circular(30),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Stack(
          children: [
            Positioned(
              right: -46,
              top: -56,
              child: Container(
                width: 168,
                height: 168,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ink.withValues(alpha: 0.09),
                ),
              ),
            ),
            Positioned(
              right: 22,
              top: 64,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: ink.withValues(alpha: 0.55),
              ),
            ),
            Positioned(
              left: -38,
              bottom: -52,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: ink.withValues(alpha: 0.06),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 20, 22, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Pengeluaran bulan ini',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: ink.withValues(alpha: 0.82),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (delta != null)
                        _DeltaChip(delta: delta)
                      else
                        _SoftPill(
                          child: Text(
                            formatMonthShort(summary.month),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    formatRupiah(summary.expense),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: ink,
                      fontSize: 40,
                      height: 1,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    delta == null
                        ? 'Belum ada pembanding bulan lalu'
                        : delta >= 0
                        ? '${formatPercent(delta.abs())} lebih tinggi dari bulan lalu'
                        : '${formatPercent(delta.abs())} lebih hemat dari bulan lalu',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: ink.withValues(alpha: 0.8),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: ink.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _HeroStat(
                            label: 'Pemasukan',
                            value: hasIncome
                                ? formatRupiah(summary.income)
                                : 'Belum ada',
                            icon: Icons.south_west_rounded,
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 32,
                          color: ink.withValues(alpha: 0.22),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: _HeroStat(
                            label: 'Selisih',
                            value: hasIncome
                                ? formatSignedRupiah(summary.net)
                                : formatRupiah(-summary.expense),
                            icon: Icons.balance_rounded,
                          ),
                        ),
                      ],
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

  double? _deltaPercent() {
    final prev = previous;
    if (prev == null || prev.expense <= 0) return null;
    return ((summary.expense - prev.expense) / prev.expense) * 100;
  }
}

class _SoftPill extends StatelessWidget {
  const _SoftPill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(
          context,
        ).colorScheme.onPrimary.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: child,
    );
  }
}

class _DeltaChip extends StatelessWidget {
  const _DeltaChip({required this.delta});

  final double delta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimary;
    final positive = delta > 0;
    final neutral = delta.abs() < 0.05;
    final icon = neutral
        ? Icons.remove_rounded
        : positive
        ? Icons.trending_up_rounded
        : Icons.trending_down_rounded;
    final isDark = theme.brightness == Brightness.dark;
    final color = neutral || isDark
        ? ink
        : positive
        ? AppPalette.lemon
        : AppPalette.mintSoft;
    return _SoftPill(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            neutral ? 'sama' : formatPercent(delta.abs()),
            style: theme.textTheme.labelSmall?.copyWith(
              color: ink,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ink = theme.colorScheme.onPrimary;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 13, color: ink.withValues(alpha: 0.75)),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: ink.withValues(alpha: 0.78),
                  fontWeight: FontWeight.w600,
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
            color: ink,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
