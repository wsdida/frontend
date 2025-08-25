// frontend/lib/services/player_service.dart
import 'package:dio/dio.dart';
import 'package:podcast_frontend/utils/network_utils.dart';
import '../models/pagination.dart';
import '../models/play_history.dart';
import '../services/api_service.dart';

class PlayerService {
  final ApiService _apiService;

  PlayerService(this._apiService);

  Future<void> startPlay(int episodeId) async {
    try {
      await NetworkUtils.post('/player/play', data: {
        'episodeId': episodeId,
        'action': 'play',
      });
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '播放开始失败');
    }
  }

  Future<void> pausePlay(int episodeId, int progress) async {
    try {
      await NetworkUtils.post('/player/pause', data: {
        'episodeId': episodeId,
        'progress': progress,
        'action': 'pause',
      });
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '播放暂停失败');
    }
  }

  Future<void> updateProgress(int episodeId, int progress, int? duration) async {
    try {
      await NetworkUtils.post('/player/progress', data: {
        'episodeId': episodeId,
        'progress': progress,
        'duration': duration,
        'action': 'progress',
      });
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '更新进度失败');
    }
  }

  Future<Pagination<PlayHistory>> getPlayHistory({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await NetworkUtils.get('/player/history', queryParameters: {
        'page': page,
        'size': size,
      });
      return Pagination.fromJson(response.data, PlayHistory.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取播放历史失败');
    }
  }

  Future<void> deletePlayHistory(int historyId) async {
    try {
      await NetworkUtils.delete('/player/history/$historyId');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '删除播放历史失败');
    }
  }
}