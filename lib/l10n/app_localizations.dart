import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ml.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ml'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TDB Shuttle'**
  String get appTitle;

  /// No description provided for @routeLabel.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get routeLabel;

  /// No description provided for @routeHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a route'**
  String get routeHint;

  /// No description provided for @dateLabel.
  ///
  /// In en, this message translates to:
  /// **'Travel date'**
  String get dateLabel;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @tomorrow.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get tomorrow;

  /// No description provided for @chooseRoutePrompt.
  ///
  /// In en, this message translates to:
  /// **'Choose a route to see buses.'**
  String get chooseRoutePrompt;

  /// No description provided for @noTrips.
  ///
  /// In en, this message translates to:
  /// **'No buses on this day.'**
  String get noTrips;

  /// No description provided for @noTripsHint.
  ///
  /// In en, this message translates to:
  /// **'Try another date.'**
  String get noTripsHint;

  /// No description provided for @errorTitle.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get errorTitle;

  /// No description provided for @networkError.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the booking service. Check your connection and try again.'**
  String get networkError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @seatsLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 of {capacity} seats left} other{{count} of {capacity} seats left}}'**
  String seatsLeft(int count, int capacity);

  /// No description provided for @tripFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get tripFull;

  /// No description provided for @tripDeparted.
  ///
  /// In en, this message translates to:
  /// **'Departed'**
  String get tripDeparted;

  /// No description provided for @bookTitle.
  ///
  /// In en, this message translates to:
  /// **'Book seats'**
  String get bookTitle;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Pilgrim name'**
  String get nameLabel;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// No description provided for @seatsLabel.
  ///
  /// In en, this message translates to:
  /// **'Number of seats'**
  String get seatsLabel;

  /// No description provided for @bookButton.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get bookButton;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the pilgrim\'s name.'**
  String get nameRequired;

  /// No description provided for @nameInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a name with at least 2 letters and up to 60 characters.'**
  String get nameInvalid;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit Indian mobile number.'**
  String get phoneInvalid;

  /// No description provided for @seatsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 or more seats without leading zeros.'**
  String get seatsInvalid;

  /// No description provided for @seatsTooManyLeft.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Only 1 seat left.} other{Only {count} seats left.}}'**
  String seatsTooManyLeft(int count);

  /// No description provided for @seatsTooManyPerBooking.
  ///
  /// In en, this message translates to:
  /// **'At most {max} seats per booking.'**
  String seatsTooManyPerBooking(int max);

  /// No description provided for @bookingConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed'**
  String get bookingConfirmed;

  /// No description provided for @bookingSummary.
  ///
  /// In en, this message translates to:
  /// **'{seats, plural, =1{Booking {id} · 1 seat} other{Booking {id} · {seats} seats}}'**
  String bookingSummary(String id, int seats);

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookings;

  /// No description provided for @showBookings.
  ///
  /// In en, this message translates to:
  /// **'Show bookings'**
  String get showBookings;

  /// No description provided for @noBookings.
  ///
  /// In en, this message translates to:
  /// **'No bookings for this number.'**
  String get noBookings;

  /// No description provided for @confirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get confirmed;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @keepBooking.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get keepBooking;

  /// No description provided for @cancelPrompt.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking {id} and release the seats?'**
  String cancelPrompt(String id);

  /// No description provided for @cancelPending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for confirmation…'**
  String get cancelPending;

  /// No description provided for @cancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Cancellation failed. {reason}'**
  String cancelFailed(String reason);

  /// No description provided for @cannotCancelDeparted.
  ///
  /// In en, this message translates to:
  /// **'This bus has departed. The booking cannot be cancelled.'**
  String get cannotCancelDeparted;

  /// No description provided for @errorAlreadyCancelled.
  ///
  /// In en, this message translates to:
  /// **'This booking was already cancelled. Refresh your bookings.'**
  String get errorAlreadyCancelled;

  /// No description provided for @errorBookingNotFound.
  ///
  /// In en, this message translates to:
  /// **'Booking not found. Refresh your bookings.'**
  String get errorBookingNotFound;

  /// No description provided for @errorCancelOutcomeUnknown.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm whether the booking was cancelled. Tap Show bookings to check.'**
  String get errorCancelOutcomeUnknown;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @bookingFailed.
  ///
  /// In en, this message translates to:
  /// **'Booking failed'**
  String get bookingFailed;

  /// No description provided for @errorTripDeparted.
  ///
  /// In en, this message translates to:
  /// **'This bus has already departed.'**
  String get errorTripDeparted;

  /// No description provided for @errorNotEnoughSeats.
  ///
  /// In en, this message translates to:
  /// **'Not enough seats left. Choose fewer seats.'**
  String get errorNotEnoughSeats;

  /// No description provided for @errorTripNotFound.
  ///
  /// In en, this message translates to:
  /// **'This bus is no longer in the timetable.'**
  String get errorTripNotFound;

  /// No description provided for @errorInvalidRequest.
  ///
  /// In en, this message translates to:
  /// **'Please check the details and try again.'**
  String get errorInvalidRequest;

  /// No description provided for @tripNotBookable.
  ///
  /// In en, this message translates to:
  /// **'This bus cannot be booked.'**
  String get tripNotBookable;

  /// No description provided for @bookingRetryHint.
  ///
  /// In en, this message translates to:
  /// **'Your details are kept. Tap Book to try again – it will not book twice.'**
  String get bookingRetryHint;

  /// No description provided for @otherLanguageName.
  ///
  /// In en, this message translates to:
  /// **'മലയാളം'**
  String get otherLanguageName;

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch language to Malayalam'**
  String get switchLanguage;

  /// No description provided for @bookingConfirmedAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'{seats, plural, =1{Booking confirmed. Booking {id}, 1 seat.} other{Booking confirmed. Booking {id}, {seats} seats.}}'**
  String bookingConfirmedAnnouncement(String id, int seats);

  /// No description provided for @bookingCancelledAnnouncement.
  ///
  /// In en, this message translates to:
  /// **'Booking {id} cancelled.'**
  String bookingCancelledAnnouncement(String id);

  /// No description provided for @dateChipSemantics.
  ///
  /// In en, this message translates to:
  /// **'{label}, {date}'**
  String dateChipSemantics(String label, String date);

  /// No description provided for @statusUnverified.
  ///
  /// In en, this message translates to:
  /// **'Status not confirmed'**
  String get statusUnverified;

  /// No description provided for @checkStatus.
  ///
  /// In en, this message translates to:
  /// **'Check status'**
  String get checkStatus;

  /// No description provided for @bookingStillConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Booking {id} is still confirmed.'**
  String bookingStillConfirmed(String id);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ml'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ml':
      return AppLocalizationsMl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
