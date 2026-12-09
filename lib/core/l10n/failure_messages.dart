import '../errors/app_failure.dart';
import 'locale_keys.g.dart';

extension FailureMessage on AppFailure {
  /// Translation key for a short, friendly explanation of this failure.
  String get messageKey => switch (this) {
    NetworkFailure() => LocaleKeys.states_error_network,
    ServerFailure() || UnknownFailure() => LocaleKeys.states_error_server,
  };
}
