import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../api/models.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../trips/presentation/providers/trips_providers.dart';

class BookingRow {
  const BookingRow(this.booking, {this.pending = false, this.failure});

  final Booking booking;
  final bool pending;
  final Failure? failure;
}

class MyBookingsController
    extends AutoDisposeFamilyAsyncNotifier<List<BookingRow>, String> {
  @override
  Future<List<BookingRow>> build(String phone) async {
    final result = await ref
        .watch(myBookingsRepositoryProvider)
        .bookings(phone);
    return result.fold(
      (failure) => throw failure,
      (bookings) => bookings.map(BookingRow.new).toList(),
    );
  }

  Future<Failure?> cancel(String id) async {
    final row = state.valueOrNull?.where((r) => r.booking.id == id).firstOrNull;
    if (row == null || row.pending) return null;
    final original = row.booking;
    if (original.status == BookingStatus.cancelled ||
        original.trip.hasDeparted(ref.read(clockProvider)())) {
      return null;
    }

    final link = ref.keepAlive();
    try {
      _replace(
        BookingRow(
          original.copyWith(status: BookingStatus.cancelled),
          pending: true,
        ),
      );
      final result = await ref.read(myBookingsRepositoryProvider).cancel(id);
      return result.fold<Failure?>(
        (failure) {
          _replace(BookingRow(original, failure: failure));
          return failure;
        },
        (booking) {
          _replace(BookingRow(booking));
          ref.invalidate(tripsProvider);
          return null;
        },
      );
    } finally {
      link.close();
    }
  }

  // Other rows may have changed while this cancellation was pending.
  void _replace(BookingRow updated) {
    state = AsyncData([
      for (final row in state.requireValue)
        if (row.booking.id == updated.booking.id) updated else row,
    ]);
  }
}

final myBookingsProvider = AsyncNotifierProvider.autoDispose
    .family<MyBookingsController, List<BookingRow>, String>(
      MyBookingsController.new,
    );

/// Remove the action even if the list stays open through departure.
final departedProvider = Provider.autoDispose.family<bool, DateTime>((
  ref,
  departure,
) {
  final remaining = departure.difference(ref.watch(clockProvider)());
  if (remaining <= Duration.zero) return true;
  final timer = Timer(remaining, ref.invalidateSelf);
  ref.onDispose(timer.cancel);
  return false;
});
