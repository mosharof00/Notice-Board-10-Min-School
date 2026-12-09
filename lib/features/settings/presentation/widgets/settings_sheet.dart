import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_locales.dart';
import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/theme/theme_context.dart';
import '../../domain/theme_preference.dart';
import '../controllers/theme_preference_controller.dart';

Future<void> showSettingsSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (_) => const SettingsSheet(),
  );
}

/// Language and appearance settings.
class SettingsSheet extends ConsumerWidget {
  const SettingsSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final spacing = context.spacing;
    final themePreference = ref.watch(themePreferenceControllerProvider);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(spacing.xl, 0, spacing.xl, spacing.xl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              context.tr(LocaleKeys.settings_title),
              style: context.textTheme.titleLarge,
            ),
            SizedBox(height: spacing.xl),
            _SectionLabel(context.tr(LocaleKeys.settings_language)),
            SegmentedButton<Locale>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: AppLocales.english,
                  label: Text(context.tr(LocaleKeys.language_english)),
                ),
                ButtonSegment(
                  value: AppLocales.bangla,
                  label: Text(context.tr(LocaleKeys.language_bangla)),
                ),
              ],
              selected: {context.locale},
              onSelectionChanged: (selection) =>
                  context.setLocale(selection.single),
            ),
            SizedBox(height: spacing.xl),
            _SectionLabel(context.tr(LocaleKeys.settings_theme)),
            SegmentedButton<ThemePreference>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemePreference.system,
                  icon: const Icon(Icons.brightness_auto_outlined),
                  label: Text(context.tr(LocaleKeys.settings_theme_system)),
                ),
                ButtonSegment(
                  value: ThemePreference.light,
                  icon: const Icon(Icons.light_mode_outlined),
                  label: Text(context.tr(LocaleKeys.settings_theme_light)),
                ),
                ButtonSegment(
                  value: ThemePreference.dark,
                  icon: const Icon(Icons.dark_mode_outlined),
                  label: Text(context.tr(LocaleKeys.settings_theme_dark)),
                ),
              ],
              selected: {themePreference},
              onSelectionChanged: (selection) => ref
                  .read(themePreferenceControllerProvider.notifier)
                  .select(selection.single),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: context.spacing.sm),
      child: Text(
        label,
        style: context.textTheme.labelLarge?.copyWith(
          color: context.colors.muted,
        ),
      ),
    );
  }
}
