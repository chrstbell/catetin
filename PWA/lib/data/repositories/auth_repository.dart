import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/env.dart';

class SignUpResult {
  const SignUpResult({required this.needsEmailConfirmation});

  final bool needsEmailConfirmation;
}

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Session? get session => _client.auth.currentSession;

  User? get user => _client.auth.currentUser;

  Stream<AuthState> get changes => _client.auth.onAuthStateChange;

  Future<void> signIn({required String email, required String password}) async {
    await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
  }

  /// Membuka halaman masuk Google. Di web halaman ini langsung dialihkan,
  /// lalu Supabase mengembalikan sesi ke URL aplikasi.
  Future<bool> signInWithGoogle({String? redirectTo}) {
    return _client.auth.signInWithOAuth(
      OAuthProvider.google,
      redirectTo: redirectTo,
    );
  }

  /// Provider OAuth (mis. `google`) yang aktif di proyek Supabase.
  ///
  /// Dipakai untuk menyembunyikan tombol Google kalau provider belum
  /// diaktifkan di dashboard, supaya tidak ada tombol yang pasti gagal.
  Future<Set<String>> enabledOAuthProviders() async {
    try {
      final response = await http.get(
        Uri.parse('${Env.supabaseUrl}/auth/v1/settings'),
        headers: {'apikey': Env.supabaseAnonKey},
      );
      if (response.statusCode != 200) return const {};
      final json = jsonDecode(response.body) as Map<String, dynamic>;
      final external = json['external'] as Map<String, dynamic>? ?? const {};
      return {
        for (final entry in external.entries)
          if (entry.value == true) entry.key,
      };
    } catch (_) {
      return const {};
    }
  }

  Future<SignUpResult> signUp({
    required String email,
    required String password,
    String? displayName,
  }) async {
    final response = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        if (displayName != null && displayName.trim().isNotEmpty)
          'display_name': displayName.trim(),
      },
    );
    return SignUpResult(needsEmailConfirmation: response.session == null);
  }

  Future<void> signOut() => _client.auth.signOut();

  Future<void> sendPasswordReset(String email) =>
      _client.auth.resetPasswordForEmail(email.trim());
}
