import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../storage/preferences.dart';

const english = Locale('en');
const malayalam = Locale('ml');

/// The app language. Null until the pilgrim picks one: the device language
/// then decides (Malayalam phones get Malayalam, everything else English).
class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final saved = ref
        .watch(sharedPreferencesProvider)
        .getString(PrefKeys.locale);
    return switch (saved) {
      'en' => english,
      'ml' => malayalam,
      _ => null,
    };
  }

  void select(Locale locale) {
    state = locale;
    ref
        .read(sharedPreferencesProvider)
        .setString(PrefKeys.locale, locale.languageCode);
  }

  /// Switches between English and Malayalam, from what is on screen now.
  void toggle(Locale current) =>
      select(current.languageCode == 'ml' ? english : malayalam);
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(
  LocaleController.new,
);
