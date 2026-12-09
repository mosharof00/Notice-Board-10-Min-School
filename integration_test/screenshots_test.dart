import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notice_board/app/app.dart';
import 'package:notice_board/app/di.dart';
import 'package:notice_board/core/l10n/app_locales.dart';
import 'package:notice_board/mock_backend/mock_backend_controls.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Drives the real app (real mock backend, real 5-second load) through every
/// screen in the brief and saves a screenshot of each.
///
/// ```sh
/// flutter drive --driver=test_driver/integration_test.dart \
///   --target=integration_test/screenshots_test.dart -d <device>
/// ```
void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferencesWithCache preferences;
  late ProviderContainer container;

  setUpAll(() async {
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
  });

  /// Starts the app from a clean slate, optionally arming mock switches
  /// before the first request.
  Future<void> launch(
    WidgetTester tester, {
    Locale locale = AppLocales.english,
    String theme = 'light',
    Set<MockAction> armed = const {},
  }) async {
    preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    await preferences.clear();
    await preferences.setString('settings.theme_preference', theme);

    container = ProviderContainer(
      overrides: appOverrides(preferences: preferences),
    );
    addTearDown(container.dispose);
    final controls = container.read(mockBackendControlsProvider);
    for (final action in armed) {
      controls.setArmed(action, armed: true);
    }

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: EasyLocalization(
          supportedLocales: AppLocales.supported,
          fallbackLocale: AppLocales.fallback,
          startLocale: locale,
          path: AppLocales.translationsPath,
          useOnlyLangCode: true,
          saveLocale: false,
          child: const NoticeBoardApp(),
        ),
      ),
    );
  }

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    final deadline = DateTime.now().add(const Duration(seconds: 20));
    while (finder.evaluate().isEmpty) {
      if (DateTime.now().isAfter(deadline)) {
        throw StateError('Timed out waiting for $finder');
      }
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  /// Lets animations and the ~800 ms mock save finish.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 15; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle();
  }

  Future<void> shot(String name) => binding.takeScreenshot(name);

  void hideSnackBar(WidgetTester tester) {
    ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
        .removeCurrentSnackBar();
  }

  const examTitle = 'Exam routine published';

  testWidgets('notice board walkthrough', (tester) async {
    await launch(tester);
    await waitFor(tester, find.byType(Scaffold));
    await tester.pump(const Duration(milliseconds: 600));
    await shot('02_loading');

    await waitFor(tester, find.text(examTitle));
    await tester.pumpAndSettle();
    await shot('01_notices');

    await tester.tap(find.text(examTitle));
    await settle(tester);
    await shot('03_notice_opened');

    container
        .read(mockBackendControlsProvider)
        .setArmed(MockAction.failNextSave, armed: true);
    await tester.tap(find.text('New live class added'));
    await waitFor(tester, find.text("Couldn't mark as read"));
    await tester.pumpAndSettle();
    await shot('04_save_failed');
    hideSnackBar(tester);

    await tester.tap(find.text('Mark all read'));
    await settle(tester);
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    await shot('05_all_caught_up');
  });

  testWidgets('empty state', (tester) async {
    await launch(tester, armed: {MockAction.returnEmptyList});
    await waitFor(tester, find.text('No notices yet'));
    await tester.pumpAndSettle();
    await shot('06_empty');
  });

  testWidgets('error state', (tester) async {
    await launch(tester, armed: {MockAction.failNextLoad});
    await waitFor(tester, find.text("Couldn't load notices"));
    await tester.pumpAndSettle();
    await shot('07_error');
  });

  testWidgets('dark mode in Bangla', (tester) async {
    await launch(tester, locale: AppLocales.bangla, theme: 'dark');
    await waitFor(tester, find.text('পরীক্ষার সময়সূচি প্রকাশিত হয়েছে'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('পরীক্ষার সময়সূচি প্রকাশিত হয়েছে'));
    await settle(tester);
    await shot('08_dark_bangla');
  });
}
