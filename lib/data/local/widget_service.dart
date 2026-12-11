import 'package:home_widget/home_widget.dart';

import '../../core/formatters.dart';
import '../models/month_summary.dart';

/// Menyinkronkan ringkasan bulan berjalan ke widget homescreen Android.
class WidgetService {
  const WidgetService._();

  // home_widget menempelkan applicationId secara otomatis, jadi cukup nama kelas.
  static const String androidProvider = 'CatetinWidgetProvider';
  static const String androidSquareProvider = 'CatetinWidgetSquareProvider';

  static const String keyMonth = 'duit_month';
  static const String keySpent = 'duit_spent';
  static const String keySpentCompact = 'duit_spent_compact';
  static const String keyIncome = 'duit_income';
  static const String keyGoal = 'duit_goal';
  static const String keySaved = 'duit_saved';
  static const String keyCaption = 'duit_caption';
  static const String keyProgress = 'duit_progress';

  static String? _lastSignature;

  static Future<void> clear() async {
    _lastSignature = null;
    try {
      await HomeWidget.saveWidgetData<String>(keyMonth, 'Belum ada data');
      await HomeWidget.saveWidgetData<String>(keySpent, 'Rp 0');
      await HomeWidget.saveWidgetData<String>(keySpentCompact, 'Rp 0');
      await HomeWidget.saveWidgetData<String>(keyIncome, 'Rp 0');
      await HomeWidget.saveWidgetData<String>(keyGoal, 'Belum diatur');
      await HomeWidget.saveWidgetData<String>(keySaved, 'Rp 0');
      await HomeWidget.saveWidgetData<String>(keyCaption, 'Buka aplikasi');
      await HomeWidget.saveWidgetData<int>(keyProgress, 0);
      await HomeWidget.updateWidget(androidName: androidProvider);
      await HomeWidget.updateWidget(androidName: androidSquareProvider);
    } catch (_) {}
  }

  static Future<void> sync(MonthSummary summary) async {
    final signature = [
      summary.month.toIso8601String(),
      summary.expense,
      summary.income,
      summary.savingsTarget,
      summary.spendingBudget,
    ].join('|');
    if (signature == _lastSignature) return;
    _lastSignature = signature;

    final goalLabel = summary.savingsTarget > 0
        ? formatRupiah(summary.savingsTarget)
        : 'Belum diatur';
    final caption = summary.spendingBudget > 0
        ? 'Sisa budget ${formatRupiah(summary.budgetRemaining)}'
        : 'Budget belum diatur';

    try {
      await HomeWidget.saveWidgetData<String>(
        keyMonth,
        formatMonth(summary.month),
      );
      await HomeWidget.saveWidgetData<String>(
        keySpent,
        formatRupiah(summary.expense),
      );
      await HomeWidget.saveWidgetData<String>(
        keySpentCompact,
        formatCompactRupiah(summary.expense),
      );
      await HomeWidget.saveWidgetData<String>(
        keyIncome,
        formatRupiah(summary.income),
      );
      await HomeWidget.saveWidgetData<String>(keyGoal, goalLabel);
      await HomeWidget.saveWidgetData<String>(
        keySaved,
        formatRupiah(summary.net),
      );
      await HomeWidget.saveWidgetData<String>(keyCaption, caption);
      await HomeWidget.saveWidgetData<int>(
        keyProgress,
        (summary.savingsProgress * 100).clamp(0, 100).round(),
      );
      await HomeWidget.updateWidget(androidName: androidProvider);
      await HomeWidget.updateWidget(androidName: androidSquareProvider);
    } catch (_) {
      // Widget tidak tersedia (mis. saat unit test) — abaikan.
    }
  }
}
