import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../api/models.dart';
import '../../../../core/providers/core_providers.dart';
import '../../../../core/storage/preferences.dart';
import '../../../../core/utils/ist.dart';

/// How many days ahead (today included) can be picked.
const bookingWindowDays = 7;

/// Route and IST date the pilgrim is looking at.
class TripSelection extends Equatable {
  const TripSelection({required this.routeId, required this.date});

  /// Null until a route is chosen.
  final String? routeId;

  /// IST calendar date (UTC midnight).
  final DateTime date;

  TripSelection copyWith({String? routeId, DateTime? date}) =>
      TripSelection(routeId: routeId ?? this.routeId, date: date ?? this.date);

  @override
  List<Object?> get props => [routeId, date];
}

/// The dates the picker offers: today and the next six days, in IST.
final selectableDatesProvider = Provider<List<DateTime>>((ref) {
  final today = Ist.dateOf(ref.watch(clockProvider)());
  return [
    for (var day = 0; day < bookingWindowDays; day++)
      today.add(Duration(days: day)),
  ];
});

/// The route and date being looked at. Saved on every change so it survives
/// the app being closed, and remembered in a back stack so system back
/// undoes the last change before leaving the app.
class TripSelectionController extends Notifier<TripSelection> {
  static const _maxHistory = 20;

  final List<TripSelection> _history = [];

  bool get canGoBack => _history.isNotEmpty;

  @override
  TripSelection build() {
    final preferences = ref.watch(sharedPreferencesProvider);
    final dates = ref.watch(selectableDatesProvider);
    final saved = Ist.parseIsoDate(preferences.getString(PrefKeys.date));
    return TripSelection(
      routeId: preferences.getString(PrefKeys.routeId),
      // A saved day that has passed (or is beyond the window) falls back
      // to today.
      date: _inWindow(dates, saved) ?? dates.first,
    );
  }

  void selectRoute(String routeId) => _change(state.copyWith(routeId: routeId));

  void selectDate(DateTime date) => _change(state.copyWith(date: date));

  /// Shows what a deep link asked for. A date outside the booking window
  /// is ignored; the route is taken as given.
  void openLink(String? routeId, DateTime? date) {
    final dates = ref.read(selectableDatesProvider);
    _change(state.copyWith(routeId: routeId, date: _inWindow(dates, date)));
  }

  /// Returns to the previous selection; false when there is none.
  bool back() {
    if (_history.isEmpty) return false;
    _apply(_history.removeLast());
    return true;
  }

  void _change(TripSelection next) {
    if (next == state) return;
    // "No route chosen yet" is not worth going back to.
    if (state.routeId != null) _history.add(state);
    if (_history.length > _maxHistory) _history.removeAt(0);
    _apply(next);
  }

  void _apply(TripSelection next) {
    state = next;
    final preferences = ref.read(sharedPreferencesProvider);
    final routeId = next.routeId;
    if (routeId == null) {
      preferences.remove(PrefKeys.routeId);
    } else {
      preferences.setString(PrefKeys.routeId, routeId);
    }
    preferences.setString(PrefKeys.date, Ist.isoDate(next.date));
  }

  static DateTime? _inWindow(List<DateTime> dates, DateTime? date) {
    if (date == null) return null;
    return dates.where((day) => Ist.sameDate(day, date)).firstOrNull;
  }
}

final tripSelectionProvider =
    NotifierProvider<TripSelectionController, TripSelection>(
      TripSelectionController.new,
    );

/// Whether system back should step back through selections.
final canGoBackInSelectionProvider = Provider<bool>((ref) {
  ref.watch(tripSelectionProvider);
  return ref.read(tripSelectionProvider.notifier).canGoBack;
});

final routesProvider = FutureProvider<List<ShuttleRoute>>((ref) async {
  final result = await ref.watch(tripsRepositoryProvider).routes();
  return result.fold((failure) => throw failure, (routes) => routes);
});

/// Trips for one route and date. Keyed by the selection, so a page only
/// ever shows the answer for what it asked for.
final tripsProvider = FutureProvider.autoDispose
    .family<List<Trip>, ({String routeId, DateTime date})>((ref, key) async {
      final result = await ref
          .watch(tripsRepositoryProvider)
          .trips(key.routeId, key.date);
      return result.fold((failure) => throw failure, (trips) => trips);
    });
