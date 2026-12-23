import 'package:dartz/dartz.dart';

import '../../api/api_exceptions.dart';
import 'failures.dart';

/// Repository boundary: turns API exceptions into a [Failure].
Future<Either<Failure, T>> guard<T>(Future<T> Function() run) async {
  try {
    return Right(await run());
  } on ApiException catch (error) {
    return Left(ServerFailure(error.message, code: error.code));
  } on ApiUnavailableException catch (error) {
    return Left(NetworkFailure(error.message));
  } catch (error) {
    return Left(ServerFailure(error.toString()));
  }
}
