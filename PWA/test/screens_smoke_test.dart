import 'dart:io';

import 'package:catetin/core/app_theme.dart';
import 'package:catetin/core/month_utils.dart';
import 'package:catetin/data/models/category.dart';
import 'package:catetin/data/models/category_budget.dart';
import 'package:catetin/data/models/month_summary.dart';
import 'package:catetin/data/models/monthly_goal.dart';
import 'package:catetin/data/models/profile.dart';
import 'package:catetin/data/models/txn.dart';
import 'package:catetin/features/categories/categories_screen.dart';
import 'package:catetin/features/compare/compare_screen.dart';
import 'package:catetin/features/dashboard/dashboard_screen.dart';
import 'package:catetin/features/dashboard/widgets/category_breakdown_card.dart';
import 'package:catetin/features/goals/goals_screen.dart';
import 'package:catetin/features/storage/storage_screen.dart';
import 'package:catetin/features/transactions/transactions_screen.dart';
import 'package:catetin/features/updates/updates_screen.dart';
import 'package:catetin/providers/app_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Data contoh dengan nominal besar dan catatan panjang supaya tata letak
/// layar utama ikut teruji saat teksnya panjang.
const _categories = <Category>[
  Category(
    id: 'c1',
    name: 'Makan & Minum',
    type: 'expense',
    icon: 'restaurant',
    color: '#EF4444',
  ),
  Category(
    id: 'c2',
    name: 'Transport',
    type: 'expense',
    icon: 'directions_bus',
    color: '#3B82F6',
  ),
  Category(
    id: 'c3',
    name: 'Prioritas',
    type: 'expense',
    icon: 'home',
    color: '#10B981',
  ),
  Category(
    id: 'c4',
    name: 'Gaji',
    type: 'income',
    icon: 'payments',
    color: '#22C55E',
  ),
];

List<Txn> _txnsFor(DateTime month) {
  final start = monthStart(month);
  return [
    Txn(
      id: 't1',
      categoryId: 'c1',
      type: 'expense',
      amount: 1850000,
      note: 'Makan siang tim dan kopi sore di kafe dekat kantor',
      occurredOn: start.add(const Duration(days: 2)),
      createdAt: start,
    ),
    Txn(
      id: 't2',
      categoryId: 'c2',
      type: 'expense',
      amount: 425000,
      note: 'Bensin',
      occurredOn: start.add(const Duration(days: 4)),
      createdAt: start,
    ),
    Txn(
      id: 't3',
      categoryId: 'c3',
      type: 'expense',
      amount: 3000000,
      note: 'Sewa kos',
      occurredOn: start.add(const Duration(days: 1)),
      createdAt: start,
    ),
    Txn(
      id: 't4',
      categoryId: 'c1',
      type: 'expense',
      amount: 12500000,
      note: 'Belanja bulanan sekaligus untuk kebutuhan dapur dan kebersihan',
      occurredOn: start.add(const Duration(days: 9)),
      createdAt: start,
    ),
    Txn(
      id: 't5',
      categoryId: null,
      type: 'expense',
      amount: 75000,
      note: null,
      occurredOn: start.add(const Duration(days: 6)),
      createdAt: start,
    ),
    Txn(
      id: 't6',
      categoryId: 'c4',
      type: 'income',
      amount: 18500000,
      note: 'Gaji bulanan',
      occurredOn: start.add(const Duration(days: 3)),
      createdAt: start,
    ),
  ];
}

