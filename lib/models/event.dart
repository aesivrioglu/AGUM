class Event {
  final int id;
  final String name;
  final String description;
  final String dateTime;

  const Event({
    required this.id,
    required this.name,
    required this.description,
    required this.dateTime,
  });

  factory Event.fromJson(Map<String, dynamic> json) {
    return Event(
      id: int.tryParse(json['event_id'].toString()) ?? 0,
      name: (json['event_name'] as String?) ?? '',
      description: (json['description'] as String?) ?? '',
      dateTime: (json['data_time'] as String?) ?? '',
    );
  }
}
