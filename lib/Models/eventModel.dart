class EventModel {
  final String type;
  final String description;
  final int id;
  final Map<String, dynamic> where;
  final String composante;
  final String title;
  final List<dynamic> time;
  final List<dynamic> images;
  final List<dynamic> tags;
  final List<dynamic> speaker;

  const EventModel({
    required this.type,
    required this.description,
    required this.id,
    required this.where,
    required this.composante,
    required this.title,
    required this.time,
    required this.images,
    required this.tags,
    required this.speaker
  });

  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      type: json['type'] as String,
      description: json['description'] as String,
      id: json['id'] as int,
      where: json['where'] as Map<String, dynamic>,
      composante: json['composante'] as String,
      title: json['title'] as String,
      time: json['time'] as List<dynamic>,
      images: json['images'] as List<dynamic>,
      tags: json['tags'] as List<dynamic>,
      speaker: json['speaker'] as List<dynamic>
    );
  }

}