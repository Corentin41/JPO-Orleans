class BatimentModel {
  final int id;
  final String name;
  final String lat;
  final String lng;

  const BatimentModel({
    required this.id,
    required this.name,
    required this.lat,
    required this.lng,
  });

  factory BatimentModel.fromJson(Map<String, dynamic> json) {
    return BatimentModel(
        id: json['id'] as int,
        name: json['name'] as String,
        lat: json['lat'] as String,
        lng: json['lng'] as String
    );
  }

}