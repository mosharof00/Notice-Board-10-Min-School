import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/errors/app_failure.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/features/notices/domain/notice_repository.dart';
import 'package:notice_board/features/notices/presentation/controllers/notice_view_controller.dart';
import 'package:notice_board/features/notices/presentation/controllers/notices_controller.dart';

import '../../../helpers/fake_notice_repository.dart';

void main() {
  late FakeNoticeRepository repository;
  late ProviderContainer container;
  late NoticesController controller;

  setUp(() async {
    repository = FakeNoticeRepository(sampleFeed);
    container = ProviderContainer.test(
      overrides: [noticeRepositoryProvider.overrideWithValue(repository)],
    );
    await container.read(noticesControllerProvider.future);
    controller = container.read(noticesControllerProvider.notifier);
  });

  int unread() => container.read(unreadCountProvider);

  test('single read is optimistic, deduplicated, and can be retried', () async {
    final save = Completer<void>();
    repository.onRead = (_) => save.future;
    final read = controller.markRead('exam');

    expect(unread(), 1);
    expect(await controller.markRead('exam'), NoticeActionResult.ignored);
    expect(repository.readCalls, ['exam']);

    save.completeError(const ServerFailure());
    expect(await read, NoticeActionResult.failed);
    expect(unread(), 2);

    repository.onRead = null;
    expect(await controller.markRead('exam'), NoticeActionResult.succeeded);
    expect(unread(), 1);
  });

  test('mark unread is optimistic, deduplicated, and rolls back', () async {
    final save = Completer<void>();
    repository.onUnread = (_) => save.future;
    final unreadSave = controller.markUnread('holiday');

    expect(unread(), 3);
    expect(await controller.markUnread('holiday'), NoticeActionResult.ignored);
    expect(await controller.markRead('holiday'), NoticeActionResult.ignored);
    expect(repository.unreadCalls, ['holiday']);

    save.completeError(const NetworkFailure());
    expect(await unreadSave, NoticeActionResult.failed);
    expect(unread(), 2);

    repository.onUnread = null;
    expect(
      await controller.markUnread('holiday'),
      NoticeActionResult.succeeded,
    );
    expect(unread(), 3);
  });

  test('mark unread ignores a notice that is already unread', () async {
    expect(await controller.markUnread('exam'), NoticeActionResult.ignored);
    expect(repository.unreadCalls, isEmpty);
  });

  test(
    'a later successful bulk save covers a pending individual failure',
    () async {
      final save = Completer<void>();
      repository.onRead = (_) => save.future;
      final single = controller.markRead('exam');

      expect(await controller.markAllRead(), NoticeActionResult.succeeded);
      expect(repository.markAllCalls, [
        {'exam', 'class'},
      ]);
      save.completeError(const ServerFailure());

      expect(await single, NoticeActionResult.ignored);
      expect(unread(), 0);
    },
  );

  test('bulk rollback preserves reads confirmed before it completed', () async {
    final singleSave = Completer<void>();
    final bulkSave = Completer<void>();
    repository.onRead = (_) => singleSave.future;
    repository.onMarkAll = (_) => bulkSave.future;
    final single = controller.markRead('exam');
    final bulk = controller.markAllRead();

    expect(unread(), 0);
    expect(await controller.markAllRead(), NoticeActionResult.ignored);
    singleSave.complete();
    expect(await single, NoticeActionResult.succeeded);
    bulkSave.completeError(const ServerFailure());

    expect(await bulk, NoticeActionResult.failed);
    expect(unread(), 1);
    final state = container.read(noticesControllerProvider).requireValue;
    expect(state.notices.where(NoticeFilter.unread.matches).single.id, 'class');
  });

  test(
    'refresh keeps a read confirmed while its response was in flight',
    () async {
      final load = Completer<NoticeFeed>();
      repository.onFetch = () => load.future;
      final refresh = controller.refresh();

      expect(
        container.read(noticesControllerProvider).requireValue.isRefreshing,
        isTrue,
      );
      expect(await controller.markRead('exam'), NoticeActionResult.succeeded);
      load.complete(sampleFeed);

      expect(await refresh, NoticeActionResult.succeeded);
      expect(unread(), 1);
    },
  );

  test('opened notices stay in Unread until the view is refreshed', () async {
    final view = container.read(noticeViewControllerProvider.notifier);
    view.selectFilter(NoticeFilter.unread);
    expect(view.toggleExpanded(sampleFeed.notices.first), isTrue);
    await controller.markRead('exam');

    expect(container.read(visibleNoticesProvider).map((notice) => notice.id), [
      'exam',
      'class',
    ]);
    view.clearStickyNotices();
    expect(container.read(visibleNoticesProvider).single.id, 'class');
    expect(container.read(noticeViewControllerProvider).expandedId, isNull);
  });
}
