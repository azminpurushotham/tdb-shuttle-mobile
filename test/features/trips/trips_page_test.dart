import 'dart:async';

import 'package:bookingapp/api/api_exceptions.dart';
import 'package:bookingapp/api/mock_shuttle_api.dart';
import 'package:bookingapp/api/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('asks for a route before showing trips', (tester) async {
    await pumpApp(tester);
    expect(find.text('Choose a route to see buses.'), findsOneWidget);
  });

  testWidgets('shows loading, then trips with times and seats', (tester) async {
    final api = _GatedApi();
    await pumpApp(tester, api: api);
    await chooseRoute(tester, 'Chengannur – Pamba', settle: false);

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    api.gate.complete();
    await tester.pumpAndSettle();

    expect(find.textContaining(RegExp(r'^7:30\sPM$')), findsOneWidget);
    expect(find.textContaining('seats left'), findsWidgets);
  });

  testWidgets('shows a failure with retry', (tester) async {
    final api = _FlakyTripsApi();
    await pumpApp(tester, api: api);
    await chooseRoute(tester, 'Chengannur – Pamba');

    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.text('Try again'));
    await tester.pumpAndSettle();
    expect(find.textContaining(RegExp(r'^7:30\sPM$')), findsOneWidget);
  });

  testWidgets('language and My bookings stay usable when routes fail', (
    tester,
  ) async {
    final api = instantApi()..failureRate = 1;
    await pumpApp(tester, api: api);

    expect(find.text('Something went wrong'), findsOneWidget);
    await tester.tap(find.byKey(const Key('language-button')));
    await tester.pumpAndSettle();
    expect(find.text('എന്റെ ബുക്കിങ്ങുകൾ'), findsOneWidget);

    await tester.tap(find.text('എന്റെ ബുക്കിങ്ങുകൾ'));
    await tester.pumpAndSettle();
    expect(find.text('ബുക്കിങ്ങുകൾ കാണുക'), findsOneWidget);
  });

  testWidgets('shows an empty state for a day without buses', (tester) async {
    await pumpApp(tester, api: _NoTripsApi());
    await chooseRoute(tester, 'Chengannur – Pamba');
    expect(find.text('No buses on this day.'), findsOneWidget);
  });
}

class _GatedApi extends MockShuttleApi {
  _GatedApi()
    : super(clock: testClock, failureRate: 0, latency: () => Duration.zero);

  final gate = Completer<void>();

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    await gate.future;
    return super.getTrips(routeId, date);
  }
}

class _FlakyTripsApi extends MockShuttleApi {
  _FlakyTripsApi()
    : super(clock: testClock, failureRate: 0, latency: () => Duration.zero);

  var _calls = 0;

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    if (_calls++ == 0) throw const ApiUnavailableException();
    return super.getTrips(routeId, date);
  }
}

class _NoTripsApi extends MockShuttleApi {
  _NoTripsApi()
    : super(clock: testClock, failureRate: 0, latency: () => Duration.zero);

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async => [];
}
