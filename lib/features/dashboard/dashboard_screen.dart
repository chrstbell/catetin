import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_theme.dart';
import '../../core/month_utils.dart';
import '../../data/models/category.dart';
import '../../data/models/profile.dart';
import '../../data/models/txn.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/empty_state.dart';
import '../../shared/widgets/month_header.dart';
import '../../shared/widgets/section_header.dart';
import '../../shared/widgets/transaction_tile.dart';
import '../transactions/transaction_editor_sheet.dart';
import 'widgets/category_breakdown_card.dart';
import 'widgets/savings_goal_card.dart';
import 'widgets/spending_hero_card.dart';
import 'widgets/trend_card.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final month = ref.watch(selectedMonthProvider);
    final summaryAsync = ref.watch(summaryProvider(month));
    final previous = ref.watch(summaryProvider(previousMonth(month))).value;
    final categories = ref.watch(categoriesProvider).value ?? const [];
    final categoryMap = {
      for (final category in categories) category.id: category,
    };
    final transactions =
        ref.watch(transactionsProvider(month)).value ?? const [];
    final trend = ref.watch(trendProvider).value ?? const [];
    final profile = ref.watch(profileProvider).value;
    final pendingCount = transactions.where((txn) => txn.isPending).length;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showTransactionEditor(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Catat'),
      ),
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref, month),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
            children: [
              _GreetingHeader(profile: profile),
              const SizedBox(height: 16),
              const MonthHeader(),
              const SizedBox(height: 14),
              if (pendingCount > 0) ...[
                _PendingBanner(
                  count: pendingCount,
                  onRetry: () async {
                    await ref
                        .read(transactionRepositoryProvider)
                        .flushPending();
                    ref.invalidate(transactionsProvider);
                    ref.invalidate(availableMonthsProvider);
                    ref.invalidate(trendProvider);
                  },
                ),
                const SizedBox(height: 14),
              ],
              summaryAsync.when(
                loading: () => const _LoadingCard(),
                error: (error, _) => _ErrorCard(
                  error: error,
                  onRetry: () => _refresh(ref, month),
                ),
                data: (summary) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SpendingHeroCard(summary: summary, previous: previous),
                    const SizedBox(height: 14),
                    SavingsGoalCard(
                      summary: summary,
                      onEdit: () => context.go('/goals'),
                    ),
                    const SizedBox(height: 14),
                    CategoryBreakdownCard(summary: summary),
                    if (trend.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      TrendCard(months: trend),
                    ],
                    const SizedBox(height: 14),
                    _RecentTransactionsCard(
                      transactions: transactions,
                      categoryMap: categoryMap,
                      onSeeAll: () => context.go('/transactions'),
                      onTap: (txn) => showTransactionEditor(context, txn: txn),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _refresh(WidgetRef ref, DateTime month) async {
    ref.invalidate(transactionsProvider);
    ref.invalidate(goalProvider);
    ref.invalidate(categoriesProvider);
    ref.invalidate(availableMonthsProvider);
    ref.invalidate(trendProvider);
    ref.invalidate(profileProvider);
    try {
      await ref.read(summaryProvider(month).future);
    } catch (_) {}
  }
}

class _GreetingHeader extends StatelessWidget {
  const _GreetingHeader({this.profile});

  final Profile? profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final systemTint = AppTheme.usesSystemTint(context);
    final hour = DateTime.now().hour;
    final greeting = hour < 11
        ? 'Selamat pagi'
        : hour < 15
        ? 'Selamat siang'
        : hour < 18
        ? 'Selamat sore'
        : 'Selamat malam';
    final label = profile?.label ?? 'Pengguna';
    final initial = label.trim().isEmpty
        ? 'D'
        : label.trim().substring(0, 1).toUpperCase();

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    greeting,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Icon(
                    Icons.auto_awesome_rounded,
                    size: 13,
                    color: systemTint
                        ? scheme.primary.withValues(alpha: 0.75)
                        : AppPalette.blue.withValues(alpha: 0.75),
                  ),
                ],
              ),
              const SizedBox(height: 1),
              Text(
                'Hai, $label',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.headlineSmall?.copyWith(fontSize: 27),
              ),
              Text(
                'Mau catat apa hari ini?',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: systemTint ? scheme.primaryContainer : AppPalette.blueSoft,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: theme.colorScheme.surface,
                  width: 2,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                initial,
                style: theme.textTheme.titleLarge?.copyWith(
                  color: systemTint
                      ? scheme.onPrimaryContainer
                      : AppPalette.blueInk,
                  fontSize: 22,
                ),
              ),
            ),
            Positioned(
              right: -2,
              bottom: -2,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: AppPalette.mint,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: theme.scaffoldBackgroundColor,
                    width: 2.4,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _RecentTransactionsCard extends StatelessWidget {
  const _RecentTransactionsCard({
    required this.transactions,
    required this.categoryMap,
    required this.onSeeAll,
    required this.onTap,
  });

  final List<Txn> transactions;
  final Map<String, Category> categoryMap;
  final VoidCallback onSeeAll;
  final ValueChanged<Txn> onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final systemTint = AppTheme.usesSystemTint(context);
    final items = transactions.take(4).toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: systemTint
                        ? scheme.primaryContainer
                        : AppPalette.blueSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    size: 20,
                    color: systemTint
                        ? scheme.onPrimaryContainer
                        : AppPalette.blue,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: SectionHeader(
                    title: 'Transaksi terakhir',
                    actionLabel: 'Lihat semua',
                    onAction: onSeeAll,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            if (items.isEmpty)
              const EmptyState(
                icon: Icons.receipt_long_rounded,
                title: 'Belum ada transaksi',
                message:
                    'Tekan tombol Catat untuk mulai mencatat pengeluaran pertamamu.',
                compact: true,
              )
            else
              for (final txn in items)
                TransactionTile(
                  txn: txn,
                  category: txn.categoryId == null
                      ? null
                      : categoryMap[txn.categoryId],
                  onTap: () => onTap(txn),
                ),
            if (items.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    '${transactions.length} transaksi bulan ini',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _PendingBanner extends StatelessWidget {
  const _PendingBanner({required this.count, required this.onRetry});

  final int count;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: AppPalette.lemonSoft,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.cloud_off_rounded,
            size: 18,
            color: AppPalette.lemonInk,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '$count transaksi menunggu koneksi.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: AppPalette.lemonInk,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: AppPalette.lemonInk,
              minimumSize: const Size(0, 34),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('Kirim'),
          ),
        ],
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: SizedBox(
        height: 260,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              'Memuat ringkasan...',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppPalette.dangerSoft,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Icon(
                Icons.cloud_off_rounded,
                size: 26,
                color: theme.colorScheme.error,
              ),
            ),
            const SizedBox(height: 12),
            Text('Gagal memuat data', style: theme.textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(
              error.toString(),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
