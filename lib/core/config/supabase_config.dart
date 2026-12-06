/// Optional Supabase configuration.
/// Pass values via `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...`
/// When omitted, UniMate runs seamlessly in offline-first mode using Hive local database.
class SupabaseConfig {
  static const String url = String.fromEnvironment('SUPABASE_URL');
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  static bool get isConfigured => url.isNotEmpty && anonKey.isNotEmpty;
}
