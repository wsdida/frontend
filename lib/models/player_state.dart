// frontend/lib/models/player_state.dart
// 确保 PlayerState 包含 repeatMode 字段

class PlayerState {
  final int? episodeId;
  final int progress;
  final int? duration;
  final bool isPlaying;
  final bool isBuffering;
  final double volume;
  final double speed;
  final String? repeatMode ; // 添加 repeatMode 字段
  final String? errorMessage;
  final String? equalizer; // 新增字段
  final String? quality; // 新增字段

  PlayerState({
    this.episodeId,
    required this.progress,
    this.duration,
    required this.isPlaying,
    required this.isBuffering,
    this.equalizer, // 新增参数
    this.quality, // 新增参数
    this.volume = 1.0,
    this.speed = 1.0,
    this.repeatMode = 'off', // 默认关闭
    this.errorMessage,
  });

  PlayerState copyWith({
    int? episodeId,
    int? progress,
    int? duration,
    bool? isPlaying,
    bool? isBuffering,
    String? equalizer, // 新增参数
    double? volume,
    double? speed,
    String? repeatMode,
    String? errorMessage,
    String? quality, // 新增参数
  }) {
    return PlayerState(
      episodeId: episodeId ?? this.episodeId,
      progress: progress ?? this.progress,
      duration: duration ?? this.duration,
      isPlaying: isPlaying ?? this.isPlaying,
      isBuffering: isBuffering ?? this.isBuffering,
      volume: volume ?? this.volume,
      speed: speed ?? this.speed,
      repeatMode: repeatMode ?? this.repeatMode,
      equalizer: equalizer ?? this.equalizer,
      quality: quality ?? this.quality, // 新增赋值
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  factory PlayerState.initial() {
    return PlayerState(
      progress: 0,
      isPlaying: false,
      isBuffering: false,
      volume: 1.0,
      speed: 1.0,
      repeatMode: 'off', // 默认关闭
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'episodeId': episodeId,
      'progress': progress,
      'duration': duration,
      'isPlaying': isPlaying,
      'isBuffering': isBuffering,
      'volume': volume,
      'speed': speed,
      'repeatMode': repeatMode,
      'errorMessage': errorMessage,
    };
  }

  factory PlayerState.fromJson(Map<String, dynamic> json) {
    return PlayerState(
      episodeId: json['episodeId'] as int?,
      progress: json['progress'] as int? ?? 0,
      duration: json['duration'] as int?,
      isPlaying: json['isPlaying'] as bool? ?? false,
      isBuffering: json['isBuffering'] as bool? ?? false,
      volume: (json['volume'] as num?)?.toDouble() ?? 1.0,
      speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
      repeatMode: json['repeatMode'] as String? ?? 'off',
      errorMessage: json['errorMessage'] as String?,
    );
  }
}