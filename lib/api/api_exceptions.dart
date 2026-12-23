/// The server answered and refused the request. [code] is stable and is what
/// the app maps to a message; [message] is for logs.
class ApiException implements Exception {
  const ApiException(this.code, this.message);

  final String code;
  final String message;

  static const tripNotFound = 'trip_not_found';
  static const tripDeparted = 'trip_departed';
  static const notEnoughSeats = 'not_enough_seats';
  static const invalidRequest = 'invalid_request';
  static const bookingNotFound = 'booking_not_found';
  static const alreadyCancelled = 'already_cancelled';
  static const idempotencyConflict = 'idempotency_conflict';

  @override
  String toString() => 'ApiException($code): $message';
}

/// The call did not get a usable answer (timeout, dropped connection, 5xx).
/// The caller cannot tell whether the server acted on it.
class ApiUnavailableException implements Exception {
  const ApiUnavailableException([this.message = 'Service unavailable']);

  final String message;

  @override
  String toString() => 'ApiUnavailableException: $message';
}
