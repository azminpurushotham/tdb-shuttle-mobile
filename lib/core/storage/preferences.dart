import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Loaded once in `main()` and overridden there, so reads are synchronous.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('Override in main() or the test'),
);

abstract final class PrefKeys {
  static const routeId = 'selection.routeId';
  static const date = 'selection.date';
  static const locale = 'app.locale';
}
