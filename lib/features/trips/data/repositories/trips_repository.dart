import 'package:dartz/dartz.dart';

import '../../../../api/models.dart';
import '../../../../api/shuttle_api.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';

class TripsRepository {
  TripsRepository(this._api);

  final ShuttleApi _api;

  Future<Either<Failure, List<ShuttleRoute>>> routes() => guard(_api.getRoutes);

  Future<Either<Failure, List<Trip>>> trips(String routeId, DateTime date) =>
      guard(() => _api.getTrips(routeId, date));
}
