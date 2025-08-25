// frontend/lib/models/playlist.dart
import 'package:podcast_frontend/models/playlist_item.dart';

import 'playlist.dart';

class Playlist {
  final int id;
  final int userId;
  final String name;
  final String? description;
  final bool isPublic;
  final int playCount;
  final int itemsCount;
  final List<PlaylistItem> items;
  final DateTime createdAt;
  final DateTime updatedAt;

  Playlist({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.isPublic,
    required this.playCount,
    required this.itemsCount,
    required this.items,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['id'] as int,
      userId: json['userId'] as int,
      name: json['name'] as String,
      description: json['description'] as String?,
      isPublic: json['isPublic'] as bool? ?? false,
      playCount: json['playCount'] as int? ?? 0,
      itemsCount: json['itemsCount'] as int? ?? 0,
      items: (json['items'] as List?)
          ?.map((item) => PlaylistItem.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'isPublic': isPublic,
      'playCount': playCount,
      'itemsCount': itemsCount,
      'items': items.map((e) => e.toJson()).toList(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}