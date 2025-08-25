// frontend/lib/services/episode_service.dart
// 添加获取最新单集的方法

import 'package:dio/dio.dart';
import '../models/episode.dart';
import '../models/pagination.dart';
import '../utils/network_utils.dart';
import 'api_service.dart';

class EpisodeService {

  // 获取最新单集
  Future<Pagination<Episode>> getLatestEpisodes({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await NetworkUtils.get('/episodes/latest', queryParameters: {
        'page': page,
        'size': size,
      });
      return Pagination.fromJson(response.data, Episode.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取最新单集失败');
    }
  }

  // 获取播客单集
  Future<Pagination<Episode>> getPodcastEpisodes({
    required int podcastId,
    int page = 0,
    int size = 20,
    String sortBy = 'publishDate',
    String sortDir = 'desc',
  }) async {
    try {
      final response = await NetworkUtils.get('/podcasts/$podcastId/episodes', queryParameters: {
        'page': page,
        'size': size,
        'sortBy': sortBy,
        'sortDir': sortDir,
      });
      return Pagination.fromJson(response.data, Episode.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取单集列表失败');
    }
  }

  // 获取单集详情
  Future<Episode> getEpisode(int episodeId) async {
    try {
      final response = await NetworkUtils.get('/episodes/$episodeId');
      return Episode.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取单集详情失败');
    }
  }
}