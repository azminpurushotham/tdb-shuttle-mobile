import 'dart:async';

import 'package:bookingapp/api/mock_shuttle_api.dart';
import 'package:bookingapp/api/models.dart';
import 'package:bookingapp/core/storage/preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/test_app.dart';

bool chipSelected(WidgetTester tester, String isoDate) =>
    tester.widget<ChoiceChip>(find.byKey(Key('date-$isoDate'))).selected;

Finder trip(String id) => find.byKey(ValueKey('trip-$id'));

void main() {
  testWidgets('deep link shows that route and date', (tester) async {
    await pumpApp(tester);

    routerOf(tester).go('tdbshuttle://trips?route=NLK-PMB&date=2026-12-27');
    await tester.pumpAndSettle();

    expect(find.text('Nilakkal – Pamba'), findsOneWidget);
    expect(chipSelected(tester, '2026-12-27'), isTrue);
    expect(trip('NLK-PMB-2026-12-27-0000'), findsOneWidget);
    expect(routerOf(tester).state.uri.toString(), '/trips');
  });

  testWidgets('deep link with a date outside the window keeps the date', (
    tester,
  ) async {
    await pumpApp(tester);
    routerOf(tester).go('/trips?route=CGR-PMB&date=2027-03-01');
    await tester.pumpAndSettle();

    expect(find.text('Chengannur – Pamba'), findsOneWidget);
    expect(chipSelected(tester, '2026-12-23'), isTrue);
  });

  testWidgets('route and date survive closing and reopening', (tester) async {
    final saved = await pumpApp(tester);
    await chooseRoute(tester, 'Chengannur – Pamba');
    await tester.tap(find.byKey(const Key('date-2026-12-25')));
    await tester.pumpAndSettle();
    expect(saved.getString(PrefKeys.routeId), 'CGR-PMB');
    expect(saved.getString(PrefKeys.date), '2026-12-25');

    // A fresh app on the same storage.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(
      tester,
      saved: {PrefKeys.routeId: 'CGR-PMB', PrefKeys.date: '2026-12-25'},
    );
    expect(find.text('Chengannur – Pamba'), findsOneWidget);
    expect(chipSelected(tester, '2026-12-25'), isTrue);
    expect(trip('CGR-PMB-2026-12-25-0430'), findsOneWidget);
  });

  testWidgets('a saved date that has passed falls back to today', (
    tester,
  ) async {
    await pumpApp(
      tester,
      saved: {PrefKeys.routeId: 'CGR-PMB', PrefKeys.date: '2026-12-20'},
    );
    expect(chipSelected(tester, '2026-12-23'), isTrue);
  });

  testWidgets('system back returns to the previous selection', (tester) async {
    await pumpApp(tester);
    await chooseRoute(tester, 'Chengannur – Pamba');
    await tester.tap(find.byKey(const Key('date-2026-12-24')));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(chipSelected(tester, '2026-12-23'), isTrue);
    expect(find.text('Chengannur – Pamba'), findsOneWidget);

    // Nothing left to undo: the empty first-launch state is not restored.
    expect(await tester.binding.handlePopRoute(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Chengannur – Pamba'), findsOneWidget);
  });

  testWidgets('back from booking returns to the same selection', (
    tester,
  ) async {
    await pumpApp(tester);
    await chooseRoute(tester, 'Chengannur – Pamba');
    await tester.tap(find.byKey(const Key('date-2026-12-24')));
    await tester.pumpAndSettle();
    await tester.tap(trip('CGR-PMB-2026-12-24-0430'));
    await tester.pumpAndSettle();
    expect(find.text('Book seats'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(chipSelected(tester, '2026-12-24'), isTrue);
    expect(trip('CGR-PMB-2026-12-24-0430'), findsOneWidget);
  });

  testWidgets('a slow earlier response never replaces the current one', (
    tester,
  ) async {
    final api = _HeldTripsApi();
    await pumpApp(tester, api: api);

    await chooseRoute(tester, 'Erumeli – Pamba', settle: false);
    await chooseRoute(tester, 'Chengannur – Pamba', settle: false);

    // Newer request answers first, then the older one arrives late.
    api.release('CGR-PMB');
    await tester.pump();
    api.release('ERU-PMB');
    await tester.pumpAndSettle();

    expect(find.text('Chengannur – Pamba'), findsOneWidget);
    expect(trip('CGR-PMB-2026-12-23-1930'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('trip-ERU-PMB-2026-12-23-2015')),
      findsNothing,
    );
    expect(api.answered, ['CGR-PMB', 'ERU-PMB']);
  });
}

/// Holds each getTrips call until the test releases its route.
class _HeldTripsApi extends MockShuttleApi {
  _HeldTripsApi()
    : super(clock: testClock, failureRate: 0, latency: () => Duration.zero);

  final _gates = <String, Completer<void>>{};
  final answered = <String>[];

  void release(String routeId) => _gates[routeId]!.complete();

  @override
  Future<List<Trip>> getTrips(String routeId, DateTime date) async {
    await (_gates[routeId] = Completer<void>()).future;
    answered.add(routeId);
    return super.getTrips(routeId, date);
  }
}
