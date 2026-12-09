import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/network/api_client.dart';
import 'package:notice_board/core/network/api_exception.dart';
import 'package:notice_board/core/network/connectivity_interceptor.dart';

/// Answers every request with `{"ok": true}` and counts the calls.
class _CountingAdapter implements HttpClientAdapter {
  int calls = 0;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    calls++;
    return ResponseBody.fromString(
      '{"ok": true}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late _CountingAdapter adapter;

  ApiClient clientWith({required bool online}) => ApiClient(
    adapter: adapter,
    interceptors: [ConnectivityInterceptor(isOnline: () async => online)],
  );

  setUp(() => adapter = _CountingAdapter());

  test('online requests reach the backend', () async {
    final result = await clientWith(online: true).handleRequest(
      () => clientWith(online: true).dio.get<Object?>('/ping'),
      (data) => (data as Map<String, Object?>)['ok'],
      'Ping',
    );
    expect(result, isTrue);
    expect(adapter.calls, 1);
  });

  test('offline requests fail as connection errors without a call', () async {
    final client = clientWith(online: false);
    await expectLater(
      client.handleRequest(
        () => client.dio.get<Object?>('/ping'),
        (data) => data,
        'Ping',
      ),
      throwsA(
        isA<ApiException>().having(
          (e) => e.type,
          'type',
          ApiErrorType.connection,
        ),
      ),
    );
    expect(adapter.calls, 0);
  });
}
