class Env {
  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabasePublishableKey =
      String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  static const bool enableGoogleLogin =
      bool.fromEnvironment('ENABLE_GOOGLE_LOGIN', defaultValue: false);

  static const String supportEmail = 'support@proof.app';

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabasePublishableKey.isNotEmpty;
}
