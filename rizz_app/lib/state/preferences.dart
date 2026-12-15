import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The single [SharedPreferences] instance used by every controller. It is
/// overridden at boot (and in tests) so the rest of the app can read and write
/// without touching platform channels directly.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('SharedPreferences must be overridden'),
);
