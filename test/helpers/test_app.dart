import 'package:bookingapp/api/mock_shuttle_api.dart';
import 'package:bookingapp/api/shuttle_api.dart';
import 'package:bookingapp/app.dart';
import 'package:bookingapp/core/providers/core_providers.dart';
import 'package:bookingapp/core/router/app_router.dart';
import 'package:bookingapp/core/storage/preferences.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 23 Dec 2026, 10:15 IST. Today's trips up to 10:00 have departed.
final testNow = DateTime.utc(2026, 12, 23, 4, 45);

DateTime testClock() => testNow;

/// The seeded mock with no latency and no random failures.
MockShuttleApi instantApi() => MockShuttleApi(
  clock: testClock,
  failureRate: 0,
  latency: () => Duration.zero,
);

/// Starts the app. [saved] seeds local storage as if from an earlier run.
Future<SharedPreferences> pumpApp(
  WidgetTester tester, {
  ShuttleApi? api,
  Map<String, Object> saved = const {},
  List<Override> overrides = const [],
  bool settle = true,
}) async {
  SharedPreferences.setMockInitialValues(saved);
  final preferences = (await tester.runAsync(SharedPreferences.getInstance))!;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(preferences),
        clockProvider.overrideWithValue(testClock),
        shuttleApiProvider.overrideWithValue(api ?? instantApi()),
        ...overrides,
      ],
      child: const ShuttleApp(),
    ),
  );
  if (settle) await tester.pumpAndSettle();
  return preferences;
}

/// The app's router, to open locations as the platform would.
GoRouter routerOf(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(ShuttleApp)))
        .read(routerProvider);

/// Picks [routeName] in the route dropdown. With [settle] false it only
/// lets the menu close, for tests that hold the trips request open.
Future<void> chooseRoute(
  WidgetTester tester,
  String routeName, {
  bool settle = true,
}) async {
  await tester.tap(find.byKey(const Key('route-picker')));
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 500));
  }
  await tester.tap(find.text(routeName).last);
  if (settle) {
    await tester.pumpAndSettle();
  } else {
    await tester.pump(const Duration(milliseconds: 500));
  }
}
