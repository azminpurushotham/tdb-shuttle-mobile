import 'package:bookingapp/features/booking/presentation/booking_validators.dart';
import 'package:bookingapp/l10n/app_localizations_en.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final l10n = AppLocalizationsEn();

  test('phone accepts Indian mobiles in common spellings', () {
    expect(BookingValidators.normalisePhone('98765 43210'), '9876543210');
    expect(BookingValidators.normalisePhone('+91 98765-43210'), '9876543210');
    expect(BookingValidators.normalisePhone('09876543210'), '9876543210');
    expect(BookingValidators.normalisePhone('5876543210'), isNull);
    expect(BookingValidators.normalisePhone('987654321'), isNull);
  });

  test('name needs at least two letters', () {
    expect(BookingValidators.name(l10n, ' '), l10n.nameRequired);
    expect(BookingValidators.name(l10n, 'A'), l10n.nameInvalid);
    expect(BookingValidators.name(l10n, 'R2D2'), l10n.nameInvalid);
    expect(BookingValidators.name(l10n, 'Anu K.'), isNull);
    expect(BookingValidators.name(l10n, 'അനു'), isNull);
    expect(BookingValidators.name(l10n, 'A.'), l10n.nameInvalid);
    expect(BookingValidators.name(l10n, '--'), l10n.nameInvalid);
    expect(BookingValidators.name(l10n, 'കു' * 60), isNull);
    expect(BookingValidators.name(l10n, 'കു' * 61), l10n.nameInvalid);
  });

  test('seats must be 1..remaining and at most 10', () {
    for (final value in ['01', '1.5', '-1', '+2', '0xA', '100']) {
      expect(BookingValidators.seats(l10n, value, 10), l10n.seatsInvalid);
    }
    expect(BookingValidators.seats(l10n, '0', 10), l10n.seatsInvalid);
    expect(BookingValidators.seats(l10n, '', 10), l10n.seatsInvalid);
    expect(BookingValidators.seats(l10n, '11', 10), l10n.seatsTooManyLeft(10));
    expect(BookingValidators.seats(l10n, '3', 2), l10n.seatsTooManyLeft(2));
    expect(
      BookingValidators.seats(l10n, '11', 40),
      l10n.seatsTooManyPerBooking(10),
    );
    expect(BookingValidators.seats(l10n, '10', 10), isNull);
  });
}
