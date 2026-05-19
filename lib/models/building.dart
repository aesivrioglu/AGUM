class Building {
  final int id;
  final String name;
  final String imageUrl;
  final String type;
  final List<String> classNames;

  const Building({
    required this.id,
    required this.name,
    required this.imageUrl,
    required this.type,
    required this.classNames,
  });

  factory Building.fromJson(Map<String, dynamic> json) {
    return Building(
      id: (json['buildingId'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String?) ?? '',
      imageUrl: (json['imageURL'] as String?) ?? '',
      type: (json['type'] as String?) ?? '',
      classNames: List<String>.from(
          (json['classNames'] as List?)?.map((e) => e.toString()) ?? []),
    );
  }
}
