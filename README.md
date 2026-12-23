# tdb-shuttle-mobile

Pilgrim shuttle-bus seat booking app for the Travancore Devaswom Board. Buses run
between base camps (Nilakkal, Erumeli, …) and the temple; seats are sold in the app
and at counters.

Flutter 3.x stable, Dart 3, Android first (iOS bonus). There is no real backend: the
app talks to a typed in-memory mock API.

## Run

```bash
flutter pub get
flutter run
```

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
