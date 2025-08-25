import 'episode.dart';

class PlayerState {
  final int? episodeId;
  final int progress;
  final int? duration;
  final bool isPlaying;
  final bool isBuffering;
  final double volume;
  final double speed;
  final String? repeatMode; // off, one, all
  final String? errorMessage;
  final String? equalizer;
  final String? quality;
  final List<Episode> playlist; // 播放列表
  final int playlistIndex; // 当前播放索引
  final String? playlistName; // 播放列表名称
  final bool isShuffle; // 是否随机播放

  PlayerState({
    this.episodeId,
    required this.progress,
    this.duration,
    required this.isPlaying,
    required this.isBuffering,
    this.equalizer,
    this.quality,
    this.volume = 1.0,
    this.speed = 1.0,
    this.repeatMode = 'off',
    this.errorMessage,
    this.playlist = const [],
    this.playlistIndex = 0,
    this.playlistName,
    this.isShuffle = false,
  });

  PlayerState copyWith({
    int? episodeId,
    int? progress,
    int? duration,
    bool? isPlaying,
    bool? isBuffering,
    String? equalizer,
    String? quality,
    double? volume,
    double? speed,
    String? repeatMode,
    String? errorMessage,
    List<Episode>? playlist,
    int? playlistIndex,
    String? playlistName,
    bool? isShuffle,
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
      quality: quality ?? this.quality,
      errorMessage: errorMessage ?? this.errorMessage,
      playlist: playlist ?? this.playlist,
      playlistIndex: playlistIndex ?? this.playlistIndex,
      playlistName: playlistName ?? this.playlistName,
      isShuffle: isShuffle ?? this.isShuffle,
    );
  }

  factory PlayerState.initial() {
    return PlayerState(
      progress: 0,
      isPlaying: false,
      isBuffering: false,
      volume: 1.0,
      speed: 1.0,
      repeatMode: 'off',
      playlist: [],
      playlistIndex: 0,
      isShuffle: false,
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
      'equalizer': equalizer,
      'quality': quality,
      'playlist': playlist.map((e) => e.toJson()).toList(),
      'playlistIndex': playlistIndex,
      'playlistName': playlistName,
      'isShuffle': isShuffle,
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
      equalizer: json['equalizer'] as String?,
      quality: json['quality'] as String?,
      playlist: (json['playlist'] as List?)
          ?.map((item) => Episode.fromJson(item as Map<String, dynamic>))
          .toList() ?? [],
      playlistIndex: json['playlistIndex'] as int? ?? 0,
      playlistName: json['playlistName'] as String?,
      isShuffle: json['isShuffle'] as bool? ?? false,
    );
  }

  Episode? get currentEpisode {
    if (playlist.isEmpty || playlistIndex >= playlist.length || playlistIndex < 0) {
      return null;
    }
    return playlist[playlistIndex];
  }

  bool get hasNext {
    if (playlist.isEmpty) return false;

    switch (repeatMode) {
      case 'off':
        return playlistIndex < playlist.length - 1;
      case 'one':
        return true; // 单曲循环总是有下一首（自己）
      case 'all':
        return true; // 列表循环总是有下一首
      default:
        return playlistIndex < playlist.length - 1;
    }
  }

  bool get hasPrevious {
    if (playlist.isEmpty) return false;

    switch (repeatMode) {
      case 'off':
        return playlistIndex > 0;
      case 'one':
        return true; // 单曲循环总是有上一首（自己）
      case 'all':
        return true; // 列表循环总是有上一首
      default:
        return playlistIndex > 0;
    }
  }
}