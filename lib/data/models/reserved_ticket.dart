import 'event.dart';
import 'seat.dart';

/// A ticket the user has reserved: one event and the seats held for it.
/// Each seat's price is its `seat_type` product
/// (`seat.seatType?.productId`).
class ReservedTicket {
  const ReservedTicket({
    required this.id,
    required this.event,
    required this.seats,
    this.reservedAt,
  });

  final String id;
  final Event event;
  final List<Seat> seats;
  final DateTime? reservedAt;

  factory ReservedTicket.fromJson(Map<String, dynamic> json) {
    final reservedAt = json['reserved_at'] as String?;
    return ReservedTicket(
      id: json['id'] as String,
      reservedAt: reservedAt == null ? null : DateTime.parse(reservedAt),
      event: Event.fromJson(json['event'] as Map<String, dynamic>),
      seats: [
        for (final ts in (json['ticket_seat'] as List?) ?? const [])
          if ((ts as Map<String, dynamic>)['seat'] != null)
            Seat.fromJson(ts['seat'] as Map<String, dynamic>),
      ],
    );
  }

  ReservedTicket withEvent(Event event) => ReservedTicket(
    id: id,
    event: event,
    seats: seats,
    reservedAt: reservedAt,
  );
}
