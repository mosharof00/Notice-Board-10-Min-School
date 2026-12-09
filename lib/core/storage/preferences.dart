import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:shared_preferences/shared_preferences.dart';

part 'preferences.g.dart';

/// Key-value storage, created once in `main()` and injected through a
/// provider override so tests can swap in an in-memory store.
@Riverpod(keepAlive: true)
SharedPreferencesWithCache sharedPreferences(Ref ref) {
  throw UnimplementedError('sharedPreferencesProvider is overridden in main()');
}
