import 'package:bookingapp/api/mock_shuttle_api.dart';
import 'package:bookingapp/api/models.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../features/booking/booking_flow_test.dart'
    show fillForm, openTomorrowsSixAm;
import '../helpers/test_app.dart';

/// Every guideline the booking screens must meet.
Future<void> expectAccessible(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

void main() {
  testWidgets('screen-reader booking flow', (tester) async {
    final semantics = tester.ensureSemantics();
    await pumpApp(tester);

    // The route picker and the date chips say what they are.
    expect(find.bySemanticsLabel(RegExp('Route')), findsWidgets);
    expect(find.bySemanticsLabel('Today, Wed, Dec 23, 2026'), findsOneWidget);
    await expectAccessible(tester);

    await openTomorrowsSixAm(tester);
    await expectAccessible(tester);
    // The in-page heading names the screen, as an app bar title would.
    expect(
      tester.getSemantics(find.text('Book seats')),
      isSemantics(isHeader: true, namesRoute: true, label: 'Book seats'),
    );

    // Every form field is a labelled text field.
    for (final label in ['Pilgrim name', 'Mobile number', 'Number of seats']) {
      final field = find.bySemanticsLabel(RegExp(label));
      expect(field, findsOneWidget, reason: label);
      expect(
        tester.getSemantics(field),
        isSemantics(isTextField: true, label: label),
        reason: label,
      );
    }
    expect(
      tester.getSemantics(find.byKey(const Key('book-button'))),
      isSemantics(isButton: true, label: 'Book', hasTapAction: true),
    );

    await fillForm(tester, seats: '3');
    await tapBook(tester, settle: false);
    await tester.pumpAndSettle();

    // Read out without the pilgrim having to find it.
    final announced = tester.takeAnnouncements();
    expect(
      announced.map((a) => a.message),
      contains('Booking confirmed. Booking BK-00001, 3 seats.'),
    );
    // Focus moved from the vanished form to the result heading.
    final focused = FocusManager.instance.primaryFocus!.context!;
    expect(
      focused.widget,
      isA<Focus>().having(
        (f) => f.key,
        'key',
        const Key('confirmation-heading'),
      ),
    );
    expect(
      tester.getSemantics(find.text('Booking confirmed')),
      isSemantics(
        isHeader: true,
        isFocused: true,
        isFocusable: true,
        hasFocusAction: true,
        label: 'Booking confirmed',
      ),
    );
    await expectAccessible(tester);
    semantics.dispose();
  });

  testWidgets('a failed booking is announced at once', (tester) async {
    final semantics = tester.ensureSemantics();
    final api = instantApi();
    await pumpApp(tester, api: api);
    await openTomorrowsSixAm(tester);
    await fillForm(tester, seats: '3');
    api.failNext(FailurePoint.beforeServer);

    await tapBook(tester, settle: false);
    await tester.pumpAndSettle();

    final announced = tester.takeAnnouncements();
    expect(announced, hasLength(1));
    expect(announced.single.message, contains('Could not reach'));
    expect(announced.single.assertiveness, Assertiveness.assertive);
    // Exactly one channel reads the error: no live region repeats it.
    expect(
      tester.getSemantics(find.byKey(const Key('booking-error'))),
      isSemantics(isLiveRegion: false),
    );
    semantics.dispose();
  });

  testWidgets('my bookings meets the guidelines and announces cancels', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final api = instantApi();
    await tester.runAsync(
      () => api.createBooking(
        const BookingRequest(
          tripId: 'NLK-PMB-2026-12-24-0600',
          name: 'Anu',
          phone: '9876543210',
          seats: 3,
        ),
      ),
    );
    await pumpApp(tester, api: api);
    await tester.tap(find.text('My bookings'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '9876543210');
    await tester.tap(find.text('Show bookings'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel(RegExp('Mobile number')), findsOneWidget);
    await expectAccessible(tester);

    await tester.tap(find.text('Cancel booking'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Cancel booking'));
    await tester.pumpAndSettle();
    expect(
      tester.takeAnnouncements().map((a) => a.message),
      contains('Booking BK-00001 cancelled.'),
    );
    semantics.dispose();
  });

  group('largest system font', () {
    setUp(() {
      final view =
          TestWidgetsFlutterBinding.instance.platformDispatcher.views.first;
      // A small 360 × 640 dp phone at Android's largest font size.
      view.physicalSize = const Size(1080, 1920);
      view.devicePixelRatio = 3;
      TestWidgetsFlutterBinding
              .instance
              .platformDispatcher
              .textScaleFactorTestValue =
          2;
    });
    tearDown(() {
      final binding = TestWidgetsFlutterBinding.instance;
      binding.platformDispatcher.views.first.resetPhysicalSize();
      binding.platformDispatcher.views.first.resetDevicePixelRatio();
      binding.platformDispatcher.clearTextScaleFactorTestValue();
    });

    testWidgets('booking flow lays out without clipping', (tester) async {
      await pumpApp(tester);
      await openTomorrowsSixAm(tester);
      await fillForm(tester, seats: '3');
      // Below the fold at this size: scroll to it, as a pilgrim would.
      await tester.ensureVisible(find.byKey(const Key('book-button')));
      await tester.pumpAndSettle();
      await tapBook(tester, settle: false);
      await tester.pumpAndSettle();
      expect(find.text('Booking confirmed'), findsOneWidget);
      // Overflow would have been reported as a test failure already.
      expect(tester.takeException(), isNull);
    });

    testWidgets('my bookings lays out without clipping', (tester) async {
      final api = instantApi();
      await tester.runAsync(
        () => api.createBooking(
          const BookingRequest(
            tripId: 'NLK-PMB-2026-12-24-0600',
            name: 'Anu',
            phone: '9876543210',
            seats: 3,
          ),
        ),
      );
      await pumpApp(tester, api: api);
      await tester.tap(find.text('My bookings'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), '9876543210');
      await tester.tap(find.text('Show bookings'));
      await tester.pumpAndSettle();
      expect(find.text('Confirmed'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
