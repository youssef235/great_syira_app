class FavoriteLocation {
  final String id;
  final String name;
  final double latitude;
  final double longitude;
  final DateTime savedAt;

  FavoriteLocation({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.savedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'latitude': latitude,
      'longitude': longitude,
      'savedAt': savedAt.toIso8601String(),
    };
  }

  factory FavoriteLocation.fromMap(Map<String, dynamic> map) {
    return FavoriteLocation(
      id: map['id'],
      name: map['name'],
      latitude: map['latitude'],
      longitude: map['longitude'],
      savedAt: DateTime.parse(map['savedAt']),
    );
  }
}