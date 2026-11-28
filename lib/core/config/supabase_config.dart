/// Konfigurasi kredensial Supabase melalui `--dart-define` atau `--dart-define-from-file`.
class SupabaseConfig {
  SupabaseConfig._();

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /// Mengembalikan `true` jika URL dan Anon Key sudah terisi dengan valid.
  static bool get isConfigured =>
      supabaseUrl.trim().isNotEmpty && supabaseAnonKey.trim().isNotEmpty;
}
