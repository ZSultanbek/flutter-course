/// Everything that can go wrong between the app and the API.
///
/// `sealed` means the compiler knows every subtype, so a `switch` over an
/// [ApiException] must handle all of them.
sealed class ApiException implements Exception {
  const ApiException(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The phone has no network, or the host could not be reached.
final class NoConnectionException extends ApiException {
  const NoConnectionException()
    : super('The phone could not reach the festival server');
}

/// The server did not answer within the timeout.
final class TimeoutApiException extends ApiException {
  const TimeoutApiException() : super('The server took too long to answer');
}

/// 401 / 403.
final class UnauthorizedException extends ApiException {
  const UnauthorizedException() : super('Not allowed');
}

/// 404.
final class NotFoundException extends ApiException {
  const NotFoundException() : super('Not found');
}

/// 5xx.
final class ServerException extends ApiException {
  const ServerException(this.statusCode) : super('Server error');

  final int statusCode;
}

/// The answer arrived but it is not what the contract promised.
final class BadResponseException extends ApiException {
  const BadResponseException(super.message);
}
