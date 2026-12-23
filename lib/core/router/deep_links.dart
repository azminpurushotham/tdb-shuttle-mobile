import '../utils/ist.dart';

/// Route and date asked for by `tdbshuttle://trips?route=NLK-PMB&date=2026-12-27`.
typedef TripLink = ({String? routeId, DateTime? date});

abstract final class DeepLinks {
  static const scheme = 'tdbshuttle';

  /// Rewrites what the platform hands over into an app location.
  ///
  /// Android may deliver the full URI (`tdbshuttle://trips?…`, where `trips`
  /// is the host) or only its path and query (`/?…`, `/trips?…`). All become
  /// `/trips?…`. Returns null when [uri] needs no rewrite.
  static String? normalise(Uri uri) {
    final fromScheme = uri.scheme == scheme && uri.host == 'trips';
    final atRoot =
        uri.scheme != scheme && (uri.path.isEmpty || uri.path == '/');
    if (!fromScheme && !atRoot) return null;
    return Uri(
      path: '/trips',
      queryParameters: uri.queryParameters.isEmpty ? null : uri.queryParameters,
    ).toString();
  }

  /// The selection in a `/trips` location, or null when it carries none.
  /// A malformed route code or date is dropped, not guessed at.
  static TripLink? read(Uri uri) {
    final route = uri.queryParameters['route']?.trim().toUpperCase();
    final date = Ist.parseIsoDate(uri.queryParameters['date']);
    final routeId =
        route != null && RegExp(r'^[A-Z]{3}-[A-Z]{3}$').hasMatch(route)
        ? route
        : null;
    if (routeId == null && date == null) return null;
    return (routeId: routeId, date: date);
  }
}
