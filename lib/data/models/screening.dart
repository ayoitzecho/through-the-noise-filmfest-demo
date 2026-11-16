/// Film details for an event that is a screening. Maps to `public.screening`.
class Screening {
  const Screening({
    required this.id,
    required this.eventId,
    required this.director,
    required this.genre,
    required this.runtimeMin,
    required this.imageUrl,
  });

  final String id;
  final String eventId;
  final String director;
  final String genre;
  final int runtimeMin;
  final String imageUrl;

  factory Screening.fromJson(Map<String, dynamic> json) => Screening(
    id: json['id'] as String,
    eventId: json['event_id'] as String,
    director: json['director'] as String,
    genre: json['genre'] as String,
    runtimeMin: json['runtime_min'] as int,
    imageUrl: json['image_url'] as String,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'event_id': eventId,
    'director': director,
    'genre': genre,
    'runtime_min': runtimeMin,
    'image_url': imageUrl,
  };

  @override
  bool operator ==(Object other) =>
      other is Screening &&
      other.id == id &&
      other.eventId == eventId &&
      other.director == director &&
      other.genre == genre &&
      other.runtimeMin == runtimeMin &&
      other.imageUrl == imageUrl;

  @override
  int get hashCode =>
      Object.hash(id, eventId, director, genre, runtimeMin, imageUrl);
}
