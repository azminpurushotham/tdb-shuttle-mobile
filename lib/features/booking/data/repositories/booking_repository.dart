import 'package:dartz/dartz.dart';

import '../../../../api/models.dart';
import '../../../../api/shuttle_api.dart';
import '../../../../core/error/failures.dart';
import '../../../../core/error/guard.dart';

class BookingRepository {
  BookingRepository(this._api);

  final ShuttleApi _api;

  Future<Either<Failure, Booking>> book(BookingRequest request) =>
      guard(() => _api.createBooking(request));
}
