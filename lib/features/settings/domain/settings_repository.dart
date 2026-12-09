import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'theme_preference.dart';

part 'settings_repository.g.dart';

abstract interface class SettingsRepository {
  ThemePreference get themePreference;

  Future<void> saveThemePreference(ThemePreference preference);
}

/// Declared here so presentation depends only on the domain contract.
/// The implementation is bound in `app/di.dart`.
@Riverpod(keepAlive: true)
SettingsRepository settingsRepository(Ref ref) {
  throw UnimplementedError(
    'settingsRepositoryProvider is bound in app/di.dart',
  );
}
