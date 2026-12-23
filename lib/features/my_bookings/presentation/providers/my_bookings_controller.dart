import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../api/api_exceptions.dart';
import '../../../../api/models.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/l10n/failure_messages.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../trips/presentation/providers/trips_providers.dart';

class BookingRow {
  const BookingRow(
    this.booking, {
    this.pending = false,
    this.failure,
    this.unverified = false,
  });

  final Booking booking;
  final bool pending;
  final Failure? failure;

  /// A cancel got no answer and the re-check failed: the status shown may
  /// be wrong until the list is refreshed.
  final bool unverified;
}

/// What a cancel attempt ended as. Each one is told apart so the app
/// never says "cancelled" for anything but a confirmed cancellation.
sealed class CancelOutcome {
  const CancelOutcome();
}

/// The server confirmed the booking is cancelled.
class Cancelled extends CancelOutcome {
  const Cancelled();
}

/// Nothing was sent (already in flight, already cancelled, or gone).
class CancelSkipped extends CancelOutcome {
  const CancelSkipped();
}

/// The booking is still confirmed, for [failure]'s reason.
class CancelRefused extends CancelOutcome {
  const CancelRefused(this.failure);

  final Failure failure;
}

/// A check found the booking still confirmed on the server.
class StillConfirmed extends CancelOutcome {
  const StillConfirmed(this.booking);

  final Booking booking;
}

/// No answer and no way to check: the outcome is not known.
class CancelUnknown extends CancelOutcome {
  const CancelUnknown();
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

  Future<CancelOutcome> cancel(String id) async {
    final row = state.valueOrNull?.where((r) => r.booking.id == id).firstOrNull;
    if (row == null ||
        row.pending ||
        row.booking.status == BookingStatus.cancelled) {
      return const CancelSkipped();
    }
    var original = row.booking;
    // The status on screen is a guess after an unanswered cancel: ask the
    // server first, never act on (or overwrite) the guess.
    if (row.unverified) {
      final checked = await verify(id);
      if (checked is! StillConfirmed) return checked;
      original = checked.booking;
    }
    // The bus may have left while the confirmation dialog was open.
    if (original.trip.hasDeparted(ref.read(clockProvider)())) {
      const failure = ServerFailure(
        'Trip departed',
        code: ApiException.tripDeparted,
      );
      _replace(BookingRow(original, failure: failure));
      return const CancelRefused(failure);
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
        return const Cancelled();
      }
      if (settled == null) {
        // Never claim either outcome: mark the row unverified.
        _replace(
          BookingRow(
            original,
            unverified: true,
            failure: const NetworkFailure(cancelOutcomeUnknown),
          ),
        );
        return const CancelUnknown();
      }
      final refusal = failure ?? const NetworkFailure();
      _replace(BookingRow(settled, failure: refusal));
      return CancelRefused(refusal);
    } finally {
      link.close();
    }
  }

  /// Re-reads [id] from the server and shows what it says, clearing an
  /// unverified status. Without an answer the row stays unverified.
  Future<CancelOutcome> verify(String id) async {
    final row = _row(id);
    if (row == null || row.pending) return const CancelSkipped();
    // Pending blocks Show bookings and back while the check runs, so the
    // list it writes into cannot be swapped out from under it.
    final link = ref.keepAlive();
    try {
      _replace(
        BookingRow(row.booking, unverified: row.unverified, pending: true),
      );
      final server = await _serverCopy(id);
      if (server == null) {
        _replace(
          BookingRow(
            row.booking,
            unverified: true,
            failure: const NetworkFailure(cancelOutcomeUnknown),
          ),
        );
        return const CancelUnknown();
      }
      _replace(BookingRow(server));
      if (server.status == BookingStatus.cancelled) {
        ref.invalidate(tripsProvider);
        return const Cancelled();
      }
      return StillConfirmed(server);
    } finally {
      link.close();
    }
  }

  BookingRow? _row(String id) =>
      state.valueOrNull?.where((row) => row.booking.id == id).firstOrNull;

  /// The booking as the server has it now, or null when it cannot say.
  Future<Booking?> _serverCopy(String id) async {
    final result = await ref.read(myBookingsRepositoryProvider).bookings(arg);
    return result.fold(
      (_) => null,
      (bookings) => bookings.where((b) => b.id == id).firstOrNull,
    );
  }

  // Other rows may have changed while this cancellation was pending.
  /// Swaps in [updated]. Does nothing if the list was reloaded or no
  /// longer has that booking: the fresh list already shows the truth.
  void _replace(BookingRow updated) {
    final rows = state.valueOrNull;
    if (rows == null || !rows.any((r) => r.booking.id == updated.booking.id)) {
      return;
    }
    state = AsyncData([
      for (final row in rows)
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
