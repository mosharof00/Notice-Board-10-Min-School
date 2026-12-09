import 'package:dio/dio.dart';

import '../logging/logger.dart';
import 'api_endpoints.dart';
import 'api_exception.dart';

/// Thin wrapper around [Dio] that gives every repository call the same
/// logging and error handling.
///
/// The [adapter] decides where requests actually go. In this app it is the
/// in-process mock backend; drop it and the same code talks to a real server.
class ApiClient {
  ApiClient({
    HttpClientAdapter? adapter,
    List<Interceptor> interceptors = const [],
  }) : dio = Dio(
         BaseOptions(
           baseUrl: ApiEndpoints.baseUrl,
           connectTimeout: const Duration(seconds: 30),
           receiveTimeout: const Duration(seconds: 30),
         ),
       ) {
    if (adapter != null) dio.httpClientAdapter = adapter;
    dio.interceptors.addAll(interceptors);
  }

  final Dio dio;

  /// Runs [request], maps the response body with [mapper], and converts every
  /// failure into an [ApiException] so callers handle exactly one error type.
  Future<T> handleRequest<T>(
    Future<Response<dynamic>> Function() request,
    T Function(dynamic data) mapper,
    String apiName,
  ) async {
    try {
      Log.i('[$apiName] Request started');
      final response = await request();
      Log.d('[$apiName] ${response.statusCode} ${response.requestOptions.uri}');
      return mapper(response.data);
    } on DioException catch (e) {
      final exception = ApiException.fromDio(e);
      Log.e('[$apiName] $exception');
      throw exception;
    } catch (e, stackTrace) {
      Log.e('[$apiName] Unexpected error: $e', stackTrace);
      throw ApiException('Unexpected error: $e');
    }
  }
}
