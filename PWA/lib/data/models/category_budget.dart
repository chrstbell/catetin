import '../../core/month_utils.dart';

class CategoryBudget {
  const CategoryBudget({
    this.id,
    required this.categoryId,
    required this.month,
    required this.amount,
  });

  final String? id;
  final String categoryId;
  final DateTime month;
  final double amount;

  factory CategoryBudget.fromMap(Map<String, dynamic> map) {
    return CategoryBudget(
      id: map['id'] as String?,
      categoryId: map['category_id'] as String,
      month: parseDbDate(map['month']) ?? monthStart(DateTime.now()),
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
    );
  }

  Map<String, dynamic> toUpsertMap() {
    return {
      'category_id': categoryId,
      'month': dbMonth(month),
      'amount': amount,
    };
  }
}
