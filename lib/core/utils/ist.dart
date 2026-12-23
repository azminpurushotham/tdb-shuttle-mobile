import 'package:intl/intl.dart';

/// Indian Standard Time helpers. IST is a fixed UTC+05:30 with no daylight
/// saving, so a fixed offset is exact and the device time zone never matters.
abstract final class Ist {
  static const offset = Duration(hours: 5, minutes: 30);

  /// [instant] as IST wall-clock time. The result is a UTC [DateTime] whose
  /// fields (hour, day, …) read as IST; only use it for display and dates.
  static DateTime wallClock(DateTime instant) => instant.toUtc().add(offset);

  /// The IST calendar date of [instant], as a UTC midnight.
  static DateTime dateOf(DateTime instant) {
    final wall = wallClock(instant);
    return DateTime.utc(wall.year, wall.month, wall.day);
  }

  /// The instant at [hour]:[minute] IST on the calendar day of [date].
  static DateTime at(DateTime date, int hour, [int minute = 0]) => DateTime.utc(
    date.year,
    date.month,
    date.day,
    hour,
    minute,
  ).subtract(offset);

  static bool sameDate(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  /// `2026-12-27`, the format used in deep links and storage.
  static String isoDate(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  /// Parses `yyyy-MM-dd`; null when it is not a real date.
  static DateTime? parseIsoDate(String? value) {
    if (value == null) return null;
    final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(value);
    if (match == null) return null;
    final y = int.parse(match[1]!), m = int.parse(match[2]!);
    final d = int.parse(match[3]!);
    final date = DateTime.utc(y, m, d);
    // Rejects 2026-02-31, which DateTime would roll into March.
    if (date.month != m || date.day != d) return null;
    return date;
  }

  /// Departure time, e.g. `6:30 AM` (or the [locale]'s equivalent).
  static String time(DateTime instant, String locale) =>
      DateFormat.jm(locale).format(wallClock(instant));

  /// Calendar date, e.g. `Sun, 27 Dec 2026`.
  static String date(DateTime date, String locale) =>
      DateFormat.yMMMEd(locale).format(date);

  /// Short day label for the date picker, e.g. `Sun 27`.
  static String shortDate(DateTime date, String locale) =>
      DateFormat.MMMEd(locale).format(date);
}
