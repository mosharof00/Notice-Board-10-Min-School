import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notice_board/app/app.dart';
import 'package:notice_board/app/di.dart';
import 'package:notice_board/core/l10n/app_locales.dart';
import 'package:notice_board/features/settings/presentation/widgets/settings_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Plays the ~30 second demo at human pace, for the screen recording in
/// `docs/demo.mp4`. Start `xcrun simctl io <device> recordVideo` first, then:
///
/// ```sh
/// flutter drive --driver=test_driver/integration_test.dart \
///   --target=integration_test/demo_recording_test.dart -d <device>
/// ```
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await EasyLocalization.ensureInitialized();
    await initializeDateFormatting();
  });

  /// Keeps rendering frames for [ms] of real time, so the viewer can follow.
  Future<void> hold(WidgetTester tester, int ms) async {
    final watch = Stopwatch()..start();
    while (watch.elapsedMilliseconds < ms) {
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<void> waitFor(WidgetTester tester, Finder finder) async {
    final watch = Stopwatch()..start();
    while (finder.evaluate().isEmpty) {
      if (watch.elapsed > const Duration(seconds: 20)) {
        throw StateError('Timed out waiting for $finder');
      }
      await tester.pump(const Duration(milliseconds: 16));
    }
  }

  Future<void> tapAndHold(WidgetTester tester, Finder finder, int ms) async {
    await tester.tap(finder);
    await hold(tester, ms);
  }

  Future<void> openSettings(WidgetTester tester) =>
      tapAndHold(tester, find.byTooltip('Settings').last, 900);

  Future<void> closeSettings(WidgetTester tester) async {
    Navigator.of(tester.element(find.byType(SettingsSheet))).pop();
    await hold(tester, 700);
  }

  testWidgets('demo walkthrough', (tester) async {
    final preferences = await SharedPreferencesWithCache.create(
      cacheOptions: const SharedPreferencesWithCacheOptions(),
    );
    await preferences.clear();
    await preferences.setString('settings.theme_preference', 'light');

    // The recording is trimmed to start at this line.
    debugPrint('DEMO_START');
    await tester.pumpWidget(
      ProviderScope(
        overrides: appOverrides(preferences: preferences),
        child: EasyLocalization(
          supportedLocales: AppLocales.supported,
          fallbackLocale: AppLocales.fallback,
          startLocale: AppLocales.english,
          path: AppLocales.translationsPath,
          useOnlyLangCode: true,
          saveLocale: false,
          child: const NoticeBoardApp(),
        ),
      ),
    );

    // 1. Skeleton for the 5-second load, then the list.
    await waitFor(tester, find.text('Exam routine published'));
    await hold(tester, 1500);

    // 2. Open a notice: it expands in place and the badge counts down.
    await tapAndHold(tester, find.text('Exam routine published'), 2200);

    // 3. Arm "Fail next save" from the developer tools.
    await openSettings(tester);
    await tapAndHold(tester, find.text('Fail next save'), 700);
    await closeSettings(tester);

    // 4. The save fails: the notice flips back to unread, then Retry.
    await tester.tap(find.text('New live class added'));
    await waitFor(tester, find.text('Retry'));
    await hold(tester, 1600);
    await tapAndHold(tester, find.text('Retry'), 1800);

    // 5. Swipe a notice back to unread (bonus), then Undo.
    await tester.timedDrag(
      find.text('Exam routine published'),
      const Offset(-320, 0),
      const Duration(milliseconds: 450),
    );
    await hold(tester, 1300);
    await tapAndHold(tester, find.text('Undo'), 1300);

    // 6. Mark all read, then the Unread filter is "all caught up".
    await tapAndHold(tester, find.text('Mark all read'), 1400);
    await tapAndHold(tester, find.text('Unread'), 1800);
    await tapAndHold(tester, find.text('All'), 600);

    // 7. Dark mode and Bangla.
    await openSettings(tester);
    await tapAndHold(tester, find.text('Dark'), 800);
    await tapAndHold(tester, find.text('বাংলা'), 1000);
    await closeSettings(tester);
    await hold(tester, 2500);
  });
}
