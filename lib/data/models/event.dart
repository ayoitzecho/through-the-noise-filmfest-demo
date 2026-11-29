import 'event_type.dart';
import 'location.dart';
import 'screening.dart';

class Event {
  final String id;
  final String name;
  final String? description;
  final DateTime startsAt;
  final String locationId;
  final String eventTypeId;
  final Location? location;
  final EventType? eventType;
  final Screening? screening;

  /// The cheapest seat at the event's location, in cents. Null until the
  /// repository fills it in, or if no seat there has a price.
  final int? minPriceCents;

  const Event({
    required this.id,
    required this.name,
    required this.startsAt,
    required this.locationId,
    required this.eventTypeId,
    this.description,
    this.location,
    this.eventType,
    this.screening,
    this.minPriceCents,
  });

  /// An event is a movie if it has a screening attached.
  bool get isMovie => screening != null;

  Event withScreening(Screening? screening) => Event(
    id: id,
    name: name,
    description: description,
    startsAt: startsAt,
    locationId: locationId,
    eventTypeId: eventTypeId,
    location: location,
    eventType: eventType,
    screening: screening,
    minPriceCents: minPriceCents,
  );

  Event withMinPrice(int? minPriceCents) => Event(
    id: id,
    name: name,
    description: description,
    startsAt: startsAt,
    locationId: locationId,
    eventTypeId: eventTypeId,
    location: location,
    eventType: eventType,
    screening: screening,
    minPriceCents: minPriceCents,
  );

  factory Event.fromJson(Map<String, dynamic> json) {
    // PostgREST returns an embedded relation as an object or a list,
    // depending on which table holds the foreign key. Accept both.
    final s = json['screening'];
    final screeningJson = s is List ? (s.isEmpty ? null : s.first) : s;

    return Event(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String?,
      startsAt: DateTime.parse(json['starts_at'] as String),
      locationId: json['location_id'] as String,
      eventTypeId: json['event_type_id'] as String,
      location: json['location'] == null
          ? null
          : Location.fromJson(json['location'] as Map<String, dynamic>),
      eventType: json['event_type'] == null
          ? null
          : EventType.fromJson(json['event_type'] as Map<String, dynamic>),
      screening: screeningJson == null
          ? null
          : Screening.fromJson(screeningJson as Map<String, dynamic>),
    );
  }
}
