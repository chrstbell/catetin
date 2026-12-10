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
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final systemTint = AppTheme.usesSystemTint(context);
    final ink = systemTint
        ? scheme.onPrimaryContainer
        : (isDark ? Colors.white : AppPalette.navy);
    final sub = systemTint
        ? scheme.onPrimaryContainer.withValues(alpha: 0.75)
        : (isDark ? AppPalette.darkBlueInk : AppPalette.blueInk);
    final tile = systemTint
        ? scheme.surface.withValues(alpha: isDark ? 0.55 : 0.85)
        : (isDark
              ? Colors.white.withValues(alpha: 0.10)
              : Colors.white.withValues(alpha: 0.88));
    final delta = _deltaPercent();
    final hasIncome = summary.income > 0;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: systemTint
              ? [
                  scheme.primaryContainer,
                  Color.alphaBlend(
                    scheme.surface.withValues(alpha: isDark ? 0.35 : 0.6),
                    scheme.primaryContainer,
                  ),
                ]
              : AppPalette.heroGradient(theme.brightness),
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned(
              right: -84,
              top: -92,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      Colors.white.withValues(alpha: isDark ? 0.10 : 0.60),
                      Colors.white.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              left: -46,
              bottom: -68,
              child: Container(
                width: 150,
                height: 150,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: systemTint
                      ? scheme.primary.withValues(alpha: isDark ? 0.18 : 0.12)
                      : AppPalette.blue.withValues(alpha: isDark ? 0.18 : 0.08),
                ),
              ),
            ),
            Positioned(
              right: 26,
              top: 62,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 18,
                color: sub.withValues(alpha: 0.55),
              ),
            ),
            Positioned(
              right: 54,
              top: 96,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 10,
                color: sub.withValues(alpha: 0.4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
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
                            color: sub,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (delta != null)
                        _DeltaChip(delta: delta, ink: ink, isDark: isDark)
                      else
                        _SoftPill(
                          background: tile,
                          child: Text(
                            formatMonthShort(summary.month),
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: ink,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    formatRupiah(summary.expense),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: ink,
                      fontSize: 37,
                      height: 1.05,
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
                      color: sub.withValues(alpha: 0.9),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _HeroStat(
                          label: 'Pemasukan',
                          value: hasIncome
                              ? formatRupiah(summary.income)
                              : 'Belum ada',
                          icon: Icons.south_west_rounded,
                          background: tile,
                          ink: ink,
                          sub: sub,
                          tint: isDark ? AppPalette.mint : AppPalette.mintInk,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _HeroStat(
                          label: 'Selisih',
                          value: hasIncome
                              ? formatSignedRupiah(summary.net)
                              : formatRupiah(-summary.expense),
                          icon: Icons.balance_rounded,
                          background: tile,
                          ink: ink,
                          sub: sub,
                          tint: isDark ? AppPalette.lilac : AppPalette.lilacInk,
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

class _SoftPill extends StatelessWidget {
  const _SoftPill({required this.child, this.background});

  final Widget child;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: background ?? Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: child,
    );
  }
}

class _DeltaChip extends StatelessWidget {
  const _DeltaChip({
    required this.delta,
    required this.ink,
    required this.isDark,
  });

  final double delta;
  final Color ink;
  final bool isDark;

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
    final accent = neutral
        ? ink
        : positive
        ? (isDark ? AppPalette.peach : AppPalette.peachInk)
        : (isDark ? AppPalette.mint : AppPalette.mintInk);
    return _SoftPill(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: accent),
          const SizedBox(width: 4),
          Text(
            neutral ? 'sama' : formatPercent(delta.abs()),
            style: theme.textTheme.labelSmall?.copyWith(
              color: ink,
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
    required this.background,
    required this.ink,
    required this.sub,
    required this.tint,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color background;
  final Color ink;
  final Color sub;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 11),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 13, color: tint),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: sub,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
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
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
