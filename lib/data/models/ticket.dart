/// A seat reserved for a screening as part of an order. Maps to
/// `public.ticket` (primary key: `id`, `screening_id`, `seat_id`).
class Ticket {
  const Ticket({
    required this.id,
    required this.orderId,
    required this.screeningId,
    required this.seatId,
    required this.isPaid,
    required this.reservedAt,
    this.purchasedAt,
    this.passUsed,
  });

  final String id;
  final String orderId;
  final String screeningId;
  final String seatId;
  final bool isPaid;
  final DateTime reservedAt;
  final DateTime? purchasedAt;

  /// The `pass_product.id` redeemed for this ticket, if any.
  final String? passUsed;

  factory Ticket.fromJson(Map<String, dynamic> json) => Ticket(
    id: json['id'] as String,
    orderId: json['order_id'] as String,
    screeningId: json['screening_id'] as String,
    seatId: json['seat_id'] as String,
    isPaid: json['is_paid'] as bool,
    reservedAt: DateTime.parse(json['reserved_at'] as String),
    purchasedAt: json['purchased_at'] == null
        ? null
        : DateTime.parse(json['purchased_at'] as String),
    passUsed: json['pass_used'] as String?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'order_id': orderId,
    'screening_id': screeningId,
    'seat_id': seatId,
    'is_paid': isPaid,
    'reserved_at': reservedAt.toUtc().toIso8601String(),
    'purchased_at': purchasedAt?.toUtc().toIso8601String(),
    'pass_used': passUsed,
  };

  @override
  bool operator ==(Object other) =>
      other is Ticket &&
      other.id == id &&
      other.orderId == orderId &&
      other.screeningId == screeningId &&
      other.seatId == seatId &&
      other.isPaid == isPaid &&
      other.reservedAt == reservedAt &&
      other.purchasedAt == purchasedAt &&
      other.passUsed == passUsed;

  @override
  int get hashCode => Object.hash(
    id,
    orderId,
    screeningId,
    seatId,
    isPaid,
    reservedAt,
    purchasedAt,
    passUsed,
  );
}
