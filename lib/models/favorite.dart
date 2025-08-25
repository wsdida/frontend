// frontend/lib/models/favorite.dart
import 'episode.dart';

class Favorite {
  final int id;
  final int userId;
  final Episode episode;
  final DateTime createdAt;

  Favorite({
    required this.id,
    required this.userId,
    required this.episode,
    required this.createdAt,
  });

  factory Favorite.fromJson(Map<String, dynamic> json) {
    return Favorite(
      id: json['id'] as int,
      userId: json['userId'] as int,
      episode: Episode.fromJson(json['episode'] as Map<String, dynamic>),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'episode': episode.toJson(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}