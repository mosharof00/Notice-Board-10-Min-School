import 'package:flutter_riverpod/misc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/storage/preferences.dart';
import '../features/settings/data/settings_repository_impl.dart';
import '../features/settings/domain/settings_repository.dart';

/// Composition root: the one place that binds domain contracts to their data
/// implementations. Features only ever see the contracts.
List<Override> appOverrides({required SharedPreferencesWithCache preferences}) {
  return [
    sharedPreferencesProvider.overrideWithValue(preferences),
    settingsRepositoryProvider.overrideWith(
      (ref) => SettingsRepositoryImpl(ref.watch(sharedPreferencesProvider)),
    ),
  ];
}
