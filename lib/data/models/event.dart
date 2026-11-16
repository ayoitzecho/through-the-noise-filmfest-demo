/// A scheduled event at a location. Maps to `public.event`.
class Event {
  const Event({
    required this.id,
    required this.name,
    required this.type,
    required this.startsAt,
    required this.locationId,
    this.description,
    required this.createdAt,
    this.priceCents,
  });

  final String id;
  final String name;
  final String type;
  final DateTime startsAt;
  final String locationId;
  final String? description;
  final DateTime createdAt;
  final int? priceCents;

  factory Event.fromJson(Map<String, dynamic> json) => Event(
    id: json['id'] as String,
    name: json['name'] as String,
    type: json['type'] as String,
    startsAt: DateTime.parse(json['starts_at'] as String),
    locationId: json['location_id'] as String,
    description: json['description'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
    priceCents: json['price_cents'] as int?,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'type': type,
    'starts_at': startsAt.toUtc().toIso8601String(),
    'location_id': locationId,
    'description': description,
    'created_at': createdAt.toUtc().toIso8601String(),
    'price_cents': priceCents,
  };

  @override
  bool operator ==(Object other) =>
      other is Event &&
      other.id == id &&
      other.name == name &&
      other.type == type &&
      other.startsAt == startsAt &&
      other.locationId == locationId &&
      other.description == description &&
      other.createdAt == createdAt &&
      other.priceCents == priceCents;

  @override
  int get hashCode => Object.hash(
    id,
    name,
    type,
    startsAt,
    locationId,
    description,
    createdAt,
    priceCents,
  );
}
