import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/month_utils.dart';
import '../models/category_budget.dart';
import '../models/monthly_goal.dart';

class GoalRepository {
  GoalRepository(this._client);

  final SupabaseClient _client;

  Future<MonthlyGoal?> fetchMonth(DateTime month) async {
    final row = await _client
        .from('monthly_goals')
        .select()
        .eq('month', dbMonth(month))
        .maybeSingle();
    if (row == null) return null;
    return MonthlyGoal.fromMap(row);
  }

  Future<MonthlyGoal> upsert(MonthlyGoal goal) async {
    final row = await _client
        .from('monthly_goals')
        .upsert(goal.toUpsertMap(), onConflict: 'user_id,month')
        .select()
        .single();
    return MonthlyGoal.fromMap(row);
  }

  Future<List<CategoryBudget>> fetchBudgets(DateTime month) async {
    final rows = await _client
        .from('category_budgets')
        .select()
        .eq('month', dbMonth(month));
    return rows.map(CategoryBudget.fromMap).toList();
  }

  Future<void> upsertBudget(CategoryBudget budget) async {
    await _client
        .from('category_budgets')
        .upsert(budget.toUpsertMap(), onConflict: 'user_id,category_id,month');
  }

  Future<void> deleteBudget(String categoryId, DateTime month) async {
    await _client
        .from('category_budgets')
        .delete()
        .eq('category_id', categoryId)
        .eq('month', dbMonth(month));
  }
}
