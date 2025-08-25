// frontend/lib/models/episode.dart
// 确保 Episode 模型正确处理所有字段

class Episode {
  final int id;
  final int podcastId;
  final String title;
  final String? description;
  final String audioUrl;
  final int? audioLength;
  final String? audioType;
  final int? duration;
  final String guid;
  final String? linkUrl;
  final bool? explicit;
  final DateTime? publishDate;
  final int? season;
  final int? episodeNumber;
  final String? episodeType;
  final bool? isFavorite;
  final bool? isPlayed;
  final int? playProgress;
  final String? imageUrl;
  final String? podcastTitle;
  final String? podcastAuthor;
  final String? podcastImageUrl;
  final DateTime createdAt;

  Episode({
    required this.id,
    required this.podcastId,
    required this.title,
    this.description,
    required this.audioUrl,
    this.audioLength,
    this.audioType,
    this.duration,
    required this.guid,
    required this.linkUrl,
    this.explicit,
    this.publishDate,
    this.season,
    this.episodeNumber,
    this.episodeType,
    this.isFavorite,
    this.isPlayed,
    this.playProgress,
    this.imageUrl,
    this.podcastTitle,
    this.podcastAuthor,
    this.podcastImageUrl,
    required this.createdAt,
  });

  factory Episode.fromJson(Map<String, dynamic> json) {
    return Episode(
      id: (json['id'] as num).toInt(),
      podcastId: (json['podcastId'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String?,
      audioUrl: json['audioUrl']?.toString()?.trim() ?? '',
      audioLength: json['audioLength'] != null ? (json['audioLength'] as num).toInt() : null,
      audioType: json['audioType'] as String?,
      duration: json['duration'] != null ? (json['duration'] as num).toInt() : null,
      guid: json['guid'] as String,
      linkUrl: json['linkUrl'] as String?,
      explicit: json['explicit'] as bool?,
      publishDate: json['publishDate'] != null
          ? DateTime.parse(json['publishDate'] as String)
          : null,
      season: json['season'] != null ? (json['season'] as num).toInt() : null,
      episodeNumber: json['episodeNumber'] != null ? (json['episodeNumber'] as num).toInt() : null,
      episodeType: json['episodeType'] as String?,
      isFavorite: json['isFavorite'] as bool?,
      isPlayed: json['isPlayed'] as bool?,
      playProgress: json['playProgress'] != null ? (json['playProgress'] as num).toInt() : null,
      imageUrl: json['imageUrl']?.toString()?.trim(),
      podcastTitle: json['podcastTitle'] as String?,
      podcastAuthor: json['podcastAuthor'] as String?,
      podcastImageUrl: json['podcastImageUrl']?.toString()?.trim(),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'podcastId': podcastId,
      'title': title,
      'description': description,
      'audioUrl': audioUrl,
      'audioLength': audioLength,
      'audioType': audioType,
      'duration': duration,
      'guid': guid,
      'linkUrl': linkUrl,
      'explicit': explicit,
      'publishDate': publishDate?.toIso8601String(),
      'season': season,
      'episodeNumber': episodeNumber,
      'episodeType': episodeType,
      'isFavorite': isFavorite,
      'isPlayed': isPlayed,
      'playProgress': playProgress,
      'imageUrl': imageUrl,
      'podcastTitle': podcastTitle,
      'podcastAuthor': podcastAuthor,
      'podcastImageUrl': podcastImageUrl,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}