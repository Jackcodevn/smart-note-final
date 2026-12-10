/// Build-time configuration, injected with
/// `--dart-define-from-file=env.json` (see Readme.txt).
/// Nothing secret is stored here: the Supabase anon key is a public key
/// whose power is limited by Row Level Security. The LLM key lives only in
/// the Supabase Edge Function.
class Env {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const webAppUrl = String.fromEnvironment('WEB_APP_URL');

  static bool get isConfigured =>
      supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
}
