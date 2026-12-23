// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'TDB ഷട്ടിൽ';

  @override
  String get routeLabel => 'റൂട്ട്';

  @override
  String get routeHint => 'റൂട്ട് തിരഞ്ഞെടുക്കുക';

  @override
  String get dateLabel => 'യാത്രാ തീയതി';

  @override
  String get today => 'ഇന്ന്';

  @override
  String get tomorrow => 'നാളെ';

  @override
  String get chooseRoutePrompt => 'ബസുകൾ കാണാൻ റൂട്ട് തിരഞ്ഞെടുക്കുക.';

  @override
  String get noTrips => 'ഈ ദിവസം ബസുകളില്ല.';

  @override
  String get noTripsHint => 'മറ്റൊരു തീയതി തിരഞ്ഞെടുക്കുക.';

  @override
  String get errorTitle => 'ഒരു പിശക് സംഭവിച്ചു';

  @override
  String get networkError =>
      'ബുക്കിങ് സേവനവുമായി ബന്ധപ്പെടാനായില്ല. ഇന്റർനെറ്റ് കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String seatsLeft(int count, int capacity) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'ആകെ $capacity സീറ്റിൽ $count സീറ്റ് ബാക്കി',
      one: 'ആകെ $capacity സീറ്റിൽ 1 സീറ്റ് ബാക്കി',
    );
    return '$_temp0';
  }

  @override
  String get tripFull => 'സീറ്റില്ല';

  @override
  String get tripDeparted => 'പുറപ്പെട്ടു';

  @override
  String get bookTitle => 'സീറ്റ് ബുക്ക് ചെയ്യുക';

  @override
  String get nameLabel => 'തീർഥാടകന്റെ പേര്';

  @override
  String get phoneLabel => 'മൊബൈൽ നമ്പർ';

  @override
  String get seatsLabel => 'സീറ്റുകളുടെ എണ്ണം';

  @override
  String get bookButton => 'ബുക്ക് ചെയ്യുക';

  @override
  String get nameRequired => 'തീർഥാടകന്റെ പേര് നൽകുക.';

  @override
  String get nameInvalid =>
      'പേരിൽ കുറഞ്ഞത് 2 അക്ഷരങ്ങൾ വേണം. പരമാവധി 60 അക്ഷരങ്ങൾ അനുവദിക്കും.';

  @override
  String get phoneInvalid => '10 അക്കമുള്ള ഇന്ത്യൻ മൊബൈൽ നമ്പർ നൽകുക.';

  @override
  String get seatsInvalid =>
      'സീറ്റുകളുടെ എണ്ണം 1 മുതൽ നൽകുക. ആദ്യം പൂജ്യം ചേർക്കരുത്.';

  @override
  String seatsTooManyLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count സീറ്റ് മാത്രമേ ബാക്കിയുള്ളൂ.',
      one: '1 സീറ്റ് മാത്രമേ ബാക്കിയുള്ളൂ.',
    );
    return '$_temp0';
  }

  @override
  String seatsTooManyPerBooking(int max) {
    return 'ഒരു ബുക്കിങ്ങിൽ പരമാവധി $max സീറ്റ് വരെ എടുക്കാം.';
  }

  @override
  String get bookingConfirmed => 'ബുക്കിങ് സ്ഥിരീകരിച്ചു';

  @override
  String bookingSummary(String id, int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: 'ബുക്കിങ് $id · $seats സീറ്റ്',
      one: 'ബുക്കിങ് $id · 1 സീറ്റ്',
    );
    return '$_temp0';
  }

  @override
  String get myBookings => 'എന്റെ ബുക്കിങ്ങുകൾ';

  @override
  String get showBookings => 'ബുക്കിങ്ങുകൾ കാണുക';

  @override
  String get noBookings => 'ഈ നമ്പറിൽ ബുക്കിങ്ങുകളില്ല.';

  @override
  String get confirmed => 'സ്ഥിരീകരിച്ചു';

  @override
  String get cancelled => 'റദ്ദാക്കി';

  @override
  String get cancelBooking => 'ബുക്കിങ് റദ്ദാക്കുക';

  @override
  String get keepBooking => 'ബുക്കിങ് നിലനിർത്തുക';

  @override
  String cancelPrompt(String id) {
    return 'ബുക്കിങ് $id റദ്ദാക്കി സീറ്റുകൾ മറ്റുള്ളവർക്ക് ലഭ്യമാക്കണോ?';
  }

  @override
  String get cancelPending => 'സ്ഥിരീകരണത്തിനായി കാത്തിരിക്കുന്നു…';

  @override
  String cancelFailed(String reason) {
    return 'ബുക്കിങ് റദ്ദാക്കാനായില്ല. $reason';
  }

  @override
  String get cannotCancelDeparted =>
      'ബസ് പുറപ്പെട്ടു. ഇനി ബുക്കിങ് റദ്ദാക്കാനാവില്ല.';

  @override
  String get errorAlreadyCancelled =>
      'ഈ ബുക്കിങ് നേരത്തേ റദ്ദാക്കിയതാണ്. ബുക്കിങ് പട്ടിക വീണ്ടും പരിശോധിക്കുക.';

  @override
  String get errorBookingNotFound =>
      'ബുക്കിങ് കണ്ടെത്താനായില്ല. ബുക്കിങ് പട്ടിക വീണ്ടും പരിശോധിക്കുക.';

  @override
  String get errorCancelOutcomeUnknown =>
      'ബുക്കിങ് റദ്ദായോ എന്ന് സ്ഥിരീകരിക്കാനായില്ല. പരിശോധിക്കാൻ ‘ബുക്കിങ്ങുകൾ കാണുക’ അമർത്തുക.';

  @override
  String get done => 'ശരി';

  @override
  String get bookingFailed => 'ബുക്ക് ചെയ്യാനായില്ല';

  @override
  String get errorTripDeparted => 'ഈ ബസ് ഇതിനകം പുറപ്പെട്ടു.';

  @override
  String get errorNotEnoughSeats =>
      'ആവശ്യത്തിന് സീറ്റില്ല. കുറച്ച് സീറ്റുകൾ തിരഞ്ഞെടുക്കുക.';

  @override
  String get errorTripNotFound => 'ഈ ബസ് ഇനി സമയപ്പട്ടികയിലില്ല.';

  @override
  String get errorInvalidRequest => 'വിവരങ്ങൾ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get tripNotBookable => 'ഈ ബസിൽ സീറ്റ് ബുക്ക് ചെയ്യാനാവില്ല.';

  @override
  String get bookingRetryHint =>
      'നൽകിയ വിവരങ്ങൾ ഇവിടെയുണ്ട്. വീണ്ടും ശ്രമിക്കാൻ ‘ബുക്ക് ചെയ്യുക’ അമർത്തുക. രണ്ടുതവണ ബുക്ക് ആവില്ല.';

  @override
  String get otherLanguageName => 'English';

  @override
  String get switchLanguage => 'ഭാഷ ഇംഗ്ലീഷിലേക്ക് മാറ്റുക';

  @override
  String bookingConfirmedAnnouncement(String id, int seats) {
    String _temp0 = intl.Intl.pluralLogic(
      seats,
      locale: localeName,
      other: 'ബുക്കിങ് സ്ഥിരീകരിച്ചു. ബുക്കിങ് $id, $seats സീറ്റുകൾ.',
      one: 'ബുക്കിങ് സ്ഥിരീകരിച്ചു. ബുക്കിങ് $id, 1 സീറ്റ്.',
    );
    return '$_temp0';
  }

  @override
  String bookingCancelledAnnouncement(String id) {
    return 'ബുക്കിങ് $id റദ്ദാക്കി.';
  }

  @override
  String dateChipSemantics(String label, String date) {
    return '$label, $date';
  }

  @override
  String get statusUnverified => 'നില സ്ഥിരീകരിച്ചിട്ടില്ല';

  @override
  String get checkStatus => 'നില പരിശോധിക്കുക';

  @override
  String bookingStillConfirmed(String id) {
    return 'ബുക്കിങ് $id ഇപ്പോഴും സ്ഥിരീകരിച്ചതാണ്.';
  }
}
