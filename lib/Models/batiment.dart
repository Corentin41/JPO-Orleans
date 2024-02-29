class Batiment {
  final int id;
  final String name;
  final String lat;
  final String lng;

  const Batiment({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng
  });

  factory Batiment.fromJson(Map<String, dynamic> json) {
    return Batiment(
      id: json['id'] as int,
      name: json['name'] as String,
      lat: json['lat'] as String,
      lng: json['lng'] as String,
    );
  }

}