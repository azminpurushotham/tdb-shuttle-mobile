import 'package:bookingapp/api/api_exceptions.dart';
import 'package:bookingapp/api/mock_shuttle_api.dart';
import 'package:bookingapp/api/models.dart';
import 'package:bookingapp/core/utils/ist.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  final today = Ist.dateOf(testNow);
  final tomorrow = today.add(const Duration(days: 1));

  test('seeds at least three routes with trips for seven days', () async {
    final api = instantApi();
    final routes = await api.getRoutes();
    expect(routes.length, greaterThanOrEqualTo(3));
    for (final route in routes) {
      for (var day = 0; day < 7; day++) {
        final trips = await api.getTrips(
          route.id,
          today.add(Duration(days: day)),
        );
        expect(trips, isNotEmpty, reason: '${route.id} day $day');
      }
    }
    expect(
      await api.getTrips('NLK-PMB', today.add(const Duration(days: 7))),
      isEmpty,
    );
  });

  test('seeds full and already-departed trips', () async {
    final trips = await instantApi().getTrips('NLK-PMB', today);
    expect(trips.where((trip) => trip.isFull), isNotEmpty);
    expect(trips.where((trip) => trip.hasDeparted(testNow)), isNotEmpty);
    expect(trips.where((trip) => trip.isBookable(testNow)), isNotEmpty);
  });

  test('booking takes seats and refuses more than remain', () async {
    final api = instantApi();
    final trip = (await api.getTrips(
      'NLK-PMB',
      tomorrow,
    )).firstWhere((trip) => trip.remainingSeats == 10);

    final booking = await api.createBooking(
      BookingRequest(
        tripId: trip.id,
        name: 'Anu',
        phone: '9876543210',
        seats: 3,
      ),
    );
    expect(booking.trip.remainingSeats, 7);

    await expectLater(
      api.createBooking(
        BookingRequest(
          tripId: trip.id,
          name: 'Anu',
          phone: '9876543210',
          seats: 8,
        ),
      ),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiException.notEnoughSeats,
        ),
      ),
    );
  });

  test('departed trips cannot be booked', () async {
    final api = instantApi();
    final departed = (await api.getTrips(
      'NLK-PMB',
      today,
    )).firstWhere((trip) => trip.hasDeparted(testNow) && !trip.isFull);
    await expectLater(
      api.createBooking(
        BookingRequest(
          tripId: departed.id,
          name: 'Anu',
          phone: '9876543210',
          seats: 1,
        ),
      ),
      throwsA(
        isA<ApiException>().having(
          (e) => e.code,
          'code',
          ApiException.tripDeparted,
        ),
      ),
    );
  });

  test('fails at the configured rate', () async {
    final api = MockShuttleApi(
      clock: testClock,
      failureRate: 1,
      latency: () => Duration.zero,
    );
    await expectLater(api.getRoutes(), throwsA(isA<ApiUnavailableException>()));
  });

  test('default latency is between 200 and 1500 ms', () async {
    final api = MockShuttleApi(clock: testClock, failureRate: 0);
    final watch = Stopwatch()..start();
    await api.getRoutes();
    expect(watch.elapsedMilliseconds, inInclusiveRange(200, 1600));
  });

  test('cancelling releases seats', () async {
    final api = instantApi();
    final trip = (await api.getTrips(
      'NLK-PMB',
      tomorrow,
    )).firstWhere((trip) => trip.remainingSeats == 10);
    final booking = await api.createBooking(
      BookingRequest(
        tripId: trip.id,
        name: 'Anu',
        phone: '9876543210',
        seats: 4,
      ),
    );
    final cancelled = await api.cancelBooking(booking.id);
    expect(cancelled.status, BookingStatus.cancelled);
    expect(cancelled.trip.remainingSeats, 10);
  });
}
