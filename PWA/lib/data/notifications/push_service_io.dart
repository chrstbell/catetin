import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../repositories/device_repository.dart';

/// Menangani izin notifikasi, token FCM, dan notifikasi saat app terbuka.
class PushService {
  const PushService._();

  static bool firebaseReady = false;

  static final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  static const AndroidNotificationChannel _channel = AndroidNotificationChannel(
    'spending_alerts',
    'Pengingat Pengeluaran',
    description:
        'Notifikasi saat pengeluaran melewati bulan sebelumnya atau budget.',
    importance: Importance.high,
  );

  static bool _initialized = false;
  static bool _enabled = false;
  static String? _token;

  static bool get isEnabled => _enabled;

  static bool get available => firebaseReady;

  static String get lastError => '';

  static Future<void> initLocalNotifications() async {
    try {
      const settings = InitializationSettings(
        android: AndroidInitializationSettings('ic_stat_duit'),
      );
      await _local.initialize(settings: settings);
      final android = _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.createNotificationChannel(_channel);
    } catch (_) {
      // Platform tanpa dukungan notifikasi lokal.
    }
  }

  static Future<void> init(SupabaseClient client) async {
    if (!firebaseReady || _initialized) return;
    _initialized = true;
    try {
      final android = _local
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await android?.requestNotificationsPermission();

      final settings = await FirebaseMessaging.instance.requestPermission();
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return;
      }

      // getToken masih dipakai karena Edge Function mengirim lewat FCM token.
      // ignore: deprecated_member_use
      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        _token = token;
        await DeviceRepository(client).registerToken(token);
      }

      // ignore: deprecated_member_use
      FirebaseMessaging.instance.onTokenRefresh.listen((newToken) async {
        _token = newToken;
        try {
          await DeviceRepository(client).registerToken(newToken);
        } catch (_) {}
      });

      FirebaseMessaging.onMessage.listen((message) {
        final title =
            message.notification?.title ??
            message.data['title']?.toString() ??
            'Catetin';
        final body =
            message.notification?.body ?? message.data['body']?.toString();
        if (body != null && body.isNotEmpty) {
          showLocal(title, body);
        }
      });

      _enabled = true;
    } catch (_) {
      _enabled = false;
    }
  }

  static Future<void> showLocal(String title, String body) async {
    try {
      await _local.show(
        id: DateTime.now().millisecondsSinceEpoch.remainder(100000),
        title: title,
        body: body,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            _channel.id,
            _channel.name,
            channelDescription: _channel.description,
            importance: Importance.high,
            priority: Priority.high,
            icon: 'ic_stat_duit',
          ),
        ),
      );
    } catch (_) {}
  }

  static Future<void> disable(SupabaseClient client) async {
    final token = _token;
    _enabled = false;
    _token = null;
    if (token != null) {
      await DeviceRepository(client).removeToken(token);
    }
  }

  static Future<void> enable(SupabaseClient client) async {
    _initialized = false;
    await init(client);
  }
}
