import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/errors/app_failure.dart';
import 'package:notice_board/core/network/api_exception.dart';

void main() {
  final request = RequestOptions(path: '/notices');

  ApiException fromDio(DioExceptionType type, {int? status}) =>
      ApiException.fromDio(
        DioException(
          requestOptions: request,
          type: type,
          response: status == null
              ? null
              : Response<Object?>(requestOptions: request, statusCode: status),
        ),
      );

  group('ApiException.fromDio', () {
    test('connection errors are typed as connection', () {
      expect(
        fromDio(DioExceptionType.connectionError).type,
        ApiErrorType.connection,
      );
    });

    test('every timeout flavour is typed as timeout', () {
      for (final type in [
        DioExceptionType.connectionTimeout,
        DioExceptionType.sendTimeout,
        DioExceptionType.receiveTimeout,
      ]) {
        expect(fromDio(type).type, ApiErrorType.timeout);
      }
    });

    test('bad responses keep the status code', () {
      final exception = fromDio(DioExceptionType.badResponse, status: 500);
      expect(exception.type, ApiErrorType.badResponse);
      expect(exception.statusCode, 500);
    });
  });

  group('AppFailure.from', () {
    test('offline and timeouts become NetworkFailure', () {
      expect(
        AppFailure.from(fromDio(DioExceptionType.connectionError)),
        isA<NetworkFailure>(),
      );
      expect(
        AppFailure.from(fromDio(DioExceptionType.receiveTimeout)),
        isA<NetworkFailure>(),
      );
    });

    test('server errors become ServerFailure with the status', () {
      expect(
        AppFailure.from(fromDio(DioExceptionType.badResponse, status: 503)),
        isA<ServerFailure>().having((f) => f.statusCode, 'status', 503),
      );
    });

    test('anything else becomes UnknownFailure', () {
      expect(AppFailure.from(StateError('boom')), isA<UnknownFailure>());
    });

    test('an AppFailure passes through unchanged', () {
      const failure = NetworkFailure();
      expect(AppFailure.from(failure), same(failure));
    });
  });
}
