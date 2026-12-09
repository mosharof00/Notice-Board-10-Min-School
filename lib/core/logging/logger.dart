import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';

/// App-wide logger. Silent in release builds.
abstract final class Log {
  static final Logger _logger = Logger(
    level: kReleaseMode ? Level.off : Level.debug,
    printer: PrettyPrinter(methodCount: 0, errorMethodCount: 5),
  );

  static void d(Object? message) => _logger.d(message);

  static void i(Object? message) => _logger.i(message);

  static void w(Object? message) => _logger.w(message);

  static void e(Object? message, [StackTrace? stackTrace]) =>
      _logger.e(message, stackTrace: stackTrace);
}
