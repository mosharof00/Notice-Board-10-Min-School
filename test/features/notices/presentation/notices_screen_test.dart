import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/errors/app_failure.dart';
import 'package:notice_board/core/l10n/app_locales.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_repository.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_list_skeleton.dart';
import 'package:notice_board/features/notices/presentation/widgets/notices_header.dart';
import 'package:shimmer/shimmer.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  const examTitle = 'Exam routine published';
  const examBody = 'Check the date and time for each subject.';
  final skeleton = find.byType(NoticeListSkeleton);

  /// The badge beside the title, showing exactly [count].
  Finder unreadBadge(Object count) => find.descendant(
    of: find.byType(UnreadBadge),
    matching: find.text('$count'),
  );
  late FakeNoticeRepository repository;

  setUp(() => repository = FakeNoticeRepository(sampleFeed));

  Future<void> showBoard(WidgetTester tester, {bool settle = true}) {
    return pumpApp(
      tester,
      settle: settle,
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
  }

  Future<void> pullToRefresh(WidgetTester tester) async {
    await tester.drag(find.byType(CustomScrollView), const Offset(0, 360));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
  }

  testWidgets('shows skeletons during the five-second load, then the feed', (
    tester,
  ) async {
    repository.onFetch = () =>
        Future.delayed(const Duration(seconds: 5), () => sampleFeed);
    await showBoard(tester, settle: false);
    await tester.pump();
    expect(skeleton, findsOneWidget);
    expect(find.byType(Shimmer), findsNWidgets(5));

    await tester.pump(const Duration(milliseconds: 4999));
    expect(skeleton, findsOneWidget);
    expect(find.text(examTitle), findsNothing);

    await tester.pump(const Duration(milliseconds: 1));
    await tester.pumpAndSettle();
    expect(skeleton, findsNothing);
    expect(find.text(examTitle), findsOneWidget);
    expect(unreadBadge(2), findsOneWidget);
  });

  testWidgets('shows an offline error and retries on request', (tester) async {
    repository.onFetch = () async => throw const NetworkFailure();
    await showBoard(tester);
    expect(find.text('Couldn\'t load notices'), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);
    expect(repository.fetches, 1);

    repository.onFetch = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text(examTitle), findsOneWidget);
    expect(repository.fetches, 2);
  });

  testWidgets('an empty feed can be pulled to refresh', (tester) async {
    repository.feed = sampleFeed.copyWith(notices: []);
    await showBoard(tester);
    expect(find.text('No notices yet'), findsOneWidget);

    repository.feed = sampleFeed;
    await pullToRefresh(tester);
    await tester.pumpAndSettle();
    expect(repository.fetches, 2);
    expect(find.text(examTitle), findsOneWidget);
  });

  testWidgets('a failed refresh of an empty feed shows the error view', (
    tester,
  ) async {
    repository.feed = sampleFeed.copyWith(notices: []);
    await showBoard(tester);

    repository.onFetch = () async => throw const NetworkFailure();
    await pullToRefresh(tester);
    await tester.pumpAndSettle();
    expect(find.text("Couldn't load notices"), findsOneWidget);

    repository
      ..onFetch = null
      ..feed = sampleFeed;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text(examTitle), findsOneWidget);
  });

  testWidgets('expands in place, rolls back a failed save, and retries', (
    tester,
  ) async {
    final save = Completer<void>();
    repository.onRead = (_) => save.future;
    await showBoard(tester);
    expect(find.text(examBody), findsNothing);

    await tester.tap(find.text(examTitle));
    await tester.pumpAndSettle();
    expect(find.text(examBody), findsOneWidget);
    expect(unreadBadge(1), findsOneWidget);
    expect(repository.readCalls, ['exam']);

    save.completeError(const ServerFailure());
    await tester.pumpAndSettle();
    expect(find.text('Couldn\'t mark as read'), findsOneWidget);
    expect(unreadBadge(2), findsOneWidget);
    expect(find.text(examBody), findsOneWidget);

    repository.onRead = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(unreadBadge(1), findsOneWidget);
    expect(find.text(examBody), findsOneWidget);
    expect(repository.readCalls, ['exam', 'exam']);
  });

  testWidgets('shows an attachment chip only when a notice has a link', (
    tester,
  ) async {
    await showBoard(tester);
    expect(find.text('exam-routine.pdf'), findsNothing);

    await tester.tap(find.text(examTitle));
    await tester.pumpAndSettle();
    expect(find.text('exam-routine.pdf'), findsOneWidget);

    await tester.tap(find.text('New live class added'));
    await tester.pumpAndSettle();
    expect(find.text('exam-routine.pdf'), findsNothing);
    expect(find.byIcon(Icons.attach_file_rounded), findsNothing);
  });

  testWidgets('swipes toggle read state and offer undo', (tester) async {
    await showBoard(tester);
    expect(unreadBadge(2), findsOneWidget);

    await tester.drag(find.text('Holiday notice'), const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(unreadBadge(3), findsOneWidget);
    expect(find.text('Marked as unread'), findsOneWidget);
    expect(repository.unreadCalls, ['holiday']);

    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    expect(unreadBadge(2), findsOneWidget);
    expect(repository.readCalls, ['holiday']);

    await tester.drag(find.text(examTitle), const Offset(500, 0));
    await tester.pumpAndSettle();
    expect(unreadBadge(1), findsOneWidget);
    expect(find.text('Marked as read'), findsOneWidget);
    expect(find.text(examTitle), findsOneWidget);
  });

  testWidgets('keeps an opened unread card visible until refresh', (
    tester,
  ) async {
    final firstNotice = sampleFeed.notices.first;
    repository.feed = sampleFeed.copyWith(
      notices: [firstNotice, sampleFeed.notices.last],
    );
    await showBoard(tester);
    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();
    expect(find.text('Holiday notice'), findsNothing);

    await tester.tap(find.text(examTitle));
    await tester.pumpAndSettle();
    expect(find.text(examTitle), findsOneWidget);
    expect(find.text(examBody), findsOneWidget);
    expect(unreadBadge(0), findsOneWidget);

    await pullToRefresh(tester);
    await tester.pumpAndSettle();
    expect(find.text(examTitle), findsNothing);
    expect(find.text('You\'re all caught up'), findsOneWidget);
  });

  testWidgets(
    'bulk save rolls back on failure and disables the button in flight',
    (tester) async {
      final save = Completer<void>();
      repository.onMarkAll = (_) => save.future;
      await showBoard(tester);
      final action = find.widgetWithText(TextButton, 'Mark all read');

      await tester.tap(action);
      await tester.pumpAndSettle();
      expect(unreadBadge(0), findsOneWidget);
      expect(tester.widget<TextButton>(action).onPressed, isNull);

      save.completeError(const ServerFailure());
      await tester.pumpAndSettle();
      expect(find.text('Couldn\'t mark all as read'), findsOneWidget);
      expect(unreadBadge(2), findsOneWidget);
      expect(tester.widget<TextButton>(action).onPressed, isNotNull);

      repository.onMarkAll = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(unreadBadge(0), findsOneWidget);
      expect(tester.widget<TextButton>(action).onPressed, isNull);
      expect(repository.markAllCalls, [
        {'exam', 'class'},
        {'exam', 'class'},
      ]);
    },
  );

  testWidgets('refresh retains the feed during a load and after a failure', (
    tester,
  ) async {
    await showBoard(tester);
    final refresh = Completer<NoticeFeed>();
    repository.onFetch = () => refresh.future;

    await pullToRefresh(tester);
    await tester.pump(const Duration(milliseconds: 250));
    expect(repository.fetches, 2);
    expect(find.text(examTitle), findsOneWidget);
    expect(find.byType(RefreshProgressIndicator), findsOneWidget);
    expect(skeleton, findsNothing);

    refresh.completeError(const NetworkFailure());
    await tester.pumpAndSettle();
    expect(find.text(examTitle), findsOneWidget);
    expect(
      find.text('Couldn\'t refresh. Showing your saved notices.'),
      findsOneWidget,
    );
  });

  testWidgets('dark Bangla layout fits a narrow phone at 200% text', (
    tester,
  ) async {
    tester.view
      ..devicePixelRatio = 1
      ..physicalSize = const Size(320, 640);
    tester.platformDispatcher
      ..textScaleFactorTestValue = 2
      ..platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await pumpApp(
      tester,
      locale: AppLocales.bangla,
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    final title = find.text('পরীক্ষার সময়সূচি প্রকাশিত হয়েছে');
    expect(unreadBadge('২'), findsOneWidget);
    expect(Theme.of(tester.element(title)).brightness, Brightness.dark);

    final unreadSemantics = find.byWidgetPredicate(
      (widget) =>
          widget is Semantics && widget.properties.value == 'অপঠিত নোটিশ',
    );
    expect(unreadSemantics, findsWidgets);
    expect(
      tester.getSemantics(unreadSemantics.first).getSemanticsData().value,
      'অপঠিত নোটিশ',
    );
    await tester.tap(title);
    await tester.pumpAndSettle();
    expect(find.text('বিষয়ভিত্তিক তারিখ ও সময় দেখে নাও।'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('reduced motion shows static skeletons', (tester) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final load = Completer<NoticeFeed>();
    repository.onFetch = () => load.future;

    await showBoard(tester, settle: false);
    await tester.pump();
    expect(skeleton, findsOneWidget);
    expect(find.byType(Shimmer), findsNothing);

    load.complete(sampleFeed);
    await tester.pumpAndSettle();
    expect(find.text(examTitle), findsOneWidget);
  });
}
