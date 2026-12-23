# tdb-shuttle-mobile

Pilgrim shuttle-bus seat booking app for the Travancore Devaswom Board. Buses run
between base camps (Nilakkal, Erumeli, Chengannur, …) and the temple at Pamba; seats are
sold in the app and at counters.

Flutter 3.x stable (built on 3.50), Dart 3, sound null safety, Android first. There is no
real backend: the app talks to a typed in-memory mock API (`lib/api/`) with random
200–1500 ms latency and a 20 % failure rate.

## Run

```bash
flutter pub get
flutter run            # Android emulator or device
```

## Test

```bash
flutter analyze
flutter test
```

Widget and unit tests live under `test/` (`a11y/`, `api/`, `core/`, `features/`, `l10n/`).

## Architecture

- `lib/api/`: `ShuttleApi` interface and `MockShuttleApi` (seeded routes, trips for today + 6
  days in IST, full and departed trips, idempotent bookings, simulated lost responses).
- `lib/core/`: error types and the `guard()` repository boundary, Riverpod providers,
  go_router routes and deep links, local storage, IST helpers, theme, shared widgets, l10n.
- `lib/features/<trips|booking|my_bookings>/`: `data/repositories` and
  `presentation/{pages,providers,widgets}`.
- State: Riverpod 2. Routing: go_router. Storage: shared_preferences. Material comes from
  `package:material_ui` (Flutter 3.50 deprecated `package:flutter/material.dart`).
- Strings: `lib/l10n/app_en.arb` and `app_ml.arb` via `flutter gen-l10n`; times are always IST.

## Deep links

`tdbshuttle://trips?route=<ROUTE>&date=<yyyy-MM-dd>` opens the trip list on that
route and IST date (dates outside today + 6 days are ignored). Routes: `NLK-PMB`,
`PMB-NLK`, `ERU-PMB`, `CGR-PMB`.

Android (app installed, running or not):

```bash
adb shell am start -W -a android.intent.action.VIEW \
  -d "tdbshuttle://trips?route=NLK-PMB\&date=2026-12-27" com.booking.bookingapp
```

The `\&` keeps the device shell from splitting the command at `&`.

## iOS

The iOS project is in `ios/` (bundle id `com.booking.bookingapp`, display name TDB
Shuttle). It needs a Mac with Xcode:

```bash
open -a Simulator
flutter run -d "iPhone 16"     # any simulator from `flutter devices`
xcrun simctl openurl booted "tdbshuttle://trips?route=NLK-PMB&date=2026-12-27"
```

Without a Mac, the **CI** GitHub Actions workflow (`.github/workflows/ci.yml`) compiles
it for the simulator on every PR and push to `main`, next to format, analyze and tests on
Linux. That proves it builds; it does not run it.

## Pull requests

| Problem | PR |
|---|---|
| P1: Trip list and booking form | [#1](https://github.com/azminpurushotham/tdb-shuttle-mobile/pull/1) |
| P2: Deep links and state restoration | [#2](https://github.com/azminpurushotham/tdb-shuttle-mobile/pull/2) |
| P3: Safe submit | [#4](https://github.com/azminpurushotham/tdb-shuttle-mobile/pull/4) |
| P4: My bookings and cancellation | [#3](https://github.com/azminpurushotham/tdb-shuttle-mobile/pull/3) |
| P5: Accessibility and Malayalam | [#5](https://github.com/azminpurushotham/tdb-shuttle-mobile/pull/5) |
| P5 follow-up: unverified cancellations, screen names | [#6](https://github.com/azminpurushotham/tdb-shuttle-mobile/pull/6) |
| iOS support (bonus) | [#7](https://github.com/azminpurushotham/tdb-shuttle-mobile/pull/7) |

P4 was opened (#3) before P3 (#4) because the two were built in parallel. They were merged in
order: P3 first, then P4 after `main` was merged into it.
