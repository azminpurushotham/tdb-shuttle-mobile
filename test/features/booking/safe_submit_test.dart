import 'dart:async';

import 'package:bookingapp/api/api_exceptions.dart';
import 'package:bookingapp/api/mock_shuttle_api.dart';
import 'package:bookingapp/api/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import 'booking_flow_test.dart' show fillForm, openTomorrowsSixAm, tripId;

const phone = '9876543210';

Future<List<Booking>> bookingsOf(
  WidgetTester tester,
  MockShuttleApi api,
) async => (await tester.runAsync(() => api.getBookings(phone)))!;

void main() {
  testWidgets('double tap during a slow request creates one booking', (
    tester,
  ) async {
    final api = _SlowCreateApi();
    await pumpApp(tester, api: api);
    await openTomorrowsSixAm(tester);
    await fillForm(tester, seats: '3');

    final book = find.byKey(const Key('book-button'));
    // Two taps in the same frame, then one more while the request is out.
    await tester.tap(book);
    await tester.tap(book, warnIfMissed: false);
    await tester.pump();
    await tester.tap(book, warnIfMissed: false);
    await tester.pump();

    expect(tester.widget<FilledButton>(book).onPressed, isNull);
    api.gate.complete();
    await tester.pumpAndSettle();

    expect(api.calls, 1);
    expect(find.text('Booking confirmed'), findsOneWidget);
    expect(await bookingsOf(tester, api), hasLength(1));
  });

  testWidgets('lost response: form keeps values, retry does not double book', (
    tester,
  ) async {
    final api = instantApi()..failNext(FailurePoint.afterServer);
    await pumpApp(tester, api: api);
    await openTomorrowsSixAm(tester);
    await fillForm(tester, seats: '3');

    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();

    // The server booked, but the app only saw an error.
    expect(find.byKey(const Key('booking-error')), findsOneWidget);
    expect(find.text('Anu Nair'), findsOneWidget);
    expect(find.text(phone), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    expect(await bookingsOf(tester, api), hasLength(1));

    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();

    expect(find.text('Booking confirmed'), findsOneWidget);
    final bookings = await bookingsOf(tester, api);
    expect(bookings, hasLength(1));
    expect(bookings.single.trip.remainingSeats, 7);
  });

  testWidgets('retry after leaving and reopening the form books once', (
    tester,
  ) async {
    final api = instantApi()..failNext(FailurePoint.afterServer);
    await pumpApp(tester, api: api);
    await openTomorrowsSixAm(tester);
    await fillForm(tester, seats: '3');
    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('booking-error')), findsOneWidget);

    // Back to the list (it now shows 7 left), then the same bus again.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final tile = find.byKey(const ValueKey('trip-$tripId'));
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();
    await fillForm(tester, seats: '3');
    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();

    expect(find.text('Booking confirmed'), findsOneWidget);
    expect(await bookingsOf(tester, api), hasLength(1));
  });

  testWidgets('request that never arrived: retry books once', (tester) async {
    final api = instantApi()..failNext(FailurePoint.beforeServer);
    await pumpApp(tester, api: api);
    await openTomorrowsSixAm(tester);
    await fillForm(tester, seats: '3');

    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('booking-error')), findsOneWidget);
    expect(await bookingsOf(tester, api), isEmpty);

    await tester.tap(find.byKey(const Key('book-button')));
    await tester.pumpAndSettle();
    expect(find.text('Booking confirmed'), findsOneWidget);
    expect(await bookingsOf(tester, api), hasLength(1));
  });

  group('mock API idempotency', () {
    const request = BookingRequest(
      tripId: tripId,
      name: 'Anu',
      phone: phone,
      seats: 3,
      idempotencyKey: 'k1',
    );

    test('same key returns the same booking', () async {
      final api = instantApi();
      final first = await api.createBooking(request);
      final again = await api.createBooking(request);
      expect(again.id, first.id);
      expect(again.trip.remainingSeats, 7);
    });

    test('same key with different details is refused', () async {
      final api = instantApi();
      await api.createBooking(request);
      await expectLater(
        api.createBooking(
          const BookingRequest(
            tripId: tripId,
            name: 'Anu',
            phone: phone,
            seats: 4,
            idempotencyKey: 'k1',
          ),
        ),
        throwsA(
          isA<ApiException>().having(
            (e) => e.code,
            'code',
            ApiException.idempotencyConflict,
          ),
        ),
      );
    });

    test('a lost response still saved the booking', () async {
      final api = instantApi()..failNext(FailurePoint.afterServer);
      await expectLater(
        api.createBooking(request),
        throwsA(isA<ApiUnavailableException>()),
      );
      expect(await api.getBookings(phone), hasLength(1));
    });
  });
}

class _SlowCreateApi extends MockShuttleApi {
  _SlowCreateApi()
    : super(clock: testClock, failureRate: 0, latency: () => Duration.zero);

  final gate = Completer<void>();
  var calls = 0;

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    calls++;
    await gate.future;
    return super.createBooking(request);
  }
}
