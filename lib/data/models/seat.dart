class SeatType {
  final String id;
  final String name;
  final String? productId;

  const SeatType({required this.id, required this.name, this.productId});

  factory SeatType.fromJson(Map<String, dynamic> json) => SeatType(
    id: json['id'] as String,
    name: json['name'] as String,
    productId: json['product_id'] as String?,
  );
}

class Seat {
  final String id;
  final String row;
  final int position;
  final bool isHandicap;
  final SeatType? seatType;

  const Seat({
    required this.id,
    required this.row,
    required this.position,
    required this.isHandicap,
    this.seatType,
  });

  factory Seat.fromJson(Map<String, dynamic> json) => Seat(
    id: json['id'] as String,
    // toString() so this works whether `row` is stored as text ("A") or a number.
    row: json['row'].toString(),
    position: (json['position'] as num).toInt(),
    isHandicap: json['is_handicap'] as bool? ?? false,
    seatType: json['seat_type'] == null
        ? null
        : SeatType.fromJson(json['seat_type'] as Map<String, dynamic>),
  );
}
