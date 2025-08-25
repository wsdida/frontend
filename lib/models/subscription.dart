// frontend/lib/models/subscription.dart
import 'podcast.dart';

class Subscription {
  final int id;
  final int userId;
  final Podcast podcast;
  final bool isActive;
  final DateTime createdAt;

  Subscription({
    required this.id,
    required this.userId,
    required this.podcast,
    required this.isActive,
    required this.createdAt,
  });

  factory Subscription.fromJson(Map<String, dynamic> json) {
    return Subscription(
      id: json['id'] as int,
      userId: json['userId'] as int,
      podcast: Podcast.fromJson(json['podcast'] as Map<String, dynamic>),
      isActive: json['isActive'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'podcast': podcast.toJson(),
      'isActive': isActive,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}