import 'package:supabase_flutter/supabase_flutter.dart';

/// Versi non-web/non-io (mis. platform tanpa dukungan notifikasi).
class PushService {
  const PushService._();

  static bool firebaseReady = false;

  static bool get isEnabled => false;

  static bool get available => false;

  static String get lastError => '';

  static Future<void> initLocalNotifications() async {}

  static Future<void> init(SupabaseClient client) async {}

  static Future<void> showLocal(String title, String body) async {}

  static Future<void> disable(SupabaseClient client) async {}

  static Future<void> enable(SupabaseClient client) async {}
}
