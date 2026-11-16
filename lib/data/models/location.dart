/// A venue where events take place. Maps to `public.location`.
class Location {
  const Location({
    required this.id,
    required this.name,
    this.numSeats,
    required this.createdAt,
  });

  final String id;
  final String name;
  final int? numSeats;
  final DateTime createdAt;

  factory Location.fromJson(Map<String, dynamic> json) => Location(
    id: json['id'] as String,
    name: json['name'] as String,
    numSeats: json['num_seats'] as int?,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'num_seats': numSeats,
    'created_at': createdAt.toUtc().toIso8601String(),
  };

  @override
  bool operator ==(Object other) =>
      other is Location &&
      other.id == id &&
      other.name == name &&
      other.numSeats == numSeats &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(id, name, numSeats, createdAt);
}
