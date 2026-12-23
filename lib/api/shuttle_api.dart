import 'models.dart';

/// The shuttle backend. Every call is asynchronous and may throw
/// [ApiException] (refused) or [ApiUnavailableException] (no answer).
abstract interface class ShuttleApi {
  Future<List<ShuttleRoute>> getRoutes();

  /// Trips of [routeId] departing on [date], an IST calendar date
  /// (only year, month and day are read).
  Future<List<Trip>> getTrips(String routeId, DateTime date);

  Future<Booking> createBooking(BookingRequest request);

  Future<List<Booking>> getBookings(String phone);

  Future<Booking> cancelBooking(String bookingId);
}
