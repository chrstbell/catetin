import 'package:supabase_flutter/supabase_flutter.dart';

class DeviceRepository {
  DeviceRepository(this._client);

  final SupabaseClient _client;

  Future<void> registerToken(
    String token, {
    String platform = 'android',
  }) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    await _client.from('devices').upsert({
      'user_id': user.id,
      'fcm_token': token,
      'platform': platform,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    }, onConflict: 'fcm_token');
  }

  Future<void> removeToken(String token) async {
    try {
      await _client.from('devices').delete().eq('fcm_token', token);
    } catch (_) {
      // Tidak masalah kalau token sudah tidak ada.
    }
  }
}
