import 'seat.dart';

/// The seats at an event's location, plus which of them are already reserved
/// for that event.
class SeatMap {
  const SeatMap({required this.seats, required this.reservedSeatIds});

  static const empty = SeatMap(seats: [], reservedSeatIds: {});

  final List<Seat> seats;
  final Set<String> reservedSeatIds;

  bool isReserved(Seat seat) => reservedSeatIds.contains(seat.id);
}
