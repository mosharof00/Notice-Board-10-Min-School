import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/errors/app_failure.dart';
import 'package:notice_board/core/network/api_client.dart';
import 'package:notice_board/core/network/connectivity_interceptor.dart';
import 'package:notice_board/features/notices/data/notice_remote_data_source.dart';
import 'package:notice_board/features/notices/data/notice_repository_impl.dart';
import 'package:notice_board/features/notices/data/read_state_store.dart';
import 'package:notice_board/features/notices/domain/notice.dart';
import 'package:notice_board/mock_backend/mock_backend_adapter.dart';
import 'package:notice_board/mock_backend/mock_backend_controls.dart';
import 'package:notice_board/mock_backend/notice_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/test_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NoticeRepositoryImpl repository;
  late MockBackendControls controls;
  late ReadStateStore store;
  late bool online;

  NoticeRepositoryImpl createRepository(
    SharedPreferencesWithCache preferences,
  ) {
    final client = ApiClient(
      adapter: MockBackendAdapter(
        loadStore: NoticeStore.load,
        controls: controls,
        loadDelay: Duration.zero,
        saveDelay: Duration.zero,
      ),
      interceptors: [ConnectivityInterceptor(isOnline: () async => online)],
    );
    addTearDown(() => client.dio.close(force: true));
    store = ReadStateStore(preferences);
    return NoticeRepositoryImpl(NoticeRemoteDataSource(client), store);
  }

  setUp(() async {
    controls = MockBackendControls();
    addTearDown(controls.dispose);
    online = true;
    repository = createRepository(await createTestPreferences());
  });

  Matcher serverFailure(int status) => isA<ServerFailure>().having(
    (failure) => failure.statusCode,
    'status code',
    status,
  );

  Iterable<String> unreadIds(NoticeFeed feed) {
    return feed.notices
        .where(NoticeFilter.unread.matches)
        .map((notice) => notice.id);
  }

  test('maps offline and server load failures and can retry', () async {
    online = false;
    await expectLater(
      repository.fetchNotices(),
      throwsA(isA<NetworkFailure>()),
    );

    online = true;
    controls.setArmed(MockAction.failNextLoad, armed: true);
    await expectLater(repository.fetchNotices(), throwsA(serverFailure(500)));
    expect((await repository.fetchNotices()).notices, hasLength(12));
  });

  test(
    'a failed individual save leaves no override and allows retry',
    () async {
      controls.setArmed(MockAction.failNextSave, armed: true);
      await expectLater(
        repository.markAsRead('n_001'),
        throwsA(serverFailure(500)),
      );

      expect(store.overrides, isEmpty);
      expect(unreadIds(await repository.fetchNotices()), contains('n_001'));
      await repository.markAsRead('n_001');
      expect(store.overrides, {'n_001': true});
      expect(
        unreadIds(await repository.fetchNotices()),
        isNot(contains('n_001')),
      );
    },
  );

  test(
    'a failed bulk save preserves earlier overrides and unread notices',
    () async {
      await repository.markAsUnread('n_002');
      final ids = unreadIds(await repository.fetchNotices()).toSet();
      controls.setArmed(MockAction.failNextSave, armed: true);

      await expectLater(
        repository.markAllAsRead(ids),
        throwsA(serverFailure(500)),
      );
      expect(store.overrides, {'n_002': false});
      expect(unreadIds(await repository.fetchNotices()).toSet(), ids);

      await repository.markAllAsRead(ids);
      expect(store.overrides, {for (final id in ids) id: true});
      final reopened = createRepository(
        await SharedPreferencesWithCache.create(
          cacheOptions: const SharedPreferencesWithCacheOptions(),
        ),
      );
      expect(unreadIds(await reopened.fetchNotices()), isEmpty);
    },
  );

  test('overlapping saves apply in order without losing flags', () async {
    final snapshot = unreadIds(await repository.fetchNotices());
    final bulk = repository.markAllAsRead(snapshot);
    final unread = repository.markAsUnread('n_001');
    await Future.wait([bulk, unread]);

    expect(store.overrides, {for (final id in snapshot) id: id != 'n_001'});
    expect(unreadIds(await repository.fetchNotices()), ['n_001']);
  });
}
