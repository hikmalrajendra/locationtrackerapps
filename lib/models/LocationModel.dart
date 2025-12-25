class LocationModel {
  final int? id;
  final double latitude;
  final double longitude;
  final String createdAt;
  final String? address;

  LocationModel({
    this.id,
    required this.latitude,
    required this.longitude,
    required this.createdAt,
    this.address,
  });

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'latitude': latitude,
      'longitude': longitude,
      'createdAt': createdAt,
      'address': address,
    };
    if (id != null) map['id'] = id;
    return map;
  }

  factory LocationModel.fromMap(Map<String, dynamic> map) {
    return LocationModel(
      id: map['id'] as int?,
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      createdAt: map['createdAt'] as String,
      address: map['address'] as String?,
    );
  }
}