// frontend/lib/providers/player_provider.dart
// 修复loadCurrentPodcastEpisodes方法，使用正确的服务和参数

import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart' hide PlayerState;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/player_state.dart';
import '../models/episode.dart';
import '../services/player_service.dart';
import '../services/episode_service.dart';
import '../services/api_service.dart';

import 'dart:math';

class PlayerProvider extends ChangeNotifier {
  final PlayerService _playerService;
  final AudioPlayer _audioPlayer = AudioPlayer();
  final EpisodeService _episodeService = EpisodeService();

  PlayerState _state = PlayerState.initial();
  List<Episode> _shuffledPlaylist = []; // 随机播放列表
  List<Episode> _currentPodcastEpisodes = []; // 当前播客的所有剧集
  Map<int, List<Episode>> _podcastEpisodesCache = {}; // 播客剧集缓存，key为podcastId
  bool _isLoadingPodcastEpisodes = false;
  Random _random = Random();

  PlayerProvider() : _playerService = PlayerService() {
    _setupAudioPlayer();
  }

  PlayerState get state => _state;
  Episode? get currentEpisode => _state.currentEpisode;
  bool get hasEpisode => _state.currentEpisode != null;
  bool get hasNext => _state.hasNext;
  bool get hasPrevious => _state.hasPrevious;
  List<Episode> get playlist => _state.playlist;
  int get playlistIndex => _state.playlistIndex;
  bool get hasPlaylist => _state.playlist.isNotEmpty;
  Episode? _currentEpisode;
  bool get isLoadingPodcastEpisodes => _isLoadingPodcastEpisodes;
  List<Episode> get currentPodcastEpisodes => _currentPodcastEpisodes;


  // 添加 progressPercent getter
  double get progressPercent =>
      _state.duration != null && _state.duration! > 0
          ? _state.progress / _state.duration!
          : 0.0;

  void _setupAudioPlayer() {
    _audioPlayer.playerStateStream.listen((playerState) {
      _state = _state.copyWith(
        isPlaying: playerState.playing,
        isBuffering: playerState.processingState == ProcessingState.buffering,
      );
      notifyListeners();
    });

    _audioPlayer.positionStream.listen((position) {
      _state = _state.copyWith(
        progress: position.inSeconds,
      );
      notifyListeners();
    });

    _audioPlayer.durationStream.listen((duration) {
      _state = _state.copyWith(
        duration: duration?.inSeconds,
      );
      notifyListeners();
    });
  }


