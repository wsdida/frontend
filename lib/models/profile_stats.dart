// frontend/lib/models/profile_stats.dart
class ProfileStats {
  final int userId;
  final int podcastCount;
  final int episodeCount;
  final int favoriteCount;
  final int playlistCount;
  final int listeningTime; // 单位：秒
  final int subscriptionCount;

  ProfileStats({
    required this.userId,
    required this.podcastCount,
    required this.episodeCount,
    required this.favoriteCount,
    required this.playlistCount,
    required this.listeningTime,
    required this.subscriptionCount,
  });

  factory ProfileStats.fromJson(Map<String, dynamic> json) {
    return ProfileStats(
      userId: json['userId'] as int? ?? 0,
      podcastCount: json['podcastCount'] as int? ?? 0,
      episodeCount: json['episodeCount'] as int? ?? 0,
      favoriteCount: json['favoriteCount'] as int? ?? 0,
      playlistCount: json['playlistCount'] as int? ?? 0,
      listeningTime: json['listeningTime'] as int? ?? 0,
      subscriptionCount: json['subscriptionCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'podcastCount': podcastCount,
      'episodeCount': episodeCount,
      'favoriteCount': favoriteCount,
      'playlistCount': playlistCount,
      'listeningTime': listeningTime,
      'subscriptionCount': subscriptionCount,
    };
  }

  // 格式化收听时间
  String get formattedListeningTime {
    final hours = listeningTime ~/ 3600;
    final minutes = (listeningTime % 3600) ~/ 60;
    if (hours > 0) {
      return '$hours小时$minutes分钟';
    } else {
      return '$minutes分钟';
    }
  }
}