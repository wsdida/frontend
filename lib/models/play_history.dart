// frontend/lib/models/play_history.dart
import '../models/episode.dart';

class PlayHistory {
  final int id;
  final int userId;
  final Episode episode;
  final int progress;
  final int? duration;
  final bool isCompleted;
  final DateTime playedAt;
  final DateTime createdAt;

  PlayHistory({
    required this.id,
    required this.userId,
    required this.episode,
    required this.progress,
    this.duration,
    required this.isCompleted,
    required this.playedAt,
    required this.createdAt,
  });

  factory PlayHistory.fromJson(Map<String, dynamic> json) {
    return PlayHistory(
      id: json['id'] as int,
      userId: json['userId'] as int,
      episode: Episode.fromJson(json['episode'] as Map<String, dynamic>),
      progress: json['progress'] as int,
      duration: json['duration'] as int?,
      isCompleted: json['isCompleted'] as bool? ?? false,
      playedAt: DateTime.parse(json['playedAt'] as String),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'episode': episode.toJson(),
      'progress': progress,
      'duration': duration,
      'isCompleted': isCompleted,
      'playedAt': playedAt.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // 获取播客标题的便捷方法
  String get podcastTitle => episode.podcastTitle ?? '未知播客';

  // 获取播放进度百分比
  double get progressPercent =>
      duration != null && duration! > 0 ? progress / duration! : 0.0;

  // 格式化播放时间
  String get formattedProgress => _formatSeconds(progress);

  // 格式化总时长
  String get formattedDuration =>
      duration != null ? _formatSeconds(duration!) : '--:--';

  // 格式化秒数为 MM:SS 或 HH:MM:SS
  String _formatSeconds(int seconds) {
    final Duration duration = Duration(seconds: seconds);
    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final secs = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(secs)}';
    } else {
      return '${twoDigits(minutes)}:${twoDigits(secs)}';
    }
  }
}