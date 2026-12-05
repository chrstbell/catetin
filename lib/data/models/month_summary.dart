import '../../core/month_utils.dart';
import 'category.dart';
import 'monthly_goal.dart';
import 'txn.dart';

class CategoryBreakdown {
  const CategoryBreakdown({
    required this.categoryId,
    required this.name,
    required this.icon,
    required this.color,
    required this.amount,
    required this.count,
  });

  final String? categoryId;
  final String name;
  final String icon;
  final String color;
  final double amount;
  final int count;
}

class MonthSummary {
  const MonthSummary({
    required this.month,
    required this.income,
    required this.expense,
    required this.transactionCount,
    required this.breakdown,
    this.goal,
  });

  final DateTime month;
  final double income;
  final double expense;
  final int transactionCount;
  final List<CategoryBreakdown> breakdown;
  final MonthlyGoal? goal;

  double get net => income - expense;

  double get savingsTarget => goal?.savingsTarget ?? 0;

  double get spendingBudget => goal?.spendingBudget ?? 0;

  bool get hasData => transactionCount > 0;

  double get budgetRemaining => spendingBudget - expense;

  double? get budgetProgress =>
      spendingBudget <= 0 ? null : expense / spendingBudget;

  double get savingsProgress {
    if (savingsTarget <= 0) return 0;
    return (net / savingsTarget).clamp(0, 2).toDouble();
  }

  /// Batas belanja aman per hari untuk sisa bulan ini.
  ///
  /// Prioritas: budget pengeluaran. Kalau tidak diatur, pakai
  /// `pemasukan - target tabungan`.
  double? get safeToSpend {
    double? allowance;
    if (spendingBudget > 0) {
      allowance = spendingBudget - expense;
    } else if (income > 0 && savingsTarget > 0) {
      allowance = income - savingsTarget - expense;
    }
    if (allowance == null) return null;
    final days = remainingDaysInMonth(month);
    if (days <= 0) return null;
    return allowance / days;
  }

  factory MonthSummary.build({
    required DateTime month,
    required List<Txn> transactions,
    required Map<String, Category> categories,
    MonthlyGoal? goal,
  }) {
    var income = 0.0;
    var expense = 0.0;
    final grouped = <String?, _BreakdownAccumulator>{};

    for (final txn in transactions) {
      if (txn.isExpense) {
        expense += txn.amount;
        final accumulator = grouped.putIfAbsent(
          txn.categoryId,
          () => _BreakdownAccumulator(),
        );
        accumulator.amount += txn.amount;
        accumulator.count += 1;
      } else {
        income += txn.amount;
      }
    }

    final breakdown = grouped.entries.map((entry) {
      final category = entry.key == null ? null : categories[entry.key];
      return CategoryBreakdown(
        categoryId: entry.key,
        name: category?.name ?? 'Tanpa kategori',
        icon: category?.icon ?? 'more_horiz',
        color: category?.color ?? '#64748B',
        amount: entry.value.amount,
        count: entry.value.count,
      );
    }).toList()..sort((a, b) => b.amount.compareTo(a.amount));

    return MonthSummary(
      month: monthStart(month),
      income: income,
      expense: expense,
      transactionCount: transactions.length,
      breakdown: breakdown,
      goal: goal,
    );
  }
}

class _BreakdownAccumulator {
  double amount = 0;
  int count = 0;
}
