class SavedPlace {
  const SavedPlace({
    required this.id,
    required this.userId,
    required this.name,
    required this.lat,
    required this.lng,
    required this.radiusM,
  });

  final String id;
  final String userId;
  final String name;
  final double lat;
  final double lng;
  final int radiusM;

  factory SavedPlace.fromJson(Map<String, dynamic> json) {
    return SavedPlace(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      lat: (json['lat'] as num).toDouble(),
      lng: (json['lng'] as num).toDouble(),
      radiusM: (json['radius_m'] as num?)?.toInt() ?? 150,
    );
  }
}
