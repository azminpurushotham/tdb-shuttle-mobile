import 'dart:async';

import 'package:bookingapp/api/api_exceptions.dart';
import 'package:bookingapp/api/mock_shuttle_api.dart';
import 'package:bookingapp/api/models.dart';
import 'package:bookingapp/core/utils/ist.dart';
import 'package:bookingapp/features/my_bookings/presentation/providers/my_bookings_controller.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';
import '../booking/booking_flow_test.dart' show fillForm, openTomorrowsSixAm;

class _GatedApi extends MockShuttleApi {
  _GatedApi()
    : super(clock: testClock, failureRate: 0, latency: () => Duration.zero);

  final gate = Completer<void>();
  int calls = 0;

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    calls++;
    await gate.future;
    return super.cancelBooking(bookingId);
  }

  /// Cancels without the gate, as another channel (a counter) would.
  Future<Booking> cancelDirectly(String id) => super.cancelBooking(id);
}

/// Loses the cancel response, then cannot answer the re-check either.
class _BlindApi extends _GatedApi {
  var blind = false;

  /// When set, getBookings waits for it (a slow status check).
  Completer<void>? holdBookings;

  @override
  Future<Booking> cancelBooking(String bookingId) {
    if (blind) failNext(FailurePoint.afterServer);
    return super.cancelBooking(bookingId);
  }

  @override
  Future<List<Booking>> getBookings(String phone) async {
    if (blind) throw const ApiUnavailableException();
    await holdBookings?.future;
    return super.getBookings(phone);
  }
}

Future<void> _lookup(WidgetTester tester, String number) async {
  await tester.enterText(find.byType(TextFormField), number);
  await tester.tap(find.text('Show bookings'));
  await tester.pumpAndSettle();
}

Future<void> _open(
  WidgetTester tester,
  MockShuttleApi api, {
  String day = '24',
  DateTime Function()? clock,
}) async {
  await tester.runAsync(
    () => api.createBooking(
      BookingRequest(
        tripId: 'NLK-PMB-2026-12-$day-0600',
        name: 'Anu',
        phone: '9876543210',
        seats: 3,
      ),
    ),
  );
  await pumpApp(tester, api: api, clock: clock);
  await tester.tap(find.text('My bookings'));
  await tester.pumpAndSettle();
  await _lookup(tester, '+91 98765-43210');
}

