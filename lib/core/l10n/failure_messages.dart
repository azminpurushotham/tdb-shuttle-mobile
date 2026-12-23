import '../../api/api_exceptions.dart';
import '../../l10n/app_localizations.dart';
import '../error/failures.dart';

/// The message a pilgrim sees for [failure].
String failureMessage(AppLocalizations l10n, Failure failure) {
  return switch (failure) {
    NetworkFailure() => l10n.networkError,
    ServerFailure(code: ApiException.tripDeparted) => l10n.errorTripDeparted,
    ServerFailure(code: ApiException.notEnoughSeats) =>
      l10n.errorNotEnoughSeats,
    ServerFailure(code: ApiException.tripNotFound) => l10n.errorTripNotFound,
    ServerFailure() => l10n.errorInvalidRequest,
  };
}
