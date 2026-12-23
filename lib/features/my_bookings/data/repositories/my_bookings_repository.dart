import 'package:dartz/dartz.dart';

import '../../../../api/models.dart';
import '../../../../api/shuttle_api.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';

class MyBookingsRepository {
  MyBookingsRepository(this._api);

  final ShuttleApi _api;

  Future<Either<Failure, List<Booking>>> bookings(String phone) =>
      guard(() => _api.getBookings(phone));

  Future<Either<Failure, Booking>> cancel(String id) =>
      guard(() => _api.cancelBooking(id));
}
