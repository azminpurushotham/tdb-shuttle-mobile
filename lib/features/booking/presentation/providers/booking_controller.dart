import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../api/api_exceptions.dart';
import '../../../../api/models.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/utils/ist.dart';
import '../../../trips/presentation/providers/trips_providers.dart';

class BookingState {
  const BookingState({
    this.submitting = false,
    this.booking,
    this.failure,
    this.freshTrip,
  });

  final bool submitting;
  final Booking? booking;
  final Failure? failure;

  /// The trip reloaded after the server said seats ran out (counters sell
  /// seats too), so the form checks against the real count.
  final Trip? freshTrip;
}

/// Makes idempotency keys: 128 random bits as hex.
final idempotencyKeyProvider = Provider<String Function()>((ref) {
  final random = Random.secure();
  return () =>
      [for (var i = 0; i < 16; i++) random.nextInt(256).toRadixString(16)]
          .map((byte) => byte.padLeft(2, '0'))
          .join();
});

/// Idempotency keys of bookings sent but not confirmed, by their details.
///
/// App-wide rather than per page: a pilgrim who leaves the form after a
/// lost response and books the same details again must reuse the key.
/// Kept in memory only, so it does not survive the app being killed.
final unconfirmedBookingKeysProvider = Provider<Map<BookingRequest, String>>(
  (ref) => {},
);

/// Sends a booking at most once at a time, and makes a retry safe.
///
/// A failure may mean the server never saw the request or that it booked
/// and the answer was lost. So a retry of the same details reuses the
/// first attempt's idempotency key, and the server answers with the
/// booking it already made. Changed details are a new booking: new key.
class BookingController extends AutoDisposeNotifier<BookingState> {
  var _disposed = false;

  @override
  BookingState build() {
    ref.onDispose(() => _disposed = true);
    return const BookingState();
  }

  Future<void> submit(Trip trip, BookingRequest details) async {
    // Set before the first await, so a second tap in the same frame (before
    // the disabled button rebuilds) is ignored here.
    if (state.submitting || state.booking != null) return;
    state = BookingState(submitting: true, freshTrip: state.freshTrip);

    // BookingRequest equality ignores the key, so this finds an earlier
    // unconfirmed attempt with the same details.
    final unconfirmed = ref.read(unconfirmedBookingKeysProvider);
    final key = unconfirmed.putIfAbsent(
      details,
      () => ref.read(idempotencyKeyProvider)(),
    );
    final request = details.withKey(key);

    final repository = ref.read(bookingRepositoryProvider);
    final result = await repository.book(request);
    if (result.isRight()) unconfirmed.remove(details);
    // Seat counts changed (or someone else took them): reload the lists.
    ref.invalidate(tripsProvider);
    // The pilgrim left the page meanwhile; the key is kept for next time.
    if (_disposed) return;
    final next = await result.fold(
      (failure) async => BookingState(
        failure: failure,
        freshTrip: failure.code == ApiException.notEnoughSeats
            ? await _reload(trip) ?? state.freshTrip
            : state.freshTrip,
      ),
      (booking) async => BookingState(booking: booking),
    );
    if (!_disposed) state = next;
  }

  Future<Trip?> _reload(Trip trip) async {
    final result = await ref
        .read(tripsRepositoryProvider)
        .trips(trip.route.id, Ist.dateOf(trip.departure));
    return result.fold(
      (_) => null,
      (trips) => trips.where((fresh) => fresh.id == trip.id).firstOrNull,
    );
  }
}

final bookingControllerProvider =
    NotifierProvider.autoDispose<BookingController, BookingState>(
      BookingController.new,
    );
