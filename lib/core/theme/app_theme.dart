import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  /// Temple saffron.
  static const _seed = Color(0xFFB3470B);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(seedColor: _seed);
    return ThemeData(
      colorScheme: scheme,
      // Every tappable control is at least 48 dp.
      materialTapTargetSize: MaterialTapTargetSize.padded,
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: const Size(64, 52)),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        errorMaxLines: 8,
      ),
    );
  }
}
