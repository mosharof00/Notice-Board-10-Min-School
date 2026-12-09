import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../core/config/app_config.dart';
import 'mock_backend_controls.dart';
import 'notice_store.dart';

/// Serves the mock API through Dio's normal request and response pipeline.
class MockBackendAdapter implements HttpClientAdapter {
  MockBackendAdapter({
    required this._loadStore,
    this._controls,
    this._loadDelay = AppConfig.mockLoadDelay,
    this._saveDelay = AppConfig.mockSaveDelay,
  });

  final Future<NoticeStore> Function() _loadStore;
  final MockBackendControls? _controls;
  final Duration _loadDelay;
  final Duration _saveDelay;
  Future<NoticeStore>? _store;
  bool _closed = false;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final route = switch ((options.method, options.uri.pathSegments)) {
      ('GET', ['notices']) => _Route.feed,
      ('POST', ['notices', 'read-all']) => _Route.readAll,
      ('POST', ['notices', _, 'read']) => _Route.read,
      ('POST', ['notices', _, 'unread']) => _Route.unread,
      _ => null,
    };
    if (route == null) return _json(404, {'message': 'Route not found'});

    final isLoad = route == _Route.feed;
    await Future<void>.delayed(isLoad ? _loadDelay : _saveDelay);
    _ensureActive(options);

    final failure = isLoad ? MockAction.failNextLoad : MockAction.failNextSave;
    if (_controls?.consume(failure) ?? false) {
      return _json(500, {'message': 'Simulated server error'});
    }

    final pendingStore = _store ??= _loadStore();
    final NoticeStore store;
    try {
      store = await pendingStore;
    } catch (_) {
      // A failed asset load can be retried without discarding a newer load.
      if (identical(_store, pendingStore)) _store = null;
      rethrow;
    }
    _ensureActive(options);

    switch (route) {
      case _Route.feed:
        return _json(
          200,
          store.feed(
            unreadOnly: options.queryParameters['filter'] == 'unread',
            empty: _controls?.consume(MockAction.returnEmptyList) ?? false,
          ),
        );
      case _Route.readAll:
        return _json(200, {'updated': store.markAllRead()});
      case _Route.read:
      case _Route.unread:
        final id = options.uri.pathSegments[1];
        final result = store.setRead(id, isRead: route == _Route.read);
        return result == null
            ? _json(404, {'message': 'Notice not found'})
            : _json(200, result);
    }
  }

  void _ensureActive(RequestOptions options) {
    final cancelled = options.cancelToken?.cancelError;
    if (cancelled != null) throw cancelled;
    if (_closed) {
      throw DioException.requestCancelled(
        requestOptions: options,
        reason: 'The mock backend was closed',
      );
    }
  }

  @override
  void close({bool force = false}) => _closed = true;

  ResponseBody _json(int status, Map<String, Object?> body) {
    return ResponseBody.fromString(
      jsonEncode(body),
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }
}

enum _Route { feed, readAll, read, unread }
