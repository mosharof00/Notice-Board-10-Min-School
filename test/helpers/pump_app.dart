import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notice_board/app/app.dart';
import 'package:notice_board/app/di.dart';
import 'package:notice_board/core/l10n/app_locales.dart';
import 'package:notice_board/features/notices/domain/notice_repository.dart';

import 'fake_notice_repository.dart';
import 'test_asset_loader.dart';
import 'test_preferences.dart';

/// Pumps the full app with real translations and an in-memory store.
/// Extra [overrides] replace providers, e.g. a fake repository.
Future<void> pumpApp(
  WidgetTester tester, {
  List<Override> overrides = const [],
  Locale locale = AppLocales.english,
  bool settle = true,
}) async {
  final preferences = await createTestPreferences();
  EasyLocalization.logger.enableBuildModes = [];
  await EasyLocalization.ensureInitialized();
  await initializeDateFormatting();

  final replacements = {
    noticeRepositoryProvider: noticeRepositoryProvider.overrideWithValue(
      FakeNoticeRepository(sampleFeed.copyWith(notices: [])),
    ),
    for (final override in overrides) override.origin: override,
  };

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        for (final override in appOverrides(preferences: preferences))
          if (!replacements.containsKey(override.origin)) override,
        ...replacements.values,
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
  if (settle) await tester.pumpAndSettle();
}