void main() async {
  // Font bawaan flutter_test (Ahem) membuat setiap huruf selebar font-size,
  // jauh lebih lebar dari font asli sehingga uji tata letak jadi pesimistis.
  // Kalau tersedia, pakai font sistem agar ukuran teks realistis.
  var realisticFont = false;
  const skipSystemFont = bool.fromEnvironment('NO_SYSTEM_FONT');
  const fontCandidates = [
    'C:/Windows/Fonts/segoeui.ttf',
    'C:/Windows/Fonts/arial.ttf',
    '/System/Library/Fonts/SFNS.ttf',
    '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
  ];
  for (final path in fontCandidates) {
    if (skipSystemFont) break;
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = await file.readAsBytes();
    final loader = FontLoader('Roboto')
      ..addFont(Future.value(ByteData.sublistView(bytes)));
    await loader.load();
    realisticFont = true;
    break;
  }

  final current = monthStart(DateTime.now());
  final months = [current, addMonths(current, -1), addMonths(current, -2)];
  final goal = MonthlyGoal(
    month: current,
    savingsTarget: 2000000,
    spendingBudget: 5000000,
  );
  final categories = {for (final c in _categories) c.id: c};

  MonthSummary summaryFor(DateTime month) => MonthSummary.build(
    month: month,
    transactions: _txnsFor(month),
    categories: categories,
    goal: isSameMonth(month, current) ? goal : null,
  );

  Future<void> pumpScreen(
    WidgetTester tester,
    Widget screen, {
    Size size = const Size(390, 844),
  }) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    // Daftar override dibiarkan tanpa anotasi tipe: Riverpod 3 tidak
    // mengekspor nama tipe `Override` dari flutter_riverpod.
    final overrides = [
      sharedPreferencesProvider.overrideWithValue(prefs),
      currentUserProvider.overrideWithValue(null),
      categoriesProvider.overrideWith((ref) async => _categories),
      availableMonthsProvider.overrideWith((ref) async => months),
      summaryProvider.overrideWith((ref, month) async => summaryFor(month)),
      transactionsProvider.overrideWith((ref, month) async => _txnsFor(month)),
      goalProvider.overrideWith(
        (ref, month) async => isSameMonth(month, current) ? goal : null,
      ),
      budgetsProvider.overrideWith(
        (ref, month) async => [
          CategoryBudget(categoryId: 'c1', month: month, amount: 2500000),
          CategoryBudget(categoryId: 'c2', month: month, amount: 500000),
        ],
      ),
      trendProvider.overrideWith(
        (ref) async => [for (final m in months.reversed) summaryFor(m)],
      ),
      profileProvider.overrideWith(
        (ref) async => const Profile(
          id: 'u1',
          email: 'budi@contoh.id',
          displayName: 'Budi',
        ),
      ),
    ];

    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides,
        child: MaterialApp(theme: AppTheme.light(), home: screen),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('dashboard tampil tanpa overflow', (tester) async {
    await pumpScreen(tester, const DashboardScreen());
    expect(find.text('Tren 6 bulan'), findsOneWidget);
    final card = tester.getSize(find.byType(CategoryBreakdownCard));
    expect(card.width, moreOrLessEquals(390 - 32, epsilon: 0.5));
    expect(tester.takeException(), isNull);
  });

  testWidgets('transaksi tampil tanpa overflow', (tester) async {
    await pumpScreen(tester, const TransactionsScreen());
    expect(find.textContaining('Makan siang'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bandingkan bulan tampil tanpa overflow', (tester) async {
    await pumpScreen(tester, const CompareScreen());
    expect(tester.takeException(), isNull);
  });

  testWidgets('target & budget tampil tanpa overflow', (tester) async {
    await pumpScreen(tester, const GoalsScreen());
    expect(tester.takeException(), isNull);
  });

  testWidgets('kategori tampil tanpa overflow', (tester) async {
    await pumpScreen(tester, const CategoriesScreen());
    expect(find.text('Makan & Minum'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('penyimpanan tampil tanpa overflow', (tester) async {
    const channel = MethodChannel('catetin/storage');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      channel,
      (call) async {
        if (call.method == 'appStorage') {
          return <String, dynamic>{
            'app': 40 * 1024 * 1024,
            'data': 3 * 1024 * 1024,
            'cache': 2 * 1024 * 1024,
            'deviceTotal': 128 * 1024 * 1024 * 1024,
          };
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    await pumpScreen(tester, const StorageScreen());
    expect(find.text('Penyimpanan'), findsOneWidget);
    expect(find.text('Data aplikasi'), findsOneWidget);
    expect(find.text('45 MB terpakai'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('pembaruan & catatan rilis tampil', (tester) async {
    await pumpScreen(tester, const UpdatesScreen());
    expect(find.text('Pembaruan'), findsOneWidget);
    expect(find.text('Otomatis memeriksa pembaruan'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(find.text('Catatan rilis'), 300);
    expect(find.text('Catatan rilis'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Versi 1.7.0 (PWA)'), 300);
    expect(find.text('Versi 1.7.0 (PWA)'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Versi 1.6.1'), 300);
    expect(find.text('Versi 1.6.1'), findsOneWidget);
    final showMore = find.text('Tampilkan 7 catatan rilis lainnya');
    await tester.scrollUntilVisible(showMore, 300);
    expect(showMore, findsOneWidget);
    await tester.tap(showMore);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Versi 1.0.0'), 400);
    expect(find.text('Versi 1.0.0'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dashboard & target rapi di layar kecil 320dp', (tester) async {
    await pumpScreen(
      tester,
      const DashboardScreen(),
      size: const Size(320, 700),
    );
    expect(tester.takeException(), isNull);

    await pumpScreen(tester, const GoalsScreen(), size: const Size(320, 700));
    expect(tester.takeException(), isNull);
  }, skip: !realisticFont);
}
