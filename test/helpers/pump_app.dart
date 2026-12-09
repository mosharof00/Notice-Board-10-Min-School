import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/app/app.dart';
import 'package:notice_board/app/di.dart';
import 'package:notice_board/core/l10n/app_locales.dart';

import 'test_asset_loader.dart';
import 'test_preferences.dart';

/// Pumps the full app with real translations and an in-memory store.
/// Extra [overrides] replace providers, e.g. a fake repository.
Future<void> pumpApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
  Locale locale = AppLocales.english,
}) async {
  final preferences = await createTestPreferences();
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        ...appOverrides(preferences: preferences),
        ...overrides,
      ],
      child: EasyLocalization(
        supportedLocales: AppLocales.supported,
        fallbackLocale: AppLocales.fallback,
        startLocale: locale,
        path: AppLocales.translationsPath,
        useOnlyLangCode: true,
        saveLocale: false,
        assetLoader: const TestAssetLoader(),
        child: const NoticeBoardApp(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
