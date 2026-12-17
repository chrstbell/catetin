/// Konfigurasi aplikasi.
///
/// Nilai diambil saat build lewat `--dart-define` atau
/// `--dart-define-from-file=env.json` supaya kredensial tidak di-hardcode.
class Env {
  const Env._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
  );

  /// Panjang kode OTP email. Harus sama dengan **Authentication → Providers
  /// → Email → Email OTP Length** di Supabase (proyek ini 6 digit). Bisa
  /// diubah saat build dengan `--dart-define=OTP_LENGTH=<jumlah digit>`.
  static const int otpLength = int.fromEnvironment(
    'OTP_LENGTH',
    defaultValue: 6,
  );

  /// Kunci publik VAPID untuk Web Push (pasangan kuncinya disimpan sebagai
  /// secret `VAPID_PRIVATE_KEY` di Supabase Edge Function). Kunci publik aman
  /// ditulis di sini; bisa ditimpa lewat
  /// `--dart-define=VAPID_PUBLIC_KEY=...` saat build.
  static const String vapidPublicKey = String.fromEnvironment(
    'VAPID_PUBLIC_KEY',
    defaultValue: 'BJpO7ogp6RqdYwLq54juoXcoOKvtb9CadONVbxtVhISD276tCj9Ym5ivZ17_4_gzL-g9Rjp-19G4ookVCcx4DKA',
  );

  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;
}
