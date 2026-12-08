/**
 * Configuration for connecting Clothify to Supabase Auth and PostgreSQL.
 *
 * Provide `--dart-define=SUPABASE_URL=...` and
 * `--dart-define=SUPABASE_PUBLISHABLE_KEY=...` (or `SUPABASE_ANON_KEY`) — or
 * `--dart-define-from-file=config/supabase.env.json` — at build/run time.
 * Set `--dart-define=REQUIRE_SUPABASE=true` for production builds so the app
 * fails fast if Supabase credentials are missing instead of falling back to
 * Demo Mode.
 */
abstract final class SupabaseConfig {
  /** Base HTTPS URL of the target Supabase project. */
  static const String url = String.fromEnvironment('SUPABASE_URL');

  /** Modern Supabase publishable API key (`sb_publishable_...`). */
  static const String publishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');

  /** Legacy Supabase JWT anon key fallback. */
  static const String anonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

  /** Enforces live Supabase configuration at startup when `true`. */
  static const bool requireSupabase =
      bool.fromEnvironment('REQUIRE_SUPABASE');

  /**
   * Returns the active Supabase client API key, preferring [publishableKey].
   *
   * @return Active publishable or anon key string.
   */
  static String get apiKey =>
      publishableKey.isNotEmpty ? publishableKey : anonKey;

  /**
   * Returns `true` when both [url] and [apiKey] are configured.
   *
   * @return Whether Supabase initialization can proceed.
   */
  static bool get isConfigured => url.isNotEmpty && apiKey.isNotEmpty;
}
