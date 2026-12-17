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

  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;
}
