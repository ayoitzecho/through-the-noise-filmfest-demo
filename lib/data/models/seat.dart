/// A physical seat at a location. Maps to `public.seat`.
class Seat {
  const Seat({
    required this.id,
    required this.locationId,
    required this.row,
    required this.position,
    required this.isHandicap,
    required this.createdAt,
  });

  final String id;
  final String locationId;
  final int row;
  final int position;
  final bool isHandicap;
  final DateTime createdAt;

  factory Seat.fromJson(Map<String, dynamic> json) => Seat(
    id: json['id'] as String,
    locationId: json['location_id'] as String,
    row: json['row'] as int,
    position: json['position'] as int,
    isHandicap: json['is_handicap'] as bool,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'location_id': locationId,
    'row': row,
    'position': position,
    'is_handicap': isHandicap,
    'created_at': createdAt.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is Seat &&
      other.id == id &&
      other.locationId == locationId &&
      other.row == row &&
      other.position == position &&
      other.isHandicap == isHandicap &&
      other.createdAt == createdAt;

  @override
  int get hashCode =>
      Object.hash(id, locationId, row, position, isHandicap, createdAt);
}
