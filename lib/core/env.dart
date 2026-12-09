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

  /// Panjang kode OTP email. Supabase menyimpan nilainya di pengaturan
  /// Auth (default 6, proyek ini memakai 8). Bisa diubah saat build dengan
  /// `--dart-define=OTP_LENGTH=6` tanpa menyentuh kode.
  static const int otpLength = int.fromEnvironment(
    'OTP_LENGTH',
    defaultValue: 8,
  );

  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;
}
