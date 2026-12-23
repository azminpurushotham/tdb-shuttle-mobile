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

class BookingController extends AutoDisposeNotifier<BookingState> {
  @override
  BookingState build() => const BookingState();

  Future<void> submit(Trip trip, BookingRequest request) async {
    state = BookingState(submitting: true, freshTrip: state.freshTrip);
    final result = await ref.read(bookingRepositoryProvider).book(request);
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
