// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TDB Shuttle';

  @override
  String get routeLabel => 'Route';

  @override
  String get routeHint => 'Choose a route';

  @override
  String get dateLabel => 'Travel date';

  @override
  String get today => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get chooseRoutePrompt => 'Choose a route to see buses.';

  @override
  String get noTrips => 'No buses on this day.';

  @override
  String get noTripsHint => 'Try another date.';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get networkError =>
      'Could not reach the booking service. Check your connection and try again.';

  @override
  String get retry => 'Try again';

  @override
  String seatsLeft(int count, int capacity) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count of $capacity seats left',
      one: '1 of $capacity seats left',
    );
    return '$_temp0';
  }

  @override
  String get tripFull => 'Full';

  @override
  String get tripDeparted => 'Departed';

  @override
  String get bookTitle => 'Book seats';

  @override
  String get nameLabel => 'Pilgrim name';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get seatsLabel => 'Number of seats';

  @override
  String get bookButton => 'Book';

  @override
  String get nameRequired => 'Enter the pilgrim\'s name.';

  @override
  String get nameInvalid =>
      'Enter a name with at least 2 letters and up to 60 characters.';

  @override
  String get phoneInvalid => 'Enter a 10-digit Indian mobile number.';

  @override
  String get seatsInvalid => 'Enter 1 or more seats without leading zeros.';

  @override
  String seatsTooManyLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Only $count seats left.',
      one: 'Only 1 seat left.',
    );
    return '$_temp0';
  }

  @override
  String seatsTooManyPerBooking(int max) {
    return 'At most $max seats per booking.';
  }

  @override
  String get bookingConfirmed => 'Booking confirmed';

  @override
  String bookingSummary(String id, int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: 'Booking $id · $seats seats',
      one: 'Booking $id · 1 seat',
    );
    return '$_temp0';
  }

  @override
  String get myBookings => 'My bookings';

  @override
  String get showBookings => 'Show bookings';

  @override
  String get noBookings => 'No bookings for this number.';

  @override
  String get confirmed => 'Confirmed';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get keepBooking => 'Keep booking';

  @override
  String cancelPrompt(String id) {
    return 'Cancel booking $id and release the seats?';
  }

  @override
  String get cancelPending => 'Waiting for confirmation…';

  @override
  String cancelFailed(String reason) {
    return 'Cancellation failed. $reason';
  }

  @override
  String get cannotCancelDeparted =>
      'This bus has departed. The booking cannot be cancelled.';

  @override
  String get errorAlreadyCancelled =>
      'This booking was already cancelled. Refresh your bookings.';

  @override
  String get errorBookingNotFound =>
      'Booking not found. Refresh your bookings.';

  @override
  String get errorCancelOutcomeUnknown =>
      'We could not confirm whether the booking was cancelled. Tap Show bookings to check.';

  @override
  String get done => 'Done';

  @override
  String get bookingFailed => 'Booking failed';

  @override
  String get errorTripDeparted => 'This bus has already departed.';

  @override
  String get errorNotEnoughSeats =>
      'Not enough seats left. Choose fewer seats.';

  @override
  String get errorTripNotFound => 'This bus is no longer in the timetable.';

  @override
  String get errorInvalidRequest => 'Please check the details and try again.';

  @override
  String get tripNotBookable => 'This bus cannot be booked.';

  @override
  String get bookingRetryHint =>
      'Your details are kept. Tap Book to try again – it will not book twice.';

  @override
  String get otherLanguageName => 'മലയാളം';

  @override
  String get switchLanguage => 'Switch language to Malayalam';

  @override
  String bookingConfirmedAnnouncement(String id, int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: 'Booking confirmed. Booking $id, $seats seats.',
      one: 'Booking confirmed. Booking $id, 1 seat.',
    );
    return '$_temp0';
  }

  @override
  String bookingCancelledAnnouncement(String id) {
    return 'Booking $id cancelled.';
  }

  @override
  String dateChipSemantics(String label, String date) {
    return '$label, $date';
  }

  @override
  String get statusUnverified => 'Status not confirmed';

  @override
  String get checkStatus => 'Check status';

  @override
  String bookingStillConfirmed(String id) {
    return 'Booking $id is still confirmed.';
  }
}
