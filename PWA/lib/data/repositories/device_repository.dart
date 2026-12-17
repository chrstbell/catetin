import 'dart:convert';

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

  /// Menghapus subscription web (platform `web`) yang endpoint-nya cocok.
  Future<void> removeWebEndpoint(String endpoint) async {
    final user = _client.auth.currentUser;
    if (user == null) return;
    try {
      final rows = await _client
          .from('devices')
          .select('fcm_token')
          .eq('user_id', user.id)
          .eq('platform', 'web');
      for (final row in rows) {
        final token = row['fcm_token'] as String?;
        if (token == null || !token.startsWith('webpush:')) continue;
        try {
          final data = jsonDecode(token.substring('webpush:'.length));
          if (data is Map && data['endpoint'] == endpoint) {
            await _client.from('devices').delete().eq('fcm_token', token);
          }
        } catch (_) {
          // Lewati baris yang bukan JSON valid.
        }
      }
    } catch (_) {
      // Pembersihan opsional; subscription lama akan dibuang server saat 410.
    }
  }
}
