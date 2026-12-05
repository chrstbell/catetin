import 'package:flutter/material.dart';

import '../../../core/formatters.dart';
import '../../../data/models/month_summary.dart';

class SpendingHeroCard extends StatelessWidget {
  const SpendingHeroCard({super.key, required this.summary, this.previous});

  final MonthSummary summary;
  final MonthSummary? previous;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final delta = _deltaPercent();
    final hasIncome = summary.income > 0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF082F28), Color(0xFF0E7C66), Color(0xFF189C80)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              right: -36,
              top: -48,
              child: Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.06),
                ),
              ),
            ),
            Positioned(
              right: 36,
              bottom: -60,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withValues(alpha: 0.05),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.account_balance_wallet_rounded,
                        color: Colors.white70,
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'PENGELUARAN BULAN INI',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: Colors.white70,
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (delta != null)
                        _DeltaChip(delta: delta)
                      else
                        Text(
                          formatMonthShort(summary.month),
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    formatRupiah(summary.expense),
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontSize: 38,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    delta == null
                        ? 'Belum ada pembanding bulan lalu'
                        : delta >= 0
                        ? '${formatPercent(delta.abs())} lebih tinggi dari bulan lalu'
                        : '${formatPercent(delta.abs())} lebih hemat dari bulan lalu',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.72),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    height: 1,
                    color: Colors.white.withValues(alpha: 0.16),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroStat(
                          label: 'Pemasukan',
                          value: hasIncome
                              ? formatRupiah(summary.income)
                              : 'Belum dicatat',
                          icon: Icons.south_west_rounded,
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 34,
                        color: Colors.white.withValues(alpha: 0.16),
                      ),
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

class _DeltaChip extends StatelessWidget {
  const _DeltaChip({required this.delta});

  final double delta;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final positive = delta > 0;
    final neutral = delta.abs() < 0.05;
    final icon = neutral
        ? Icons.remove_rounded
        : positive
        ? Icons.trending_up_rounded
        : Icons.trending_down_rounded;
    final color = neutral
        ? Colors.white
        : positive
        ? const Color(0xFFFFC46B)
        : const Color(0xFF8AF0C7);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            neutral ? 'sama' : formatPercent(delta.abs()),
            style: theme.textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w700,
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 14, color: Colors.white70),
            const SizedBox(width: 6),
            Text(
              label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: Colors.white70,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: theme.textTheme.titleSmall?.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
