/// Build-time configuration, read from `.env` with
/// `--dart-define-from-file=.env`.
///
/// Everything used in a release build is visible to visitors, so only public
/// values belong here.
abstract final class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabasePublishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
  );

  /// Only read these behind `kDebugMode`, so release builds drop them.
  static const debugLoginEmail = String.fromEnvironment('DEBUG_LOGIN_EMAIL');
  static const debugLoginPassword = String.fromEnvironment(
    'DEBUG_LOGIN_PASSWORD',
  );

  static void ensureConfigured() {
    if (supabaseUrl.isEmpty || supabasePublishableKey.isEmpty) {
      throw StateError(
        'Missing Supabase settings. Copy .env.example to .env, fill it in, '
        'then run with --dart-define-from-file=.env',
      );
    }
  }
}
