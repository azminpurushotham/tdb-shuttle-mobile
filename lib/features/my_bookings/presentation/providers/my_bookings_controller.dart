import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../api/api_exceptions.dart';
import '../../../../api/models.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/l10n/failure_messages.dart';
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
      final repository = ref.read(myBookingsRepositoryProvider);
      final result = await repository.cancel(id);
      final failure = result.fold<Failure?>((failure) => failure, (_) => null);
      final Booking? settled = switch (failure) {
        null => result.getOrElse(() => original),
        // The server says it is already cancelled: it is.
        ServerFailure(code: ApiException.alreadyCancelled) =>
          await _serverCopy(id) ??
              original.copyWith(status: BookingStatus.cancelled),
        // No answer: the cancel may have happened. Ask the server.
        NetworkFailure() => await _serverCopy(id),
        ServerFailure() => original,
      };

      if (settled != null && settled.status == BookingStatus.cancelled) {
        _replace(BookingRow(settled));
        ref.invalidate(tripsProvider);
        return null;
      }
      // Still confirmed, or we could not find out: never show it as
      // cancelled. An unknown outcome says so and asks for a refresh.
      final shown = failure is NetworkFailure && settled == null
          ? const NetworkFailure(cancelOutcomeUnknown)
          : failure ?? const NetworkFailure();
      _replace(BookingRow(settled ?? original, failure: shown));
      return shown;
    } finally {
      link.close();
    }
  }

  /// The booking as the server has it now, or null when it cannot say.
  Future<Booking?> _serverCopy(String id) async {
    final result = await ref.read(myBookingsRepositoryProvider).bookings(arg);
    return result.fold(
      (_) => null,
      (bookings) => bookings.where((b) => b.id == id).firstOrNull,
    );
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
