import 'dart:convert';
import 'dart:js_interop';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/env.dart';
import '../repositories/device_repository.dart';

@JS('catetinPush.supported')
external bool get _jsSupported;

@JS('catetinPush.permission')
external String get _jsPermission;

@JS('catetinPush.subscribe')
external JSPromise<JSString> _jsSubscribe(JSString vapidPublicKey);

@JS('catetinPush.unsubscribe')
external JSPromise<JSString> _jsUnsubscribe();

/// Web Push untuk PWA: mendaftarkan subscription browser ke tabel `devices`
/// (platform `web`, token berisi JSON endpoint + keys) supaya Edge Function
/// `notify-threshold` bisa mengirim notifikasi walau PWA sedang tertutup.
class PushService {
  const PushService._();

  static const String _pushEnabledKey = 'push_enabled';
  static const String _tokenKey = 'web_push_token';

  static bool _enabled = false;
  static String _lastError = '';

  /// Kompatibel dengan layar lama; di web yang dicek adalah dukungan browser
  /// dan ketersediaan kunci VAPID.
  static bool firebaseReady = true;

  static bool get available =>
      _jsSupported && Env.vapidPublicKey.trim().isNotEmpty;

  static bool get isEnabled => _enabled;

  static String get lastError => _lastError;

  static Future<void> initLocalNotifications() async {}

  static Future<void> init(SupabaseClient client) async {
    if (!available) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final wantPush = prefs.getBool(_pushEnabledKey) ?? false;
      if (!wantPush) return;
      if (_jsPermission != 'granted') return;
      await _subscribe(client);
    } catch (_) {
      _enabled = false;
    }
  }

  static Future<void> enable(SupabaseClient client) async {
    _lastError = '';
    if (!_jsSupported) {
      _enabled = false;
      _lastError =
          'Browser ini belum mendukung notifikasi push. Di iPhone, pasang '
          'dulu Catetin ke layar utama.';
      return;
    }
    if (Env.vapidPublicKey.trim().isEmpty) {
      _enabled = false;
      _lastError = 'Kunci notifikasi web belum diatur.';
      return;
    }
    _enabled = await _subscribe(client);
  }

  static Future<void> disable(SupabaseClient client) async {
    _lastError = '';
    _enabled = false;
    final prefs = await SharedPreferences.getInstance();
    final storedToken = prefs.getString(_tokenKey);
    String? endpoint;
    try {
      final raw = await _jsUnsubscribe().toDart;
      final data = jsonDecode(raw.toDart);
      if (data is Map && data['ok'] == true) {
        endpoint = data['endpoint'] as String?;
      }
    } catch (_) {
      // Tetap hapus token tersimpan walau browser tidak bisa dihubungi.
    }
    final repo = DeviceRepository(client);
    if (storedToken != null && storedToken.isNotEmpty) {
      await repo.removeToken(storedToken);
      await prefs.remove(_tokenKey);
    }
    if (endpoint != null && endpoint.isNotEmpty) {
      await repo.removeWebEndpoint(endpoint);
    }
  }

  static Future<void> showLocal(String title, String body) async {}

  static Future<bool> _subscribe(SupabaseClient client) async {
    final user = client.auth.currentUser;
    if (user == null) {
      _lastError = 'Belum masuk akun.';
      return false;
    }
    try {
      final raw = await _jsSubscribe(Env.vapidPublicKey.toJS).toDart;
      final data = jsonDecode(raw.toDart);
      if (data is! Map || data['ok'] != true) {
        final error = data is Map ? '${data['error'] ?? 'unknown'}' : 'unknown';
        _lastError = _messageForError(error);
        return false;
      }
      final endpoint = data['endpoint'] as String? ?? '';
      final p256dh = data['p256dh'] as String? ?? '';
      final auth = data['auth'] as String? ?? '';
      if (endpoint.isEmpty || p256dh.isEmpty || auth.isEmpty) {
        _lastError = 'Subscription notifikasi dari browser tidak lengkap.';
        return false;
      }
      final token =
          'webpush:${jsonEncode({
            'endpoint': endpoint,
            'keys': {'p256dh': p256dh, 'auth': auth},
          })}';
      final prefs = await SharedPreferences.getInstance();
      final oldToken = prefs.getString(_tokenKey);
      final repo = DeviceRepository(client);
      await repo.registerToken(token, platform: 'web');
      if (oldToken != null && oldToken.isNotEmpty && oldToken != token) {
        await repo.removeToken(oldToken);
      }
      await prefs.setString(_tokenKey, token);
      _lastError = '';
      return true;
    } catch (error) {
      _lastError = 'Gagal mengaktifkan notifikasi: $error';
      return false;
    }
  }

  static String _messageForError(String error) {
    switch (error) {
      case 'unsupported':
        return 'Browser ini belum mendukung notifikasi push. Di iPhone, '
            'pasang dulu Catetin ke layar utama.';
      case 'denied':
        return 'Izin notifikasi ditolak. Aktifkan lewat pengaturan '
            'situs/browser, lalu coba lagi.';
      case 'default':
        return 'Izin notifikasi belum diberikan.';
      case 'vapid_missing':
        return 'Kunci notifikasi web belum diatur.';
      case 'no_keys':
        return 'Subscription notifikasi dari browser tidak lengkap.';
      default:
        return 'Gagal mengaktifkan notifikasi: $error';
    }
  }
}
