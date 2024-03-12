class ComposanteModel {
  final int id;
  final List<dynamic> campus;
  final String shortName;
  final String fullName;
  final String greeting;
  final String description;
  final List<dynamic> tags;
  final String color;
  final List<dynamic> pictures;
  final Map<String,dynamic> heroHeading;
  final List<dynamic> slogans;
  final List<dynamic> features;

  const ComposanteModel({
    required this.id,
    required this.campus,
    required this.shortName,
    required this.fullName,
    required this.greeting,
    required this.description,
    required this.tags,
    required this.color,
    required this.pictures,
    required this.heroHeading,
    required this.slogans,
    required this.features
  });

  factory ComposanteModel.fromJson(Map<String, dynamic> json) {
    return ComposanteModel(
      id: json['id'] as int,
      campus: json['campus'] as List<dynamic>,
      shortName: json['shortName'] as String,
      fullName: json['fullName'] as String,
      greeting: json['greeting'] as String,
      description: json['description'] as String,
      tags: json['tags'] as List<dynamic>,
      color: json['color'] as String,
      pictures: json['pictures'] as List<dynamic>,
      heroHeading: json['heroHeading'] as Map<String,dynamic>,
      slogans: json['slogans'] as List<dynamic>,
      features: json['features'] as List<dynamic>,
    );
  }

}