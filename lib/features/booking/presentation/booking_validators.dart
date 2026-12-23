import '../../../api/mock_shuttle_api.dart';
import '../../../l10n/app_localizations.dart';

/// Form checks run before anything is sent. Each returns an error message,
/// or null when the value is fine.
abstract final class BookingValidators {
  static final _name = RegExp(r"^[\p{L}\p{M} .'-]{2,60}$", unicode: true);

  static String? name(AppLocalizations l10n, String? value) {
    final name = value?.trim() ?? '';
    if (name.isEmpty) return l10n.nameRequired;
    if (!_name.hasMatch(name)) return l10n.nameInvalid;
    return null;
  }

  /// Ten digits starting 6–9; spaces, dashes and a +91 / 0 prefix allowed.
  static String? phone(AppLocalizations l10n, String? value) =>
      normalisePhone(value) == null ? l10n.phoneInvalid : null;

  static String? seats(AppLocalizations l10n, String? value, int remaining) {
    final seats = int.tryParse(value?.trim() ?? '');
    if (seats == null || seats < 1) return l10n.seatsInvalid;
    if (seats > remaining) return l10n.seatsTooManyLeft(remaining);
    if (seats > MockShuttleApi.maxSeatsPerBooking) {
      return l10n.seatsTooManyPerBooking(MockShuttleApi.maxSeatsPerBooking);
    }
    return null;
  }

  /// The ten-digit number, or null when [value] is not an Indian mobile.
  static String? normalisePhone(String? value) {
    var digits = (value ?? '').replaceAll(RegExp(r'[\s-]'), '');
    if (digits.startsWith('+91')) {
      digits = digits.substring(3);
    } else if (digits.length == 11 && digits.startsWith('0')) {
      digits = digits.substring(1);
    }
    return RegExp(r'^[6-9]\d{9}$').hasMatch(digits) ? digits : null;
  }
}
