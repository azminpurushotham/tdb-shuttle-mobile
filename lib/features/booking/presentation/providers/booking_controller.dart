import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../api/models.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../trips/presentation/providers/trips_providers.dart';

class BookingState {
  const BookingState({this.submitting = false, this.booking, this.failure});

  final bool submitting;
  final Booking? booking;
  final Failure? failure;
}

class BookingController extends AutoDisposeNotifier<BookingState> {
  @override
  BookingState build() => const BookingState();

  Future<void> submit(BookingRequest request) async {
    state = const BookingState(submitting: true);
    final result = await ref.read(bookingRepositoryProvider).book(request);
    state = result.fold(
      (failure) => BookingState(failure: failure),
      (booking) => BookingState(booking: booking),
    );
    // Seat counts changed (or someone else took them): reload the lists.
    ref.invalidate(tripsProvider);
  }
}

final bookingControllerProvider =
    NotifierProvider.autoDispose<BookingController, BookingState>(
      BookingController.new,
    );