  // 播放单个单集
  Future<void> playEpisode(Episode episode) async {
    try {
      _state = _state.copyWith(
        episodeId: episode.id,
        progress: 0,
        isPlaying: true,
        isBuffering: true,
        playlist: [episode], // 创建只包含当前单集的播放列表
        playlistIndex: 0,
        playlistName: '当前单集',
      );
      notifyListeners();

      if (episode.audioUrl != null) {
        await _audioPlayer.setUrl(episode.audioUrl!);
        await _audioPlayer.play();
      } else {
        throw Exception('音频URL为空');
      }

      // 通知后端开始播放
      await _playerService.startPlay(episode.id);
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  // 播放播放列表
  Future<void> playPlaylist(List<Episode> episodes, {int startIndex = 0, String? playlistName}) async {
    if (episodes.isEmpty) {
      _state = _state.copyWith(errorMessage: '播放列表为空');
      notifyListeners();
      return;
    }

    try {
      final startEpisode = episodes[startIndex];

      _state = _state.copyWith(
        episodeId: startEpisode.id,
        progress: 0,
        isPlaying: true,
        isBuffering: true,
        playlist: episodes,
        playlistIndex: startIndex,
        playlistName: playlistName ?? '播放列表',
      );

      // 如果启用了随机播放，生成随机播放列表
      if (_state.isShuffle) {
        _generateShuffledPlaylist();
      }

      notifyListeners();

      if (startEpisode.audioUrl != null) {
        await _audioPlayer.setUrl(startEpisode.audioUrl!);
        await _audioPlayer.play();
      } else {
        throw Exception('音频URL为空');
      }

      // 通知后端开始播放
      await _playerService.startPlay(startEpisode.id);
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  // 播放/暂停
  Future<void> togglePlay() async {
    try {
      if (_state.isPlaying) {
        await _audioPlayer.pause();
        _state = _state.copyWith(isPlaying: false);
      } else {
        await _audioPlayer.play();
        _state = _state.copyWith(isPlaying: true);
      }
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  // 跳转到播放列表指定位置
  Future<void> jumpToPlaylistIndex(int index) async {
    if (index < 0 || index >= _state.playlist.length) {
      _state = _state.copyWith(errorMessage: '索引超出范围');
      notifyListeners();
      return;
    }

    try {
      Episode episode;

      // 如果启用了随机播放，使用随机播放列表
      if (_state.isShuffle && _shuffledPlaylist.isNotEmpty) {
        episode = _shuffledPlaylist[index];
      } else {
        episode = _state.playlist[index];
      }

      _state = _state.copyWith(
        episodeId: episode.id,
        progress: 0,
        playlistIndex: index,
        isBuffering: true,
      );
      notifyListeners();

      await _audioPlayer.stop();
      if (episode.audioUrl != null) {
        await _audioPlayer.setUrl(episode.audioUrl!);
        await _audioPlayer.play();
      } else {
        throw Exception('音频URL为空');
      }

      // 通知后端开始播放
      await _playerService.startPlay(episode.id);
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  // 清空播放列表
  void clearPlaylist() {
    _state = _state.copyWith(
      playlist: [],
      playlistIndex: 0,
      playlistName: null,
      episodeId: null,
    );
    _shuffledPlaylist = [];
    notifyListeners();
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  // 保存播客剧集到本地缓存
  Future<void> _savePodcastEpisodesToCache(int podcastId, List<Episode> episodes) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final episodesJson = episodes.map((e) => e.toJson()).toList();
      await prefs.setString('podcast_episodes_$podcastId', jsonEncode(episodesJson));
      await prefs.setInt('podcast_episodes_cache_time_$podcastId', DateTime.now().millisecondsSinceEpoch);
    } catch (e) {
      debugPrint('保存播客剧集到缓存失败: $e');
    }
  }

  // 从本地缓存加载播客剧集
  Future<void> _loadPodcastEpisodesFromCache(int podcastId) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheTime = prefs.getInt('podcast_episodes_cache_time_$podcastId') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;

      // 检查缓存是否过期（缓存有效期为1天）
      if (now - cacheTime > 24 * 60 * 60 * 1000) {
        return;
      }

      final episodesJsonString = prefs.getString('podcast_episodes_$podcastId');
      if (episodesJsonString != null) {
        final episodesJson = jsonDecode(episodesJsonString) as List;
        _currentPodcastEpisodes = episodesJson
            .map((e) => Episode.fromJson(e as Map<String, dynamic>))
            .toList();
        _podcastEpisodesCache[podcastId] = _currentPodcastEpisodes;
      }
    } catch (e) {
      debugPrint('从缓存加载播客剧集失败: $e');
    }
  }

  // 清除过期的缓存
  Future<void> _clearExpiredCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      final now = DateTime.now().millisecondsSinceEpoch;

      for (final key in keys) {
        if (key.startsWith('podcast_episodes_cache_time_')) {
          final cacheTime = prefs.getInt(key) ?? 0;
          if (now - cacheTime > 24 * 60 * 60 * 1000) {
            final podcastId = int.parse(key.replaceAll('podcast_episodes_cache_time_', ''));
            await prefs.remove('podcast_episodes_$podcastId');
            await prefs.remove(key);
          }
        }
      }
    } catch (e) {
      debugPrint('清除过期缓存失败: $e');
    }
  }



  // 获取错误消息
  String? get errorMessage => _state.errorMessage;

  // 设置状态并通知监听者
  void setState(PlayerState Function(PlayerState) updates) {
    _state = updates(_state);
    notifyListeners();
  }

  // 加载当前播客的所有剧集（带缓存机制）
  Future<void> loadCurrentPodcastEpisodes() async {
    if (_state.currentEpisode == null) return;

    final podcastId = _state.currentEpisode!.podcastId;
    if (podcastId == null) return;

    // 检查缓存中是否有该播客的剧集
    if (_podcastEpisodesCache.containsKey(podcastId)) {
      _currentPodcastEpisodes = _podcastEpisodesCache[podcastId]!;
      notifyListeners();
      return;
    }

    _isLoadingPodcastEpisodes = true;
    notifyListeners();

    try {
      final result = await _episodeService.getPodcastEpisodes(podcastId: podcastId);
      _currentPodcastEpisodes = result.content;
      
      // 缓存到内存和本地存储
      _podcastEpisodesCache[podcastId] = result.content;
      _savePodcastEpisodesToCache(podcastId, result.content);
    } catch (e) {
      debugPrint('加载播客剧集失败: $e');
      
      // 尝试从本地缓存加载
      await _loadPodcastEpisodesFromCache(podcastId);
    } finally {
      _isLoadingPodcastEpisodes = false;
      notifyListeners();
    }
  }

  // 设置播放列表
  void setPlaylist(List<Episode> episodes, int currentIndex) {
    if (episodes.isEmpty || currentIndex < 0 || currentIndex >= episodes.length) {
      return;
    }
    
    final currentEpisode = episodes[currentIndex];
    _state = _state.copyWith(
      playlist: episodes,
      playlistIndex: currentIndex,
      playlistName: currentEpisode.podcastTitle ?? '播客剧集',
      episodeId: currentEpisode.id,
    );
    notifyListeners();
  }

  // 初始化单集播放列表
  void initializeSingleEpisodePlaylist(Episode episode) {
    _state = _state.copyWith(
      playlist: [episode],
      playlistIndex: 0,
      playlistName: episode.podcastTitle ?? '当前单集',
    );
    notifyListeners();
  }

  // 清除错误消息
  void clearErrorMessage() {
    _state = _state.copyWith(errorMessage: null);
    notifyListeners();
  }

  // 设置当前剧集
  void setCurrentEpisode(Episode episode) {
    _currentEpisode = episode;
    _state = _state.copyWith(
      episodeId: episode.id,
      progress: 0,
      isBuffering: true,
      isPlaying: false,
      errorMessage: null,
    );
    notifyListeners();
  }

  // 更新播放进度
  void updateProgress(Duration position, Duration duration) {
    _state = _state.copyWith(
      progress: position.inSeconds,
      duration: duration.inSeconds,
    );
    notifyListeners();
  }

  // 播放
  Future<void> play() async {
    try {
      if (_currentEpisode?.audioUrl != null) {
        await _audioPlayer.setUrl(_currentEpisode!.audioUrl!);
        await _audioPlayer.play();
        _state = _state.copyWith(isPlaying: true, isBuffering: false, errorMessage: null);
        await _playerService.startPlay(_currentEpisode!.id);
        debugPrint('Playing: ${_currentEpisode!.title}');
      } else {
        throw Exception('无有效音频URL');
      }
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  // 暂停
  Future<void> pause() async {
    try {
      await _audioPlayer.pause();
      _state = _state.copyWith(isPlaying: false);
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  // 跳转到指定位置
  Future<void> seekTo(Duration position) async {
    await _audioPlayer.seek(position);
    _state = _state.copyWith(progress: position.inSeconds);
    notifyListeners();
  }

  // 设置音量
  void setVolume(double volume) {
    _audioPlayer.setVolume(volume);
    _state = _state.copyWith(volume: volume);
    notifyListeners();
  }

  // 设置播放速度
  void setSpeed(double speed) {
    _audioPlayer.setSpeed(speed);
    _state = _state.copyWith(speed: speed);
    notifyListeners();
  }

  // 切换随机播放
  void toggleShuffle() {
    _state = _state.copyWith(isShuffle: !_state.isShuffle);
    if (_state.isShuffle) {
      _generateShuffledPlaylist();
    } else {
      _shuffledPlaylist.clear();
    }
    notifyListeners();
  }

  // 设置重复模式
  void setRepeatMode(String mode) {
    _state = _state.copyWith(repeatMode: mode);
    notifyListeners();
  }

  // 从播客播放剧集
  Future<void> playEpisodeFromPodcast(Episode episode) async {
    try {
      _state = _state.copyWith(
        episodeId: episode.id,
        progress: 0,
        isPlaying: true,
        isBuffering: true,
      );
      notifyListeners();

      await _audioPlayer.stop();
      if (episode.audioUrl != null) {
        await _audioPlayer.setUrl(episode.audioUrl!);
        await _audioPlayer.play();
      } else {
        throw Exception('音频URL为空');
      }

      // 通知后端开始播放
      await _playerService.startPlay(episode.id);
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  // 播放下一首
  Future<void> playNext() async {
    try {
      // 检查播放列表是否为空
      if (_state.playlist.isEmpty) {
        _state = _state.copyWith(errorMessage: '播放列表为空');
        notifyListeners();
        return;
      }

      // 检查是否还有下一首
      if (!hasNext) {
        _state = _state.copyWith(errorMessage: '没有下一首');
        notifyListeners();
        return;
      }

      int nextIndex;
      Episode nextEpisode;

      // 根据播放模式确定下一首
      switch (_state.repeatMode) {
        case 'off':
          nextIndex = _state.playlistIndex + 1;
          nextEpisode = _state.playlist[nextIndex];
          break;
        case 'one':
        // 单曲循环，播放当前单集
          nextIndex = _state.playlistIndex;
          nextEpisode = _state.playlist[nextIndex];
          break;
        case 'all':
        // 列表循环
          nextIndex = (_state.playlistIndex + 1) % _state.playlist.length;
          nextEpisode = _state.playlist[nextIndex];
          break;
        default:
          nextIndex = _state.playlistIndex + 1;
          nextEpisode = _state.playlist[nextIndex];
      }

      // 如果启用了随机播放，使用随机播放列表
      if (_state.isShuffle && _shuffledPlaylist.isNotEmpty) {
        nextIndex = (_state.playlistIndex + 1) % _shuffledPlaylist.length;
        nextEpisode = _shuffledPlaylist[nextIndex];
      }

      _state = _state.copyWith(
        episodeId: nextEpisode.id,
        progress: 0,
        playlistIndex: nextIndex,
        isBuffering: true,
      );
      notifyListeners();

      await _audioPlayer.stop();
      if (nextEpisode.audioUrl != null) {
        await _audioPlayer.setUrl(nextEpisode.audioUrl!);
        await _audioPlayer.play();
      } else {
        throw Exception('音频URL为空');
      }

      // 通知后端开始播放
      await _playerService.startPlay(nextEpisode.id);
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  // 播放上一首
  Future<void> playPrevious() async {
    try {
      // 检查播放列表是否为空
      if (_state.playlist.isEmpty) {
        _state = _state.copyWith(errorMessage: '播放列表为空');
        notifyListeners();
        return;
      }

      // 检查是否还有上一首
      if (!hasPrevious) {
        _state = _state.copyWith(errorMessage: '没有上一首');
        notifyListeners();
        return;
      }

      int previousIndex;
      Episode previousEpisode;

      // 根据播放模式确定上一首
      switch (_state.repeatMode) {
        case 'off':
          previousIndex = _state.playlistIndex - 1;
          previousEpisode = _state.playlist[previousIndex];
          break;
        case 'one':
        // 单曲循环，播放当前单集
          previousIndex = _state.playlistIndex;
          previousEpisode = _state.playlist[previousIndex];
          break;
        case 'all':
        // 列表循环
          previousIndex = (_state.playlistIndex - 1 + _state.playlist.length) % _state.playlist.length;
          previousEpisode = _state.playlist[previousIndex];
          break;
        default:
          previousIndex = _state.playlistIndex - 1;
          previousEpisode = _state.playlist[previousIndex];
      }

      // 如果启用了随机播放，使用随机播放列表
      if (_state.isShuffle && _shuffledPlaylist.isNotEmpty) {
        previousIndex = (_state.playlistIndex - 1 + _shuffledPlaylist.length) % _shuffledPlaylist.length;
        previousEpisode = _shuffledPlaylist[previousIndex];
      }

      _state = _state.copyWith(
        episodeId: previousEpisode.id,
        progress: 0,
        playlistIndex: previousIndex,
        isBuffering: true,
      );
      notifyListeners();

      await _audioPlayer.stop();
      if (previousEpisode.audioUrl != null) {
        await _audioPlayer.setUrl(previousEpisode.audioUrl!);
        await _audioPlayer.play();
      } else {
        throw Exception('音频URL为空');
      }

      // 通知后端开始播放
      await _playerService.startPlay(previousEpisode.id);
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }
  // 其他方法（假设为原始代码的一部分，保留以确保兼容性）
  Future<void> stop() async {
    await _audioPlayer.stop();
    _state = _state.copyWith(isPlaying: false, isBuffering: false);
    notifyListeners();
  }
  // 生成随机播放列表
  void _generateShuffledPlaylist() {
    if (_state.playlist.isEmpty) return;

    _shuffledPlaylist = List<Episode>.from(_state.playlist);

    // Fisher-Yates 洗牌算法
    for (int i = _shuffledPlaylist.length - 1; i > 0; i--) {
      final int j = _random.nextInt(i + 1);
      final Episode temp = _shuffledPlaylist[i];
      _shuffledPlaylist[i] = _shuffledPlaylist[j];
      _shuffledPlaylist[j] = temp;
    }
  }
}





