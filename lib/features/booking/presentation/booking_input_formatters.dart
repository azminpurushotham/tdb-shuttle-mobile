import 'package:flutter/services.dart';

import 'booking_validators.dart';

abstract final class BookingInputFormatters {
  static final name = [
    FilteringTextInputFormatter.allow(BookingValidators.nameCharacter),
    LengthLimitingTextInputFormatter(
      BookingValidators.maxNameLength,
      maxLengthEnforcement: MaxLengthEnforcement.truncateAfterCompositionEnds,
    ),
  ];

  static final _phoneDigits = RegExp(r'^[0-9]{0,10}$');
  static final _seatDigits = RegExp(r'^[0-9]{0,2}$');

  // Keep normal edits and their cursor positions. Accept formatted Indian
  // numbers on paste/autofill, but never truncate a different number to fit.
  static final phone = TextInputFormatter.withFunction((oldValue, newValue) {
    if (_phoneDigits.hasMatch(newValue.text)) return newValue;
    final digits = BookingValidators.normalisePhone(newValue.text);
    if (digits == null) return oldValue;
    return TextEditingValue(
      text: digits,
      selection: TextSelection.collapsed(offset: digits.length),
    );
  });

  // Reject the whole edit so a paste like "1.5" cannot become 15 seats.
  static final seats = TextInputFormatter.withFunction((oldValue, newValue) {
    return _seatDigits.hasMatch(newValue.text) ? newValue : oldValue;
  });
}
