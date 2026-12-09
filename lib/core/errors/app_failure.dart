import '../network/api_exception.dart';

/// The only error type that leaves the data layer. Presentation code turns
/// it into friendly, localized copy, so users never see a raw error.
sealed class AppFailure implements Exception {
  const AppFailure();

  /// Maps anything thrown below the repository into an [AppFailure].
  factory AppFailure.from(Object error) {
    if (error is AppFailure) return error;
    if (error is ApiException) {
      return switch (error.type) {
        ApiErrorType.connection ||
        ApiErrorType.timeout => const NetworkFailure(),
        ApiErrorType.badResponse => ServerFailure(statusCode: error.statusCode),
        ApiErrorType.cancelled ||
        ApiErrorType.unknown => const UnknownFailure(),
      };
    }
    return const UnknownFailure();
  }
}

/// No connection, or the request timed out.
final class NetworkFailure extends AppFailure {
  const NetworkFailure();
}

/// The server answered with an error status.
final class ServerFailure extends AppFailure {
  const ServerFailure({this.statusCode});
  final int? statusCode;
}

final class UnknownFailure extends AppFailure {
  const UnknownFailure();
}
