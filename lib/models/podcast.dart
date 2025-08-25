// frontend/lib/models/podcast.dart
import 'category.dart';

class Podcast {
  final int id;
  final String title;
  final String? description;
  final String? author;
  final String? imageUrl;
  final String rssUrl;
  final String? websiteUrl;
  final String? language;
  final bool? explicit;
  final Category? category;
  final int? subscriberCount;
  final int? episodeCount;
  final double? rating;
  final bool? isSubscribed;
  final DateTime? lastSync;
  final DateTime createdAt;

  Podcast({
    required this.id,
    required this.title,
    this.description,
    this.author,
    this.imageUrl,
    required this.rssUrl,
    this.websiteUrl,
    this.language,
    this.explicit,
    this.category,
    this.subscriberCount,
    this.episodeCount,
    this.rating,
    this.isSubscribed,
    this.lastSync,
    required this.createdAt,
  });

  factory Podcast.fromJson(Map<String, dynamic> json) {
    return Podcast(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String?,
      author: json['author'] as String?,
      imageUrl: json['imageUrl'] as String?,
      rssUrl: json['rssUrl'] as String,
      websiteUrl: json['websiteUrl'] as String?,
      language: json['language'] as String?,
      explicit: json['explicit'] as bool?,
      category: json['category'] != null
          ? Category.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      subscriberCount: json['subscriberCount'] as int?,
      episodeCount: json['episodeCount'] as int?,
      rating: (json['rating'] as num?)?.toDouble(),
      isSubscribed: json['isSubscribed'] as bool?,
      lastSync: json['lastSync'] != null
          ? DateTime.parse(json['lastSync'] as String)
          : null,
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'author': author,
      'imageUrl': imageUrl,
      'rssUrl': rssUrl,
      'websiteUrl': websiteUrl,
      'language': language,
      'explicit': explicit,
      'category': category?.toJson(),
      'subscriberCount': subscriberCount,
      'episodeCount': episodeCount,
      'rating': rating,
      'isSubscribed': isSubscribed,
      'lastSync': lastSync?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }
}