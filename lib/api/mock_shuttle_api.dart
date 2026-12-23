import 'dart:math';

import '../core/utils/ist.dart';
import 'api_exceptions.dart';
import 'models.dart';
import 'shuttle_api.dart';

/// Where a simulated failure happens.
enum FailurePoint {
  /// The request never reached the server; nothing changed.
  beforeServer,

  /// The server acted but the answer was lost; the caller still sees an
  /// error. Only writes (create, cancel) can fail here.
  afterServer,
}

/// In-memory [ShuttleApi]. Each call waits a random 200–1500 ms and fails
/// with [ApiUnavailableException] at [failureRate] (default 20 %). For
/// writes, half of those failures happen after the server has acted, as
/// when a response is lost on a weak mobile network.
///
/// [createBooking] is idempotent on [BookingRequest.idempotencyKey].
///
/// Seeds four routes with trips for today and the next six days (IST).
/// Today's earlier trips have departed; some trips are full, and the
/// 06:00 Nilakkal–Pamba bus always starts with 10 seats left.
class MockShuttleApi implements ShuttleApi {
  MockShuttleApi({
    DateTime Function()? clock,
    Random? random,
    this.failureRate = 0.2,
    Duration Function()? latency,
    int seed = 42,
  }) : _clock = clock ?? DateTime.now,
       _random = random ?? Random() {
    _latency = latency ?? _randomLatency;
    _seed(Random(seed));
  }

  static const capacity = 40;
  static const maxSeatsPerBooking = 10;

  static const routes = [
    ShuttleRoute(id: 'NLK-PMB', from: 'Nilakkal', to: 'Pamba'),
    ShuttleRoute(id: 'PMB-NLK', from: 'Pamba', to: 'Nilakkal'),
    ShuttleRoute(id: 'ERU-PMB', from: 'Erumeli', to: 'Pamba'),
    ShuttleRoute(id: 'CGR-PMB', from: 'Chengannur', to: 'Pamba'),
  ];

  /// Departure times (IST hour, minute) per route.
  static final Map<String, List<(int, int)>> _timetable = {
    // Chain service runs round the clock in the season.
    'NLK-PMB': [for (var h = 0; h < 24; h++) (h, 0)],
    'PMB-NLK': [for (var h = 0; h < 24; h++) (h, 30)],
    'ERU-PMB': [for (var h = 4; h <= 20; h += 2) (h, 15)],
    'CGR-PMB': [(4, 30), (9, 30), (14, 30), (19, 30)],
  };

  final DateTime Function() _clock;
  final Random _random;
  late final Duration Function() _latency;

  /// Chance (0–1) that a call fails with [ApiUnavailableException].
  double failureRate;

  final Map<String, Trip> _trips = {};
  final Map<String, Booking> _bookings = {};

  /// Idempotency key → the request it was first used for and its booking.
  final Map<String, (BookingRequest, String)> _byKey = {};

  final List<FailurePoint> _scripted = [];

  /// Makes the next write (create or cancel) fail at [point], whatever
  /// [failureRate] says. For tests and demos.
  void failNext(FailurePoint point) => _scripted.add(point);
  var _nextBookingNumber = 1;

  Duration _randomLatency() =>
      Duration(milliseconds: 200 + _random.nextInt(1301));

  void _seed(Random seeded) {
    final today = Ist.dateOf(_clock());
    for (final route in routes) {
      for (var day = 0; day < 7; day++) {
        final date = today.add(Duration(days: day));
        var index = 0;
        for (final (hour, minute) in _timetable[route.id]!) {
          final departure = Ist.at(date, hour, minute);
          final id =
              '${route.id}-${Ist.isoDate(date)}-'
              '${hour.toString().padLeft(2, '0')}'
              '${minute.toString().padLeft(2, '0')}';
          final int remaining;
          if (route.id == 'NLK-PMB' && hour == 6) {
            remaining = 10;
          } else if (index % 5 == 2) {
            remaining = 0;
          } else {
            remaining = 1 + seeded.nextInt(capacity);
          }
          _trips[id] = Trip(
            id: id,
            route: route,
            departure: departure,
            capacity: capacity,
            remainingSeats: remaining,
          );
          index++;
        }
      }
    }
  }

