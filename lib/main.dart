import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app.dart';
import 'core/env.dart';
import 'data/notifications/push_service.dart';
import 'features/setup/setup_screen.dart';
import 'providers/app_providers.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!Env.isConfigured) {
    runApp(const SetupRequiredApp());
    return;
  }

  try {
    await Supabase.initialize(
      url: Env.supabaseUrl,
      publishableKey: Env.supabaseAnonKey,
    );
  } catch (error) {
    runApp(SetupRequiredApp(message: 'Gagal terhubung ke Supabase: $error'));
    return;
  }

  try {
    await Firebase.initializeApp();
    PushService.firebaseReady = true;
  } catch (_) {
    // Firebase bersifat opsional. Tanpa google-services.json aplikasi tetap
    // berjalan, hanya notifikasi push yang tidak aktif.
    PushService.firebaseReady = false;
  }

  await PushService.initLocalNotifications();

  final preferences = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(preferences)],
      child: const CatetinApp(),
    ),
  );
}
