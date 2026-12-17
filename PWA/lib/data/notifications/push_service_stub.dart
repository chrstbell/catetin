import 'package:supabase_flutter/supabase_flutter.dart';

/// Versi web: notifikasi push belum diaktifkan, semua panggilan dilewati.
class PushService {
  const PushService._();

  static bool firebaseReady = false;

  static bool get isEnabled => false;

  static Future<void> initLocalNotifications() async {}

  static Future<void> init(SupabaseClient client) async {}

  static Future<void> showLocal(String title, String body) async {}

  static Future<void> disable(SupabaseClient client) async {}

  static Future<void> enable(SupabaseClient client) async {}
}
