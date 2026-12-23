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

/// Sends a booking at most once at a time, and makes a retry safe.
///
/// A failure may mean the server never saw the request or that it booked
/// and the answer was lost. So a retry of the same details reuses the
/// first attempt's idempotency key, and the server answers with the
/// booking it already made. Changed details are a new booking: new key.
class BookingController extends AutoDisposeNotifier<BookingState> {
  /// The last unconfirmed request, key included.
  BookingRequest? _pending;

  @override
  BookingState build() => const BookingState();

  Future<void> submit(Trip trip, BookingRequest details) async {
    // Set before the first await, so a second tap in the same frame (before
    // the disabled button rebuilds) is ignored here.
    if (state.submitting || state.booking != null) return;
    state = BookingState(submitting: true, freshTrip: state.freshTrip);

    final pending = _pending;
    final request = pending != null && pending == details
        ? pending
        : details.withKey(ref.read(idempotencyKeyProvider)());
    _pending = request;

    final result = await ref.read(bookingRepositoryProvider).book(request);
    if (result.isRight()) _pending = null;
    state = await result.fold(
      (failure) async => BookingState(
        failure: failure,
        freshTrip: failure.code == ApiException.notEnoughSeats
            ? await _reload(trip) ?? state.freshTrip
            : state.freshTrip,
      ),
      (booking) async => BookingState(booking: booking),
    );
    // Seat counts changed (or someone else took them): reload the lists.
    ref.invalidate(tripsProvider);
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
