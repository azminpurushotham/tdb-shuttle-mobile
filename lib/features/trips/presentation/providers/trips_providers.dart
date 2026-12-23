import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../api/models.dart';
import '../../../../core/providers/core_providers.dart';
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

class TripSelectionController extends Notifier<TripSelection> {
  @override
  TripSelection build() => TripSelection(
    routeId: null,
    date: ref.read(selectableDatesProvider).first,
  );

  void selectRoute(String routeId) => state = state.copyWith(routeId: routeId);

  void selectDate(DateTime date) => state = state.copyWith(date: date);
}

final tripSelectionProvider =
    NotifierProvider<TripSelectionController, TripSelection>(
      TripSelectionController.new,
    );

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
