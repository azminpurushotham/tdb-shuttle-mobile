import 'package:equatable/equatable.dart';

/// A shuttle line between a base camp and the temple, e.g. Nilakkal → Pamba.
class ShuttleRoute extends Equatable {
  const ShuttleRoute({required this.id, required this.from, required this.to});

  /// Stable code used in deep links, e.g. `NLK-PMB`.
  final String id;
  final String from;
  final String to;

  String get name => '$from – $to';

  @override
  List<Object?> get props => [id, from, to];
}

/// One scheduled bus. [departure] is an instant (UTC); the app shows it in IST.
class Trip extends Equatable {
  const Trip({
    required this.id,
    required this.route,
    required this.departure,
    required this.capacity,
    required this.remainingSeats,
  });

  final String id;
  final ShuttleRoute route;
  final DateTime departure;
  final int capacity;
  final int remainingSeats;

  bool get isFull => remainingSeats <= 0;

  bool hasDeparted(DateTime now) => !departure.isAfter(now);

  /// Only a trip that has seats and has not left yet can be booked.
  bool isBookable(DateTime now) => !isFull && !hasDeparted(now);

  Trip copyWith({int? remainingSeats}) => Trip(
    id: id,
    route: route,
    departure: departure,
    capacity: capacity,
    remainingSeats: remainingSeats ?? this.remainingSeats,
  );

  @override
  List<Object?> get props => [id, route, departure, capacity, remainingSeats];
}

class BookingRequest extends Equatable {
  const BookingRequest({
    required this.tripId,
    required this.name,
    required this.phone,
    required this.seats,
    this.idempotencyKey = '',
  });

  final String tripId;
  final String name;

  /// Ten digits, no country code.
  final String phone;
  final int seats;

  /// Same key = same booking. A retry that reuses it gets the booking the
  /// server already made instead of a second one. Empty means no dedup.
  final String idempotencyKey;

  BookingRequest withKey(String key) => BookingRequest(
    tripId: tripId,
    name: name,
    phone: phone,
    seats: seats,
    idempotencyKey: key,
  );

  /// Equality ignores the key: it compares what is being booked.
  @override
  List<Object?> get props => [tripId, name, phone, seats];
}

enum BookingStatus { confirmed, cancelled }

class Booking extends Equatable {
  const Booking({
    required this.id,
    required this.trip,
    required this.name,
    required this.phone,
    required this.seats,
    required this.status,
  });

  final String id;

  /// Trip as it was when this booking was read (remaining seats included).
  final Trip trip;
  final String name;
  final String phone;
  final int seats;
  final BookingStatus status;

  Booking copyWith({BookingStatus? status, Trip? trip}) => Booking(
    id: id,
    trip: trip ?? this.trip,
    name: name,
    phone: phone,
    seats: seats,
    status: status ?? this.status,
  );

  @override
  List<Object?> get props => [id, trip, name, phone, seats, status];
}
