// frontend/lib/models/playlist_item.dart
import 'episode.dart';

class PlaylistItem {
  final int id;
  final int playlistId;
  final Episode episode;
  final int sortOrder;
  final DateTime addedAt;

  PlaylistItem({
    required this.id,
    required this.playlistId,
    required this.episode,
    required this.sortOrder,
    required this.addedAt,
  });

  factory PlaylistItem.fromJson(Map<String, dynamic> json) {
    return PlaylistItem(
      id: json['id'] as int,
      playlistId: json['playlistId'] as int,
      episode: Episode.fromJson(json['episode'] as Map<String, dynamic>),
      sortOrder: json['sortOrder'] as int,
      addedAt: DateTime.parse(json['addedAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'playlistId': playlistId,
      'episode': episode.toJson(),
      'sortOrder': sortOrder,
      'addedAt': addedAt.toIso8601String(),
    };
  }
}