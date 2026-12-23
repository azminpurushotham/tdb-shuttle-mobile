import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../api/models.dart';
import '../../features/booking/presentation/pages/booking_page.dart';
import '../../features/my_bookings/presentation/pages/my_bookings_page.dart';
import '../../features/trips/presentation/pages/trips_page.dart';
import 'deep_links.dart';

abstract final class AppRoutes {
  static const trips = '/trips';
  static const bookings = '/bookings';
  static const book = '/trips/book';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.trips,
    redirect: (_, state) => DeepLinks.normalise(state.uri),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => AppRoutes.trips),
      GoRoute(
        path: AppRoutes.bookings,
        builder: (_, state) => MyBookingsPage(phone: state.extra as String?),
      ),
      GoRoute(
        path: AppRoutes.trips,
        builder: (_, state) => TripsPage(link: DeepLinks.read(state.uri)),
        routes: [
          GoRoute(
            path: 'book',
            // The trip is handed over in memory; without it (e.g. a cold
            // start on this location) go back to the list.
            redirect: (_, state) =>
                state.extra is Trip ? null : AppRoutes.trips,
            builder: (_, state) => BookingPage(trip: state.extra! as Trip),
          ),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
