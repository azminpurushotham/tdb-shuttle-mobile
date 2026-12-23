import 'package:bookingapp/api/mock_shuttle_api.dart';
import 'package:bookingapp/api/shuttle_api.dart';
import 'package:bookingapp/app.dart';
import 'package:bookingapp/core/providers/core_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// 23 Dec 2026, 10:15 IST. Today's trips up to 10:00 have departed.
final testNow = DateTime.utc(2026, 12, 23, 4, 45);

DateTime testClock() => testNow;

/// The seeded mock with no latency and no random failures.
MockShuttleApi instantApi() => MockShuttleApi(
  clock: testClock,
  failureRate: 0,
  latency: () => Duration.zero,
);

Future<void> pumpApp(
  WidgetTester tester, {
  ShuttleApi? api,
  List<Override> overrides = const [],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        clockProvider.overrideWithValue(testClock),
        shuttleApiProvider.overrideWithValue(api ?? instantApi()),
        ...overrides,
      ],
      child: const ShuttleApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Picks [routeName] in the route dropdown.
Future<void> chooseRoute(WidgetTester tester, String routeName) async {
  await tester.tap(find.byKey(const Key('route-picker')));
  await tester.pumpAndSettle();
  await tester.tap(find.text(routeName).last);
  await tester.pumpAndSettle();
}
