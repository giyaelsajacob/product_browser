/// Errors surfaced to the UI. The message is safe to show to users.
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// The device could not reach the server (no connection, DNS, timeout).
class NetworkException extends AppException {
  const NetworkException([
    super.message = 'No internet connection. Check your network and try again.',
  ]);
}

/// The server answered with a non-success status code.
class ServerException extends AppException {
  const ServerException(this.statusCode)
      : super('The server returned an error ($statusCode). Please try again.');
  final int statusCode;
}

/// The response body could not be parsed.
class DataFormatException extends AppException {
  const DataFormatException()
      : super('Received unexpected data from the server.');
}
