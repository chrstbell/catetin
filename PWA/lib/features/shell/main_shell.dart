import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/app_theme.dart';
import '../../data/local/widget_service.dart';
import '../../data/notifications/push_service.dart';
import '../../providers/app_providers.dart';
import '../../shared/widgets/update_prompt.dart';

class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell>
    with WidgetsBindingObserver {
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  static const _items = [
    _NavItem(Icons.home_outlined, Icons.home_rounded, 'Beranda'),
    _NavItem(Icons.receipt_long_outlined, Icons.receipt_long_rounded, 'Transaksi'),
    _NavItem(Icons.compare_arrows_outlined, Icons.compare_arrows_rounded, 'Bandingkan'),
    _NavItem(Icons.flag_outlined, Icons.flag_rounded, 'Target'),
    _NavItem(Icons.more_horiz_outlined, Icons.more_horiz_rounded, 'Lainnya'),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) {
      if (results.any((result) => result != ConnectivityResult.none)) {
        unawaited(_flushPending());
      }
    });
    unawaited(_bootstrap());
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(_flushPending());
      unawaited(_syncWidget());
    }
  }

  Future<void> _bootstrap() async {
    if (ref.read(pushEnabledProvider)) {
      await PushService.init(ref.read(supabaseProvider));
    }
    await _flushPending();
    await _syncWidget();
    if (!mounted) return;
    if (ref.read(autoUpdateCheckProvider)) {
      unawaited(
        autoCheckForUpdates(
          context,
          notify: ref.read(updateNotifyProvider),
        ),
      );
    }
  }

  Future<void> _flushPending() async {
    try {
      final sent = await ref.read(transactionRepositoryProvider).flushPending();
      if (sent > 0 && mounted) {
        ref.invalidate(transactionsProvider);
        ref.invalidate(availableMonthsProvider);
        ref.invalidate(trendProvider);
      }
    } catch (_) {}
  }

  Future<void> _syncWidget() async {
    // Widget homescreen hanya ada di Android.
    if (kIsWeb) return;
    try {
      final month = ref.read(selectedMonthProvider);
      final summary = await ref.read(summaryProvider(month).future);
      await WidgetService.sync(summary);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final month = ref.watch(selectedMonthProvider);
    ref.listen(summaryProvider(month), (previous, next) {
      next.whenData((summary) {
        unawaited(WidgetService.sync(summary));
      });
    });

    return Scaffold(
      body: widget.navigationShell,
      bottomNavigationBar: _CuteNavBar(
        index: widget.navigationShell.currentIndex,
        items: _items,
        onSelected: (index) {
          widget.navigationShell.goBranch(
            index,
            initialLocation: index == widget.navigationShell.currentIndex,
          );
        },
      ),
    );
  }
}

class _NavItem {
  const _NavItem(this.icon, this.selectedIcon, this.label);

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _CuteNavBar extends StatelessWidget {
  const _CuteNavBar({
    required this.index,
    required this.items,
    required this.onSelected,
  });

  final int index;
  final List<_NavItem> items;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(14, 0, 14, 10),
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: isDark
                ? theme.colorScheme.outlineVariant
                : theme.colorScheme.outlineVariant.withValues(alpha: 0.7),
          ),
          boxShadow: [
            BoxShadow(
              color: (isDark ? Colors.black : AppPalette.navy).withValues(
                alpha: isDark ? 0.4 : 0.08,
              ),
              blurRadius: 24,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          children: [
            for (var i = 0; i < items.length; i++)
              Expanded(
                child: _NavButton(
                  item: items[i],
                  selected: i == index,
                  onTap: () => onSelected(i),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NavButton extends StatelessWidget {
  const _NavButton({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final active = theme.colorScheme.primary;
    final idle = theme.colorScheme.onSurfaceVariant;
    return Semantics(
      label: item.label,
      selected: selected,
      button: true,
      child: Tooltip(
        message: item.label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOutCubic,
                width: 40,
                height: 30,
                decoration: BoxDecoration(
                  color: selected
                      ? theme.colorScheme.primaryContainer
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  selected ? item.selectedIcon : item.icon,
                  size: 21,
                  color: selected ? active : idle,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontSize: 9.5,
                  height: 1,
                  color: selected ? active : idle,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
