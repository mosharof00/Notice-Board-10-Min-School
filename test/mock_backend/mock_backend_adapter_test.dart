import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/network/api_client.dart';
import 'package:notice_board/core/network/api_endpoints.dart';
import 'package:notice_board/core/network/api_exception.dart';
import 'package:notice_board/mock_backend/mock_backend_adapter.dart';
import 'package:notice_board/mock_backend/mock_backend_controls.dart';
import 'package:notice_board/mock_backend/notice_store.dart';

typedef _Json = Map<String, Object?>;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime now;
  late MockBackendControls controls;
  late ApiClient client;

  setUp(() {
    now = DateTime.utc(2026, 12, 9, 7);
    controls = MockBackendControls();
    client = ApiClient(
      adapter: MockBackendAdapter(
        loadStore: () => NoticeStore.load(now: () => now),
        controls: controls,
        loadDelay: Duration.zero,
        saveDelay: Duration.zero,
      ),
    );
    addTearDown(controls.dispose);
    addTearDown(() => client.dio.close(force: true));
  });

  Future<_Json> load({bool unreadOnly = false}) {
    return client.handleRequest(
      () => client.dio.get<_Json>(
        ApiEndpoints.notices,
        queryParameters: unreadOnly ? {'filter': 'unread'} : null,
      ),
      (data) => data as _Json,
      'Load notices',
    );
  }

  Future<_Json> post(String path, {CancelToken? cancelToken}) {
    return client.handleRequest(
      () => client.dio.post<_Json>(path, cancelToken: cancelToken),
      (data) => data as _Json,
      'Save notice',
    );
  }

  List<_Json> notices(_Json feed) {
    return (feed['notices'] as List<Object?>).cast<_Json>();
  }

  Matcher apiError(ApiErrorType type, [int? statusCode]) {
    return isA<ApiException>()
        .having((error) => error.type, 'type', type)
        .having((error) => error.statusCode, 'statusCode', statusCode);
  }

  test('serves the bilingual seed and filters to unread notices', () async {
    final feed = await load();
    final all = notices(feed);
    expect(all, hasLength(12));
    expect(all.map((notice) => notice['id']).toSet(), hasLength(12));
    expect(all.map((notice) => notice['category']).toSet(), {
      'classes',
      'exams',
      'general',
    });
    expect(all.where((notice) => notice.containsKey('link')), hasLength(3));

    for (final notice in all) {
      for (final key in ['title_en', 'title_bn', 'body_en', 'body_bn']) {
        expect(
          notice[key],
          isA<String>().having((text) => text.trim(), key, isNotEmpty),
        );
      }
    }

    final unread = notices(await load(unreadOnly: true));
    expect(unread, hasLength(5));
    expect(unread, all.where((notice) => notice['is_read'] == false));
  });

  test('keeps rebased publication times stable across requests', () async {
    final initialTime = now;
    final first = await load();
    final publishedAt = DateTime.parse(
      notices(first).first['published_at'] as String,
    );
    expect(first['server_time'], initialTime.toIso8601String());
    expect(initialTime.difference(publishedAt), const Duration(hours: 2));

    now = now.add(const Duration(minutes: 15));
    final next = await load();
    expect(next['server_time'], now.toIso8601String());
    expect(notices(next), notices(first));
  });

  test(
    'updates individual read flags and counts only changed notices',
    () async {
      const id = 'n_001';
      expect(await post(ApiEndpoints.markRead(id)), {
        'id': id,
        'is_read': true,
      });
      expect(notices(await load(unreadOnly: true)), hasLength(4));

      expect(await post(ApiEndpoints.markUnread(id)), {
        'id': id,
        'is_read': false,
      });
      expect(
        notices(await load(unreadOnly: true)).map((notice) => notice['id']),
        contains(id),
      );

      expect(await post(ApiEndpoints.markAllRead), {'updated': 5});
      expect(await post(ApiEndpoints.markAllRead), {'updated': 0});
      expect(notices(await load(unreadOnly: true)), isEmpty);
      expect(notices(await load()), hasLength(12));
    },
  );

  test(
    'the next load fails once and an armed empty response fires once',
    () async {
      controls
        ..setArmed(MockAction.failNextLoad, armed: true)
        ..setArmed(MockAction.returnEmptyList, armed: true);

      await expectLater(
        load(),
        throwsA(apiError(ApiErrorType.badResponse, 500)),
      );
      expect(controls.actions.value, {MockAction.returnEmptyList});
      expect(notices(await load()), isEmpty);
      expect(controls.actions.value, isEmpty);
      expect(notices(await load()), hasLength(12));
    },
  );

  test(
    'a failed save leaves the store intact and the retry succeeds',
    () async {
      controls.setArmed(MockAction.failNextSave, armed: true);
      expect(notices(await load(unreadOnly: true)), hasLength(5));

      await expectLater(
        post(ApiEndpoints.markAllRead),
        throwsA(apiError(ApiErrorType.badResponse, 500)),
      );
      expect(controls.actions.value, isEmpty);
      expect(notices(await load(unreadOnly: true)), hasLength(5));
      expect(await post(ApiEndpoints.markAllRead), {'updated': 5});
    },
  );

  test('returns HTTP 404 for unknown routes and notice IDs', () async {
    await expectLater(
      post('/missing'),
      throwsA(apiError(ApiErrorType.badResponse, 404)),
    );
    await expectLater(
      post(ApiEndpoints.markRead('unknown')),
      throwsA(apiError(ApiErrorType.badResponse, 404)),
    );
  });

  test(
    'a cancelled save cannot mutate the store during initialization',
    () async {
      final store = await NoticeStore.load(now: () => now);
      final started = Completer<void>();
      final releaseStore = Completer<NoticeStore>();
      client.dio.httpClientAdapter = MockBackendAdapter(
        loadStore: () {
          started.complete();
          return releaseStore.future;
        },
        loadDelay: Duration.zero,
        saveDelay: Duration.zero,
      );

      final token = CancelToken();
      final save = post(ApiEndpoints.markRead('n_001'), cancelToken: token);
      final cancelled = expectLater(
        save,
        throwsA(apiError(ApiErrorType.cancelled)),
      );
      await started.future;
      token.cancel();
      await cancelled;
      releaseStore.complete(store);

      expect(notices(await load(unreadOnly: true)), hasLength(5));
    },
  );
}
