// Versi web tidak punya widget homescreen; semua sinkronisasi dilewati.
import '../models/month_summary.dart';

class WidgetService {
  const WidgetService._();

  static const String androidProvider = 'CatetinWidgetProvider';
  static const String androidSquareProvider = 'CatetinWidgetSquareProvider';

  static Future<void> clear() async {}

  static Future<void> sync(MonthSummary summary) async {}
}
