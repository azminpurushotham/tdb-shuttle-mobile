import 'package:equatable/equatable.dart';

/// What a repository returns instead of throwing, so pages never see API
/// exception types. [code] picks the localised message.
sealed class Failure extends Equatable {
  const Failure(this.message, {this.code});

  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}

/// The server refused the request; [code] says why.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {super.code});
}

/// No usable answer. The request may or may not have reached the server.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Service unavailable']);
}
