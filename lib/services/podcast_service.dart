import 'package:dio/dio.dart';
import '../models/episode.dart';
import '../models/podcast.dart';
import '../utils/network_utils.dart';
import '../models/pagination.dart';

class PodcastService {
  // 设置认证 token（如果需要）
  void setAuthToken(String token) {
    NetworkUtils.setAuthToken(token);
  }

  // 清除认证 token
  void clearAuthToken() {
    NetworkUtils.clearAuthToken();
  }
  Future<Pagination<Podcast>> getPodcastsByCategory({
    required int categoryId,
    int page = 0,
    int size = 20,
    String sortBy = 'createdAt',
    String sortDir = 'desc',
  }) async {
    try {
      final response = await NetworkUtils.get(
        '/categories/$categoryId/podcasts',
        queryParameters: {
          'page': page,
          'size': size,
          'sortBy': sortBy,
          'sortDir': sortDir,
        },
      );

      return Pagination<Podcast>.fromJson(
        response.data as Map<String, dynamic>,
            (json) => Podcast.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw Exception('获取分类播客列表失败: ${e.message}');
    }
  }
  // 获取播客列表（带分页）
  Future<Pagination<Podcast>> getAllPodcasts({
    int page = 1,
    int size = 10,
  }) async {
    try {
      final response = await NetworkUtils.get(
        '/podcasts',
        queryParameters: {
          'page': page,
          'size': size,
        },
      );

      return Pagination<Podcast>.fromJson(
        response.data as Map<String, dynamic>,
            (json) => Podcast.fromJson(json as Map<String, dynamic>),
      );
    } on DioException catch (e) {
      throw Exception('获取播客列表失败: ${e.message}');
    }
  }
// frontend/lib/services/podcast_service.dart
// 在类中添加新方法

  Future<Pagination<Podcast>> getRecommendations({
    int page = 0,
    int size = 10,
  }) async {
    try {
      final response = await NetworkUtils.get(
        '/podcasts/recommendations',
        queryParameters: {
          'page': page,
          'size': size,
        },
      );
      return Pagination.fromJson(response.data, Podcast.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取推荐播客失败');
    }
  }
// frontend/lib/services/podcast_service.dart
// 在类中添加新方法

  Future<Podcast> getPodcast(int podcastId) async {
    try {
      final response = await NetworkUtils.get('/podcasts/$podcastId');
      return Podcast.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取播客详情失败');
    }
  }

  // 搜索播客
  Future<List<dynamic>> searchPodcasts(String query) async {
    try {
      final response = await NetworkUtils.get(
        '/podcasts/search',
        queryParameters: {'query': query},
      );
      return response.data as List;
    } on DioException catch (e) {
      throw Exception('搜索播客失败: ${e.message}');
    }
  }

  // 获取播客单集（带分页）
  // frontend/lib/services/podcast_service.dart
// 确保获取单集的方法存在

  Future<Pagination<Episode>> getEpisodes(
      int podcastId, {
        int page = 0,
        int size = 20,
        String sortBy = 'publishDate',
        String sortDir = 'desc',
      }) async {
    try {
      final response = await NetworkUtils.get(
        '/podcasts/$podcastId/episodes',
        queryParameters: {
          'page': page,
          'size': size,
          'sortBy': sortBy,
          'sortDir': sortDir,
        },
      );
      return Pagination.fromJson(response.data, Episode.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取单集列表失败');
    }
  }
  // frontend/lib/services/podcast_service.dart
// 在类中添加新方法

  Future<Podcast> subscribePodcast(int podcastId) async {
    try {
      final response = await NetworkUtils.post('/podcasts/$podcastId/subscribe');
      return Podcast.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '订阅失败');
    }
  }

  Future<void> unsubscribePodcast(int podcastId) async {
    try {
      await NetworkUtils.delete('/podcasts/$podcastId/unsubscribe');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '取消订阅失败');
    }
  }
}
