import 'package:shared_preferences/shared_preferences.dart';

import '../domain/settings_repository.dart';
import '../domain/theme_preference.dart';

class SettingsRepositoryImpl implements SettingsRepository {
  SettingsRepositoryImpl(this._preferences);

  final SharedPreferencesWithCache _preferences;

  static const String _themeKey = 'settings.theme_preference';

  @override
  ThemePreference get themePreference {
    final stored = _preferences.getString(_themeKey);
    return ThemePreference.values.asNameMap()[stored] ?? ThemePreference.system;
  }

  @override
  Future<void> saveThemePreference(ThemePreference preference) =>
      _preferences.setString(_themeKey, preference.name);
}
