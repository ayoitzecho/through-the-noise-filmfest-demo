class EventType {
  final String id;
  final String name;

  const EventType({required this.id, required this.name});

  factory EventType.fromJson(Map<String, dynamic> json) =>
      EventType(id: json['id'] as String, name: json['name'] as String);
}
