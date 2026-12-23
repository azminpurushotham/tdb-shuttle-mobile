import '../../api/api_exceptions.dart';
import '../../l10n/app_localizations.dart';
import '../error/failures.dart';

/// [NetworkFailure.message] when a cancel got no answer and a re-check
/// failed too, so nobody knows whether it went through.
const cancelOutcomeUnknown = 'cancel_outcome_unknown';

/// The message a pilgrim sees for [failure].
String failureMessage(AppLocalizations l10n, Failure failure) {
  return switch (failure) {
    NetworkFailure(message: cancelOutcomeUnknown) =>
      l10n.errorCancelOutcomeUnknown,
    NetworkFailure() => l10n.networkError,
    ServerFailure(code: ApiException.tripDeparted) => l10n.errorTripDeparted,
    ServerFailure(code: ApiException.notEnoughSeats) =>
      l10n.errorNotEnoughSeats,
    ServerFailure(code: ApiException.tripNotFound) => l10n.errorTripNotFound,
    ServerFailure(code: ApiException.alreadyCancelled) =>
      l10n.errorAlreadyCancelled,
    ServerFailure(code: ApiException.bookingNotFound) =>
      l10n.errorBookingNotFound,
    ServerFailure() => l10n.errorInvalidRequest,
  };
}
