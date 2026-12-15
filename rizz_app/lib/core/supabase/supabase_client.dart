import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

/// Starts the Supabase client once, before `runApp`.
///
/// RIZZ is offline-first: accounts, stores and orders keep working from
/// `SharedPreferences` even when there is no network or the project is
/// unreachable. A failure here must never stop the app from opening, so it is
/// reported and swallowed.
Future<bool> initSupabase() async {
  if (!SupabaseConfig.isConfigured) {
    debugPrint('RIZZ cloud: Supabase is not configured, running local only.');
    return false;
  }
  try {
    await Supabase.initialize(
      url: SupabaseConfig.url,
      publishableKey: SupabaseConfig.publishableKey,
    );
    return true;
  } catch (error) {
    debugPrint(
      'RIZZ cloud: Supabase unavailable ($error), running local only.',
    );
    return false;
  }
}

/// The live client, or null when the app is running without a connection.
///
/// Consumers must treat null as "local only" rather than an error.
final supabaseProvider = Provider<SupabaseClient?>((ref) {
  try {
    return Supabase.instance.client;
  } catch (_) {
    return null;
  }
});
