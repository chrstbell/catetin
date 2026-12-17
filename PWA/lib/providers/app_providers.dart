import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/month_utils.dart';
import '../data/local/pending_store.dart';
import '../data/models/category.dart';
import '../data/models/category_budget.dart';
import '../data/models/month_summary.dart';
import '../data/models/monthly_goal.dart';
import '../data/models/profile.dart';
import '../data/models/txn.dart';
import '../data/notifications/push_service.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/category_repository.dart';
import '../data/repositories/goal_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/transaction_repository.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('SharedPreferences belum di-override'),
);

final supabaseProvider = Provider<SupabaseClient>(
  (ref) => Supabase.instance.client,
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => AuthRepository(ref.watch(supabaseProvider)),
);

/// Provider OAuth yang aktif di proyek Supabase (mis. `google`).
final oauthProvidersProvider = FutureProvider<Set<String>>(
  (ref) => ref.watch(authRepositoryProvider).enabledOAuthProviders(),
);

final authStateProvider = StreamProvider<AuthState>(
  (ref) => ref.watch(supabaseProvider).auth.onAuthStateChange,
);

final currentUserProvider = Provider<User?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.value?.session?.user ??
      Supabase.instance.client.auth.currentUser;
});

final pendingStoreProvider = Provider<PendingStore>((ref) {
  final user = ref.watch(currentUserProvider);
  return PendingStore(ref.watch(sharedPreferencesProvider), user?.id);
});

final categoryRepositoryProvider = Provider<CategoryRepository>(
  (ref) => CategoryRepository(ref.watch(supabaseProvider)),
);

final transactionRepositoryProvider = Provider<TransactionRepository>(
  (ref) => TransactionRepository(
    ref.watch(supabaseProvider),
    ref.watch(pendingStoreProvider),
  ),
);

final goalRepositoryProvider = Provider<GoalRepository>(
  (ref) => GoalRepository(ref.watch(supabaseProvider)),
);

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => ProfileRepository(ref.watch(supabaseProvider)),
);

final categoriesProvider = FutureProvider<List<Category>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(categoryRepositoryProvider).fetchAll();
});

final selectedMonthProvider =
    NotifierProvider<SelectedMonthController, DateTime>(
      SelectedMonthController.new,
    );

class SelectedMonthController extends Notifier<DateTime> {
  @override
  DateTime build() => monthStart(DateTime.now());

  void select(DateTime month) => state = monthStart(month);

  void shift(int delta) => state = addMonths(state, delta);

  void reset() => state = monthStart(DateTime.now());
}

final transactionsProvider = FutureProvider.family<List<Txn>, DateTime>((
  ref,
  month,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(transactionRepositoryProvider).fetchMonth(month);
});

final goalProvider = FutureProvider.family<MonthlyGoal?, DateTime>((
  ref,
  month,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(goalRepositoryProvider).fetchMonth(month);
});

final budgetsProvider = FutureProvider.family<List<CategoryBudget>, DateTime>((
  ref,
  month,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  return ref.watch(goalRepositoryProvider).fetchBudgets(month);
});

final summaryProvider = FutureProvider.family<MonthSummary, DateTime>((
  ref,
  month,
) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) {
    return MonthSummary.build(
      month: month,
      transactions: const [],
      categories: const {},
    );
  }
  final transactions = await ref.watch(transactionsProvider(month).future);
  final goal = await ref.watch(goalProvider(month).future);
  final categories = await ref.watch(categoriesProvider.future);
  return MonthSummary.build(
    month: month,
    transactions: transactions,
    categories: {for (final category in categories) category.id: category},
    goal: goal,
  );
});

final availableMonthsProvider = FutureProvider<List<DateTime>>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const [];
  final months = await ref
      .watch(transactionRepositoryProvider)
      .availableMonths();
  final unique = <DateTime>{...months, monthStart(DateTime.now())};
  final list = unique.toList()..sort((a, b) => b.compareTo(a));
  return list;
});

final trendProvider = FutureProvider<List<MonthSummary>>((ref) async {
  final user = ref.watch(currentUserProvider);
  final current = monthStart(DateTime.now());
  final start = addMonths(current, -5);
  if (user == null) {
    return List.generate(
      6,
      (index) => MonthSummary.build(
        month: addMonths(start, index),
        transactions: const [],
        categories: const {},
      ),
    );
  }
  final transactions = await ref
      .watch(transactionRepositoryProvider)
      .fetchRange(start, current);
  final categories = await ref.watch(categoriesProvider.future);
  final categoryMap = {
    for (final category in categories) category.id: category,
  };
  return List.generate(6, (index) {
    final month = addMonths(start, index);
    final items = transactions
        .where((txn) => isSameMonth(txn.occurredOn, month))
        .toList();
    return MonthSummary.build(
      month: month,
      transactions: items,
      categories: categoryMap,
    );
  });
});

final profileProvider = FutureProvider<Profile?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;
  return ref.watch(profileRepositoryProvider).fetch();
});

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);

class ThemeModeController extends Notifier<ThemeMode> {
  static const String _key = 'theme_mode';

  @override
  ThemeMode build() {
    final value = ref.watch(sharedPreferencesProvider).getString(_key);
    return switch (value) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> setMode(ThemeMode mode) async {
    state = mode;
    await ref.read(sharedPreferencesProvider).setString(_key, mode.name);
  }
}

final pushEnabledProvider = NotifierProvider<PushEnabledController, bool>(
  PushEnabledController.new,
);

class PushEnabledController extends Notifier<bool> {
  static const String _key = 'push_enabled';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? !kIsWeb;

  Future<bool> setEnabled(bool enabled) async {
    final client = ref.read(supabaseProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    if (enabled) {
      await PushService.enable(client);
      final ok = PushService.isEnabled;
      state = ok;
      await prefs.setBool(_key, ok);
      return ok;
    }
    await PushService.disable(client);
    state = false;
    await prefs.setBool(_key, false);
    return true;
  }
}

final autoUpdateCheckProvider =
    NotifierProvider<AutoUpdateCheckController, bool>(
      AutoUpdateCheckController.new,
    );

class AutoUpdateCheckController extends Notifier<bool> {
  static const String _key = 'update_auto_check';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? true;

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await ref.read(sharedPreferencesProvider).setBool(_key, enabled);
  }
}

final updateNotifyProvider = NotifierProvider<UpdateNotifyController, bool>(
  UpdateNotifyController.new,
);

class UpdateNotifyController extends Notifier<bool> {
  static const String _key = 'update_notify';

  @override
  bool build() => ref.watch(sharedPreferencesProvider).getBool(_key) ?? true;

  Future<void> setEnabled(bool enabled) async {
    state = enabled;
    await ref.read(sharedPreferencesProvider).setBool(_key, enabled);
  }
}
