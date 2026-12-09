import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/settings_repository.dart';
import '../../domain/theme_preference.dart';

part 'theme_preference_controller.g.dart';

@Riverpod(keepAlive: true)
class ThemePreferenceController extends _$ThemePreferenceController {
  @override
  ThemePreference build() =>
      ref.watch(settingsRepositoryProvider).themePreference;

  Future<void> select(ThemePreference preference) async {
    if (preference == state) return;
    state = preference;
    await ref.read(settingsRepositoryProvider).saveThemePreference(preference);
  }
}
