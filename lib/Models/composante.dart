class Composante {
  final int id;
  final String campus;
  final String shortName;
  final String fullName;
  final String greeting;
  final String description;
  final List<String> tags;
  final String color;
  final String pictures;
  final Map<String,String> heroHeading;
  final Map<String,int> slogans;
  final List<Map<String,String>> features;

  const Composante({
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

  factory Composante.fromJson(Map<String, dynamic> json) {
    return Composante(
      id: json['id'] as int,
      campus: json['campus'] as String,
      shortName: json['shortName'] as String,
      fullName: json['fullName'] as String,
      greeting: json['greeting'] as String,
      description: json['description'] as String,
      tags: json['tags'] as List<String>,
      color: json['color'] as String,
      pictures: json['pictures'] as String,
      heroHeading: json['heroHeading'] as Map<String,String>,
      slogans: json['slogans'] as Map<String,int>,
      features: json['features'] as List<Map<String,String>>,
    );
  }

}