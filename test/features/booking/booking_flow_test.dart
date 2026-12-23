import 'package:bookingapp/api/api_exceptions.dart';
import 'package:bookingapp/api/mock_shuttle_api.dart';
import 'package:bookingapp/api/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

const tripId = 'NLK-PMB-2026-12-24-0600';

Future<void> openTomorrowsSixAm(WidgetTester tester) async {
  await chooseRoute(tester, 'Nilakkal – Pamba');
  await tester.tap(find.byKey(const Key('date-2026-12-24')));
  await tester.pumpAndSettle();
  final tile = find.byKey(const ValueKey('trip-$tripId'));
  await tester.scrollUntilVisible(tile, 200);
  await tester.ensureVisible(tile);
  await tester.pumpAndSettle();
  expect(
    find.descendant(of: tile, matching: find.text('10 of 40 seats left')),
    findsOneWidget,
  );
  await tester.tap(tile);
  await tester.pumpAndSettle();
}

Future<void> fillForm(WidgetTester tester, {required String seats}) async {
  await typeInto(tester, 'name-field', 'Anu Nair');
  await typeInto(tester, 'phone-field', '9876543210');
  await typeInto(tester, 'seats-field', seats);
}

void main() {
  testWidgets('limits names, mobile numbers and seat counts during entry', (
    tester,
  ) async {
    await pumpApp(tester);
    await openTomorrowsSixAm(tester);

    String value(String key) => tester
        .widget<EditableText>(
          find.descendant(
            of: find.byKey(Key(key)),
            matching: find.byType(EditableText),
          ),
        )
        .controller
        .text;

    await typeInto(tester, 'name-field', 'കു' * 61);
    expect(value('name-field'), 'കു' * 60);
    await typeInto(tester, 'name-field', "A. D’Souza-കുമാർ12!");
    expect(value('name-field'), "A. D’Souza-കുമാർ");

    await typeInto(tester, 'phone-field', '98765432109');
    expect(value('phone-field'), isEmpty);
    await typeInto(tester, 'phone-field', '+91 98765-43210');
    expect(value('phone-field'), '9876543210');
    await typeInto(tester, 'phone-field', '9876543210a');
    expect(value('phone-field'), '9876543210');

    await typeInto(tester, 'seats-field', '');
    for (final invalid in ['123', '1.5', '-1', '2a']) {
      await typeInto(tester, 'seats-field', invalid);
      expect(value('seats-field'), isEmpty);
    }
    await typeInto(tester, 'seats-field', '11');
    await tester.pumpAndSettle();
    expect(find.text('Only 10 seats left.'), findsOneWidget);
    await typeInto(tester, 'seats-field', '10');
    await tapBook(tester);
    expect(find.text('Booking confirmed'), findsOneWidget);
  });

  testWidgets('booking 3 of 10 seats leaves 7', (tester) async {
    final api = instantApi();
    await pumpApp(tester, api: api);
    await openTomorrowsSixAm(tester);

    await fillForm(tester, seats: '3');
    await tapBook(tester, settle: false);
    await tester.pumpAndSettle();

    expect(find.text('Booking confirmed'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pumpAndSettle();

    final tile = find.byKey(const ValueKey('trip-$tripId'));
    await tester.scrollUntilVisible(tile, 200);
    expect(
      find.descendant(of: tile, matching: find.text('7 of 40 seats left')),
      findsOneWidget,
    );
  });

  testWidgets('form refuses more seats than remain', (tester) async {
    final api = instantApi();
    await pumpApp(tester, api: api);
    await openTomorrowsSixAm(tester);

    await fillForm(tester, seats: '11');
    await tapBook(tester, settle: false);
    await tester.pumpAndSettle();

    expect(find.text('Only 10 seats left.'), findsOneWidget);
    expect(find.text('Booking confirmed'), findsNothing);
    expect(await tester.runAsync(() => api.getBookings('9876543210')), isEmpty);
  });

  testWidgets('invalid fields are not sent', (tester) async {
    final api = instantApi();
    await pumpApp(tester, api: api);
    await openTomorrowsSixAm(tester);

    await tester.enterText(find.byKey(const Key('phone-field')), '12345');
    await tapBook(tester, settle: false);
    await tester.pumpAndSettle();

    expect(find.text("Enter the pilgrim's name."), findsOneWidget);
    expect(find.text('Enter a 10-digit Indian mobile number.'), findsOneWidget);
    expect(await tester.runAsync(() => api.getBookings('12345')), isEmpty);
  });

  testWidgets('full and departed trips cannot be opened', (tester) async {
    await pumpApp(tester);
    await chooseRoute(tester, 'Nilakkal – Pamba');

    // Today 10:15 IST: 06:00 has departed; index 2 (02:00) is seeded full
    // and has departed too, so check a full one later in the day.
    final departed = find.byKey(const ValueKey('trip-NLK-PMB-2026-12-23-0600'));
    expect(tester.widget<ListTile>(departed).enabled, isFalse);
    expect(
      find.descendant(of: departed, matching: find.text('Departed')),
      findsOneWidget,
    );

    final full = find.byKey(const ValueKey('trip-NLK-PMB-2026-12-23-1200'));
    await tester.scrollUntilVisible(full, 200);
    expect(tester.widget<ListTile>(full).enabled, isFalse);
    expect(
      find.descendant(of: full, matching: find.text('Full')),
      findsOneWidget,
    );
  });

  testWidgets('seats sold at the counter meanwhile update the form', (
    tester,
  ) async {
    await pumpApp(tester, api: _CounterSalesApi());
    await openTomorrowsSixAm(tester);

    await fillForm(tester, seats: '3');
    await tapBook(tester, settle: false);
    await tester.pumpAndSettle();

    expect(
      find.text('Not enough seats left. Choose fewer seats.'),
      findsOneWidget,
    );
    expect(find.text('2 of 40 seats left'), findsOneWidget);

    await tapBook(tester, settle: false);
    await tester.pumpAndSettle();
    expect(find.text('Only 2 seats left.'), findsOneWidget);
  });

  testWidgets('a failed booking shows why and keeps the form', (tester) async {
    final api = _RefusingApi();
    await pumpApp(tester, api: api);
    await openTomorrowsSixAm(tester);

    await fillForm(tester, seats: '3');
    await tapBook(tester, settle: false);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('booking-error')), findsOneWidget);
    expect(find.text('Anu Nair'), findsOneWidget);
  });
}

class _RefusingApi extends MockShuttleApi {
  _RefusingApi()
    : super(clock: testClock, failureRate: 0, latency: () => Duration.zero);

  @override
  Future<Booking> createBooking(BookingRequest request) async =>
      throw const ApiUnavailableException();
}

/// Counter sales take 8 of the 10 seats while the pilgrim fills the form.
class _CounterSalesApi extends MockShuttleApi {
  _CounterSalesApi()
    : super(clock: testClock, failureRate: 0, latency: () => Duration.zero);

  var _sold = false;

  @override
  Future<Booking> createBooking(BookingRequest request) async {
    if (!_sold) {
      _sold = true;
      await super.createBooking(
        BookingRequest(
          tripId: request.tripId,
          name: 'Counter',
          phone: '9000000000',
          seats: 8,
        ),
      );
    }
    return super.createBooking(request);
  }
}
