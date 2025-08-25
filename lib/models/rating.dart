// frontend/lib/models/rating.dart
class Rating {
  final int id;
  final int userId;
  final int podcastId;
  final int rating;
  final String? review;
  final DateTime createdAt;

  Rating({
    required this.id,
    required this.userId,
    required this.podcastId,
    required this.rating,
    this.review,
    required this.createdAt,
  });

  factory Rating.fromJson(Map<String, dynamic> json) {
    return Rating(
      id: json['id'] as int,
      userId: json['userId'] as int,
      podcastId: json['podcastId'] as int,
      rating: json['rating'] as int,
      review: json['review'] as String?,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'podcastId': podcastId,
      'rating': rating,
      'review': review,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}