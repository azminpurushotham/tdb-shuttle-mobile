import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../api/mock_shuttle_api.dart';
import '../../api/shuttle_api.dart';
import '../../features/booking/data/repositories/booking_repository.dart';
import '../../features/my_bookings/data/repositories/my_bookings_repository.dart';
import '../../features/trips/data/repositories/trips_repository.dart';

/// Current time. Overridden in tests so "departed" is deterministic.
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final shuttleApiProvider = Provider<ShuttleApi>((ref) {
  return MockShuttleApi(clock: ref.watch(clockProvider));
});

final tripsRepositoryProvider = Provider<TripsRepository>((ref) {
  return TripsRepository(ref.watch(shuttleApiProvider));
});

final bookingRepositoryProvider = Provider<BookingRepository>((ref) {
  return BookingRepository(ref.watch(shuttleApiProvider));
});

final myBookingsRepositoryProvider = Provider<MyBookingsRepository>((ref) {
  return MyBookingsRepository(ref.watch(shuttleApiProvider));
});