  /// Latency, then maybe a failure before the server sees the call.
  /// Returns whether the answer should be lost after the server acts.
  Future<bool> _network({bool write = false}) async {
    await Future<void>.delayed(_latency());
    if (write && _scripted.isNotEmpty) {
      if (_scripted.removeAt(0) == FailurePoint.beforeServer) {
        throw const ApiUnavailableException();
      }
      return true;
    }
    if (_random.nextDouble() >= failureRate) return false;
    if (write && _random.nextBool()) return true;
    throw const ApiUnavailableException();
  }

  /// Lost responses: the work is done, the caller gets an error anyway.
  T _answer<T>(T result, {required bool lost}) {
    if (lost) throw const ApiUnavailableException('Response lost');
    return result;
  }

  @override
  Future<List<ShuttleRoute>> getRoutes() async {
    await _network();
    return routes;
  }

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    await _network();
    if (!routes.any((route) => route.id == routeId)) {
      throw ApiException(ApiException.invalidRequest, 'No route $routeId');
    }
    final trips =
        _trips.values
            .where(
              (trip) =>
                  trip.route.id == routeId &&
                  Ist.sameDate(Ist.dateOf(trip.departure), date),
            )
            .toList()
          ..sort((a, b) => a.departure.compareTo(b.departure));
    return trips;
  }

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    final lost = await _network(write: true);
    final key = request.idempotencyKey;
    final earlier = key.isEmpty ? null : _byKey[key];
    if (earlier != null) {
      final (firstRequest, bookingId) = earlier;
      if (firstRequest != request) {
        throw const ApiException(
          ApiException.idempotencyConflict,
          'Key reused for a different booking',
        );
      }
      final booking = _bookings[bookingId]!;
      return _answer(
        booking.copyWith(trip: _trips[booking.trip.id]),
        lost: lost,
      );
    }
    final trip = _trips[request.tripId];
    if (trip == null) {
      throw ApiException(ApiException.tripNotFound, request.tripId);
    }
    if (trip.hasDeparted(_clock())) {
      throw const ApiException(ApiException.tripDeparted, 'Trip departed');
    }
    if (request.name.trim().isEmpty ||
        request.phone.length != 10 ||
        request.seats < 1 ||
        request.seats > maxSeatsPerBooking) {
      throw const ApiException(ApiException.invalidRequest, 'Bad request');
    }
    if (request.seats > trip.remainingSeats) {
      throw const ApiException(ApiException.notEnoughSeats, 'Not enough seats');
    }
    final updated = trip.copyWith(
      remainingSeats: trip.remainingSeats - request.seats,
    );
    _trips[trip.id] = updated;
    final booking = Booking(
      id: 'BK-${(_nextBookingNumber++).toString().padLeft(5, '0')}',
      trip: updated,
      name: request.name.trim(),
      phone: request.phone,
      seats: request.seats,
      status: BookingStatus.confirmed,
    );
    _bookings[booking.id] = booking;
    if (key.isNotEmpty) _byKey[key] = (request, booking.id);
    return _answer(booking, lost: lost);
  }

  @override
  Future<List<Booking>> getBookings(String phone) async {
    await _network();
    return [
      for (final booking in _bookings.values)
        if (booking.phone == phone)
          booking.copyWith(trip: _trips[booking.trip.id]),
    ]..sort((a, b) => a.trip.departure.compareTo(b.trip.departure));
  }

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    final lost = await _network(write: true);
    final booking = _bookings[bookingId];
    if (booking == null) {
      throw ApiException(ApiException.bookingNotFound, bookingId);
    }
    if (booking.status == BookingStatus.cancelled) {
      throw const ApiException(ApiException.alreadyCancelled, 'Cancelled');
    }
    final trip = _trips[booking.trip.id]!;
    if (trip.hasDeparted(_clock())) {
      throw const ApiException(ApiException.tripDeparted, 'Trip departed');
    }
    final released = trip.copyWith(
      remainingSeats: trip.remainingSeats + booking.seats,
    );
    _trips[trip.id] = released;
    final cancelled = booking.copyWith(
      status: BookingStatus.cancelled,
      trip: released,
    );
    _bookings[bookingId] = cancelled;
    return _answer(cancelled, lost: lost);
  }
}
