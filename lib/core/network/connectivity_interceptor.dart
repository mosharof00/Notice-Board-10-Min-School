import 'package:dio/dio.dart';

/// Rejects requests up front when the device has no network connection.
///
/// The notice API is an in-process mock, so without this check switching off
/// the internet would change nothing. With it, offline requests fail exactly
/// like a real server call would, and the error state can be demonstrated.
class ConnectivityInterceptor extends Interceptor {
  ConnectivityInterceptor({required this._isOnline});

  final Future<bool> Function() _isOnline;

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (await _isOnline()) {
      handler.next(options);
      return;
    }
    handler.reject(
      DioException.connectionError(
        requestOptions: options,
        reason: 'The device is offline',
      ),
    );
  }
}