Future<void> _confirm(WidgetTester tester) async {
  await tester.tap(find.text('Cancel booking'));
  await tester.pumpAndSettle();
  await tester.tap(find.widgetWithText(FilledButton, 'Cancel booking'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('lookup limits mobile input and strips the trunk prefix', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    final field = find.byType(TextFormField);
    await tester.enterText(field, '98765432101234');
    expect(
      tester.widget<EditableText>(find.byType(EditableText)).controller.text,
      isEmpty,
    );
    await tester.enterText(field, '09876543210');
    expect(find.text('9876543210'), findsOneWidget);
  });

  setUpAll(() => initializeDateFormatting('en'));

  test('UTC evening falls on the next IST date regardless of device zone', () {
    final instant = DateTime.utc(2026, 12, 23, 19);
    expect(Ist.dateOf(instant), DateTime.utc(2026, 12, 24));
    expect(Ist.time(instant, 'en'), matches(RegExp(r'^12:30\sAM$')));
  });

  testWidgets('shows the right booking and cancels before the API responds', (
    tester,
  ) async {
    final api = _GatedApi();
    await _open(tester, api);
    expect(find.text('Nilakkal – Pamba'), findsOneWidget);
    expect(
      find.textContaining(RegExp(r'Dec 24, 2026 · 6:00\sAM')),
      findsOneWidget,
    );
    expect(find.textContaining('3 seats'), findsOneWidget);
    expect(find.text('Confirmed'), findsOneWidget);

    await tester.tap(find.text('Cancel booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Keep booking'));
    await tester.pumpAndSettle();
    expect(api.calls, 0);
    expect(find.text('Confirmed'), findsOneWidget);

    await _confirm(tester);
    expect(api.calls, 1);
    expect(api.gate.isCompleted, isFalse);
    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Cancel booking'), findsNothing);
    expect(find.text('Waiting for confirmation…'), findsOneWidget);

    api.gate.complete();
    await tester.pumpAndSettle();
    expect(find.text('Waiting for confirmation…'), findsNothing);
    expect(find.text('Cancelled'), findsOneWidget);
    await _lookup(tester, '9876543211');
    expect(find.text('Cancelled'), findsNothing);
    expect(find.text('No bookings for this number.'), findsOneWidget);
  });

  testWidgets(
    'failed cancellation restores Confirmed and keeps an inline error',
    (tester) async {
      // The request never reaches the server: nothing was cancelled.
      final api = _GatedApi();
      await _open(tester, api);
      api.failNext(FailurePoint.beforeServer);
      await _confirm(tester);
      expect(find.text('Cancelled'), findsOneWidget);
      api.gate.complete();
      await tester.pumpAndSettle();

      expect(find.text('Confirmed'), findsOneWidget);
      expect(find.text('Cancelled'), findsNothing);
      expect(find.byType(SnackBar), findsOneWidget);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.textContaining('Cancellation failed.'), findsOneWidget);

      await _confirm(tester);
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.textContaining('Cancellation failed.'), findsNothing);
    },
  );

  testWidgets('lost cancel response keeps Cancelled after asking the server', (
    tester,
  ) async {
    // The server cancels, but its answer is lost on the way back.
    final api = _GatedApi();
    await _open(tester, api);
    api.failNext(FailurePoint.afterServer);
    await _confirm(tester);
    expect(find.text('Cancelled'), findsOneWidget);
    api.gate.complete();
    await tester.pumpAndSettle();

    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.text('Confirmed'), findsNothing);
    expect(find.textContaining('Cancellation failed.'), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    final bookings = await tester.runAsync(() => api.getBookings('9876543210'));
    expect(bookings!.single.status, BookingStatus.cancelled);
    expect(bookings.single.trip.remainingSeats, 10);
  });

  testWidgets('lost response and failed re-check says the outcome is unknown', (
    tester,
  ) async {
    final api = _BlindApi();
    await _open(tester, api);
    api.blind = true;
    await _confirm(tester);
    api.gate.complete();
    await tester.pumpAndSettle();

    // Neither outcome is claimed: not Cancelled, not Confirmed.
    expect(find.text('Status not confirmed'), findsOneWidget);
    expect(find.text('Confirmed'), findsNothing);
    expect(find.text('Cancelled'), findsNothing);
    expect(find.textContaining('Cancellation failed'), findsNothing);
    expect(
      find.textContaining(
        'could not confirm whether the booking was cancelled',
      ),
      findsWidgets,
    );
    final spoken = tester.takeAnnouncements().map((a) => a.message);
    expect(spoken, hasLength(1));
    expect(spoken.single, startsWith('We could not confirm'));
  });

  testWidgets(
    'unverified cancel is checked, not retried, even after departure',
    (tester) async {
      var now = testNow;
      final api = _BlindApi();
      await _open(tester, api, clock: () => now);
      api.blind = true;
      await _confirm(tester);
      api.gate.complete();
      await tester.pumpAndSettle();
      expect(find.text('Status not confirmed'), findsOneWidget);
      tester.takeAnnouncements();

      // A guessed status offers a check, not another cancel.
      expect(find.text('Cancel booking'), findsNothing);
      expect(find.text('Check status'), findsOneWidget);

      // Connection back; the bus has left meanwhile (06:00 IST on the 24th).
      api.blind = false;
      now = DateTime.utc(2026, 12, 24, 1);
      await tester.tap(find.text('Check status'));
      await tester.pumpAndSettle();

      // The server cancelled it: shown as Cancelled, never back to Confirmed.
      expect(find.text('Cancelled'), findsOneWidget);
      expect(find.text('Confirmed'), findsNothing);
      expect(
        tester.takeAnnouncements().map((a) => a.message),
        contains('Booking BK-00001 cancelled.'),
      );
      final server = await tester.runAsync(() => api.getBookings('9876543210'));
      expect(server!.single.status, BookingStatus.cancelled);
    },
  );

  testWidgets('a status check blocks reloading until it answers', (
    tester,
  ) async {
    final api = _BlindApi();
    await _open(tester, api);
    api.blind = true;
    await _confirm(tester);
    api.gate.complete();
    await tester.pumpAndSettle();

    api
      ..blind = false
      ..holdBookings = Completer<void>();
    await tester.tap(find.text('Check status'));
    await tester.pump();
    // While it checks: no second check and no reload of the list.
    final showBookings = find.widgetWithText(FilledButton, 'Show bookings');
    expect(tester.widget<FilledButton>(showBookings).onPressed, isNull);
    expect(
      tester
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Check status'),
          )
          .onPressed,
      isNull,
    );

    api.holdBookings!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Cancelled'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cancel on an unverified row asks the server first', (
    tester,
  ) async {
    var now = testNow;
    final api = _BlindApi();
    await _open(tester, api, clock: () => now);
    api.blind = true;
    await _confirm(tester);
    api.gate.complete();
    await tester.pumpAndSettle();

    // Even if something calls cancel() directly after departure, the
    // server's answer wins over the departure refusal.
    api.blind = false;
    now = DateTime.utc(2026, 12, 24, 1);
    final container = ProviderScope.containerOf(
      tester.element(find.text('Status not confirmed')),
    );
    final outcome = await tester.runAsync(
      () => container
          .read(myBookingsProvider('9876543210').notifier)
          .cancel('BK-00001'),
    );
    await tester.pumpAndSettle();
    expect(outcome, isA<Cancelled>());
    expect(find.text('Cancelled'), findsOneWidget);
  });

  testWidgets('bus departing while the dialog is open is not "cancelled"', (
    tester,
  ) async {
    var now = testNow; // 10:15 IST; the bus leaves at 11:00.
    final api = MockShuttleApi(
      clock: () => now,
      failureRate: 0,
      latency: () => Duration.zero,
    );
    await tester.runAsync(
      () => api.createBooking(
        const BookingRequest(
          tripId: 'NLK-PMB-2026-12-23-1100',
          name: 'Anu',
          phone: '9876543210',
          seats: 1,
        ),
      ),
    );
    await pumpApp(tester, api: api, clock: () => now);
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    await _lookup(tester, '9876543210');

    await tester.tap(find.text('Cancel booking'));
    await tester.pumpAndSettle();
    now = DateTime.utc(2026, 12, 23, 5, 30); // 11:00 IST: departed.
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel booking'));
    await tester.pumpAndSettle();

    final spoken = tester.takeAnnouncements().map((a) => a.message).toList();
    expect(spoken, isNot(contains('Booking BK-00001 cancelled.')));
    expect(spoken.single, contains('This bus has already departed.'));
    expect(find.text('Cancelled'), findsNothing);
    expect(find.text('Confirmed'), findsOneWidget);
    final server = await tester.runAsync(() => api.getBookings('9876543210'));
    expect(server!.single.status, BookingStatus.confirmed);
  });

  testWidgets('already_cancelled from the server shows Cancelled', (
    tester,
  ) async {
    final api = _GatedApi();
    await _open(tester, api);
    // Cancelled elsewhere (e.g. at a counter) after the list was loaded.
    final booking = (await tester.runAsync(
      () => api.getBookings('9876543210'),
    ))!.single;
    await tester.runAsync(() => api.cancelDirectly(booking.id));
    await _confirm(tester);
    api.gate.complete();
    await tester.pumpAndSettle();

    expect(find.text('Cancelled'), findsOneWidget);
    expect(find.textContaining('Cancellation failed.'), findsNothing);
  });

  testWidgets('departed booking explains why there is no cancel action', (
    tester,
  ) async {
    final api = MockShuttleApi(
      clock: () => testNow.subtract(const Duration(hours: 5)),
      failureRate: 0,
      latency: () => Duration.zero,
    );
    await _open(tester, api, day: '23');
    expect(find.text('Confirmed'), findsOneWidget);
    expect(find.textContaining('This bus has departed'), findsOneWidget);
    expect(find.text('Cancel booking'), findsNothing);
  });

  testWidgets('validates the phone and retries a failed lookup', (
    tester,
  ) async {
    final api = instantApi();
    await pumpApp(tester, api: api);
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    await _lookup(tester, '123');
    expect(find.text('Enter a 10-digit Indian mobile number.'), findsOneWidget);
    api.failureRate = 1;
    await _lookup(tester, '9876543210');
    expect(find.text('Something went wrong'), findsOneWidget);
    api.failureRate = 0;
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.text('No bookings for this number.'), findsOneWidget);
  });

  testWidgets('confirmation opens bookings and cancellation refreshes seats', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTomorrowsSixAm(tester);
    await fillForm(tester, seats: '3');
    await tapBook(tester, settle: false);
    await tester.pumpAndSettle();
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    expect(find.text('9876543210'), findsOneWidget);
    await _confirm(tester);
    await tester.pageBack();
    await tester.pumpAndSettle();
    final tile = find.byKey(const ValueKey('trip-NLK-PMB-2026-12-24-0600'));
    await tester.scrollUntilVisible(tile, 200);
    expect(
      find.descendant(of: tile, matching: find.text('10 of 40 seats left')),
      findsOneWidget,
    );
  });
}
