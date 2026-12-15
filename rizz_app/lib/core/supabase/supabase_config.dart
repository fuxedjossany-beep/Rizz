/// Supabase project used by the RIZZ client.
///
/// The publishable key is safe to ship in a client: it only grants the access
/// that row level security allows. To point the app at another project, build
/// with `--dart-define=SUPABASE_URL=... --dart-define=SUPABASE_PUBLISHABLE_KEY=...`.
class SupabaseConfig {
  const SupabaseConfig._();

  static const url = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://aoshfdkhecrmtfihzlus.supabase.co',
  );

  static const publishableKey = String.fromEnvironment(
    'SUPABASE_PUBLISHABLE_KEY',
    defaultValue: 'sb_publishable_XcaZao0yCP0kkR8MSjbaLw_6aF0_aMg',
  );

  static bool get isConfigured => url.isNotEmpty && publishableKey.isNotEmpty;
}
