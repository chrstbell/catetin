import '../../core/month_utils.dart';

class MonthlyGoal {
  const MonthlyGoal({
    this.id,
    required this.month,
    this.savingsTarget = 0,
    this.spendingBudget = 0,
  });

  final String? id;
  final DateTime month;

  /// Target tabungan (pemasukan - pengeluaran) bulan ini.
  final double savingsTarget;

  /// Batas maksimal pengeluaran bulan ini. `0` berarti tidak diatur.
  final double spendingBudget;

  bool get isEmpty => savingsTarget <= 0 && spendingBudget <= 0;

  factory MonthlyGoal.fromMap(Map<String, dynamic> map) {
    return MonthlyGoal(
      id: map['id'] as String?,
      month: parseDbDate(map['month']) ?? monthStart(DateTime.now()),
      savingsTarget: (map['savings_target'] as num?)?.toDouble() ?? 0,
      spendingBudget: (map['spending_budget'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toUpsertMap() {
    return {
      'month': dbMonth(month),
      'savings_target': savingsTarget,
      'spending_budget': spendingBudget,
    };
  }

  MonthlyGoal copyWith({
    DateTime? month,
    double? savingsTarget,
    double? spendingBudget,
  }) {
    return MonthlyGoal(
      id: id,
      month: month ?? this.month,
      savingsTarget: savingsTarget ?? this.savingsTarget,
      spendingBudget: spendingBudget ?? this.spendingBudget,
    );
  }
}
