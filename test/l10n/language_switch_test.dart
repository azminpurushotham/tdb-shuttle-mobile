import 'package:bookingapp/core/storage/preferences.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/test_app.dart';

void main() {
  testWidgets('switch changes labels, buttons and dates, and is remembered', (
    tester,
  ) async {
    final saved = await pumpApp(tester);
    expect(find.text('Travel date'), findsOneWidget);
    expect(find.text('My bookings'), findsOneWidget);

    await tester.tap(find.byKey(const Key('language-button')));
    await tester.pumpAndSettle();

    // Labels and buttons.
    expect(find.text('യാത്രാ തീയതി'), findsOneWidget);
    expect(find.text('എന്റെ ബുക്കിങ്ങുകൾ'), findsOneWidget);
    expect(find.text('ഇന്ന്'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(saved.getString(PrefKeys.locale), 'ml');

    // Dates: the chip for Fri 25 Dec uses Malayalam month and day names.
    final chip = find.byKey(const Key('date-2026-12-25'));
    final label = tester
        .widgetList<Text>(
          find.descendant(of: chip, matching: find.byType(Text)),
        )
        .first
        .data!;
    expect(label, contains('ഡിസം'));
    expect(label, isNot(contains('Dec')));

    // A fresh start on the same storage keeps Malayalam.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, saved: {PrefKeys.locale: 'ml'});
    expect(find.text('യാത്രാ തീയതി'), findsOneWidget);

    // And switching back works.
    await tester.tap(find.byKey(const Key('language-button')));
    await tester.pumpAndSettle();
    expect(find.text('Travel date'), findsOneWidget);
  });

  testWidgets('Malayalam booking form: labels, IST time, no clipping at 200%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpApp(tester, saved: {PrefKeys.locale: 'ml'});
    await chooseRoute(tester, 'Nilakkal – Pamba');
    await tester.tap(find.byKey(const Key('date-2026-12-24')));
    await tester.pumpAndSettle();
    final tile = find.byKey(const ValueKey('trip-NLK-PMB-2026-12-24-0600'));
    await tester.scrollUntilVisible(tile, 200);
    await tester.ensureVisible(tile);
    await tester.pumpAndSettle();
    await tester.tap(tile);
    await tester.pumpAndSettle();

    expect(find.text('തീർഥാടകന്റെ പേര്'), findsWidgets);
    // Malayalam date with the IST departure (CLDR keeps AM/PM for ml).
    expect(
      find.textContaining(RegExp(r'ഡിസം 24, വ്യാഴം · 6:00\sAM')),
      findsOneWidget,
    );
    expect(tester.takeException(), isNull);
  });
}
