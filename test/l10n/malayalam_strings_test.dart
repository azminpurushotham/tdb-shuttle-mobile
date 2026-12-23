import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Locale;

import 'package:bookingapp/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, String> _messages(String locale) {
  final source = File('lib/l10n/app_$locale.arb').readAsStringSync();
  final arb = jsonDecode(source) as Map<String, dynamic>;
  return {
    for (final entry in arb.entries)
      if (!entry.key.startsWith('@')) entry.key: entry.value as String,
  };
}

// Match both simple arguments and ICU selectors, including nested arguments.
Set<String> _placeholders(String message) =>
    RegExp(r'\{(\w+)\s*[,}]')
        .allMatches(message)
        .map((match) => match.group(1)!)
        .toSet();

void main() {
  final en = _messages('en');
  final ml = _messages('ml');

  test('Malayalam covers every English message', () {
    expect(ml.keys, containsAll(en.keys));
    for (final key in en.keys) {
      expect(ml[key]!.trim(), isNotEmpty, reason: key);
    }
  });

  test('Malayalam preserves each message’s placeholders', () {
    for (final entry in en.entries) {
      expect(
        _placeholders(ml[entry.key]!),
        _placeholders(entry.value),
        reason: entry.key,
      );
    }
  });

  test('Malayalam lookup returns the translated booking button', () {
    final strings = lookupAppLocalizations(const Locale('ml'));
    expect(strings.bookButton, ml['bookButton']);
    expect(strings.bookButton, isNot(en['bookButton']));
  });
}
