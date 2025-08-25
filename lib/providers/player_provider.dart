import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart' hide PlayerState;
import '../models/player_state.dart';
import '../models/episode.dart';
import '../services/player_service.dart';
import '../services/api_service.dart';

class PlayerProvider extends ChangeNotifier {
  final PlayerService _playerService;
  final AudioPlayer _audioPlayer = AudioPlayer();

  PlayerState _state = PlayerState.initial();
  Episode? _currentEpisode;

  PlayerProvider() : _playerService = PlayerService(ApiService()) {
    _setupAudioPlayer();
  }

  PlayerState get state => _state;
  Episode? get currentEpisode => _currentEpisode;
  bool get hasEpisode => _currentEpisode != null;

  double get progressPercent =>
      _state.duration != null && _state.duration! > 0
          ? _state.progress / _state.duration!
          : 0.0;

  // 添加 setState 方法
  void setState(PlayerState Function(PlayerState) updater) {
    _state = updater(_state);
    notifyListeners();
  }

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

  Future<void> playEpisode(Episode episode) async {
    try {
      _currentEpisode = episode;
      _state = _state.copyWith(
        episodeId: episode.id,
        progress: 0,
        isPlaying: true,
        isBuffering: true,
      );
      notifyListeners();

      // 开始播放
      await _audioPlayer.setUrl(episode.audioUrl);
      await _audioPlayer.play();

      // 通知后端开始播放
      await _playerService.startPlay(episode.id);

    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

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

  Future<void> play() async {
    try {
      await _audioPlayer.play();
      _state = _state.copyWith(isPlaying: true);
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  Future<void> seekTo(Duration position) async {
    try {
      await _audioPlayer.seek(position);
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  Future<void> setVolume(double volume) async {
    try {
      await _audioPlayer.setVolume(volume);
      _state = _state.copyWith(volume: volume);
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  Future<void> setSpeed(double speed) async {
    try {
      await _audioPlayer.setSpeed(speed);
      _state = _state.copyWith(speed: speed);
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  Future<void> setEqualizer(String equalizer) async {
    try {
      // 假设 audioPlayer 支持音效设置（需要根据实际音频库扩展）
      // 这里仅更新状态，实际实现可能需要调用 audioPlayer 的音效相关方法
      _state = _state.copyWith(equalizer: equalizer);
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  Future<void> setQuality(String quality) async {
    try {
      // 假设 audioPlayer 支持音质设置（需要根据实际音频库扩展）
      // 这里仅更新状态，实际实现可能需要调用 audioPlayer 的音质相关方法
      _state = _state.copyWith(quality: quality);
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  Future<void> stop() async {
    try {
      await _audioPlayer.stop();
      _state = _state.copyWith(
        isPlaying: false,
        progress: 0,
      );
      notifyListeners();
    } catch (e) {
      _state = _state.copyWith(errorMessage: e.toString());
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}