// frontend/lib/services/interaction_service.dart
import 'package:dio/dio.dart';
import 'package:podcast_frontend/utils/network_utils.dart';
import '../models/pagination.dart';
import '../models/subscription.dart';
import '../models/favorite.dart';
import '../models/comment.dart';
import '../models/rating.dart';
import 'api_service.dart';

class InteractionService {
  final ApiService _apiService;

  InteractionService(this._apiService);

  // 订阅相关
  Future<Subscription> subscribePodcast(int podcastId) async {
    try {
      final response = await NetworkUtils.post('/interactions/subscriptions',data:  {'podcastId': podcastId});
      return Subscription.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '订阅失败');
    }
  }

  Future<void> unsubscribePodcast(int podcastId) async {
    try {
      await NetworkUtils.delete('/interactions/subscriptions/$podcastId');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '取消订阅失败');
    }
  }

  Future<Pagination<Subscription>> getUserSubscriptions({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await NetworkUtils.get('/interactions/subscriptions', queryParameters: {
        'page': page,
        'size': size,
      });
      return Pagination.fromJson(response.data, Subscription.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取订阅列表失败');
    }
  }

  // 收藏相关
  Future<Favorite> addFavorite(int episodeId) async {
    try {
      final response = await NetworkUtils.post('/interactions/favorites', data: {
        'episodeId': episodeId
      });
      return Favorite.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '收藏失败');
    }
  }

  Future<void> removeFavorite(int episodeId) async {
    try {
      await NetworkUtils.delete('/interactions/favorites/$episodeId');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '取消收藏失败');
    }
  }

  Future<Pagination<Favorite>> getUserFavorites({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await NetworkUtils.get('/interactions/favorites', queryParameters: {
        'page': page,
        'size': size,
      });
      return Pagination.fromJson(response.data, Favorite.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取收藏列表失败');
    }
  }

  // 评论相关
  Future<Comment> postComment({
    required int episodeId,
    required String content,
    int? parentId,
  }) async {
    try {
      final response = await NetworkUtils.post('/interactions/comments', data: {'episodeId': episodeId,
          'content': content,
          if (parentId != null) 'parentId': parentId
        },headers: {'Content-Type': 'application/json'}
        );
      return Comment.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '发表评论失败');
    }
  }

  Future<Pagination<Comment>> getEpisodeComments({
    required int episodeId,
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await NetworkUtils.get('/interactions/comments', queryParameters: {
        'episodeId': episodeId,
        'page': page,
        'size': size,
      });
      return Pagination.fromJson(response.data, Comment.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取评论失败');
    }
  }

  Future<void> deleteComment(int commentId) async {
    try {
      await NetworkUtils.delete('/interactions/comments/$commentId');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '删除评论失败');
    }
  }

  Future<Comment> likeComment(int commentId) async {
    try {
      final response = await NetworkUtils.post('/interactions/comments/$commentId/like');
      return Comment.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '点赞失败');
    }
  }

  // 评分相关
  Future<Rating> submitRating({
    required int podcastId,
    required int rating,
    String? review,
  }) async {
    try {
      final response = await NetworkUtils.post('/interactions/ratings',data:  {
        'podcastId': podcastId,
        'rating': rating,
        if (review != null) 'review': review,
      });
      return Rating.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '评分失败');
    }
  }

  Future<Map<String, dynamic>> getPodcastRating(int podcastId) async {
    try {
      final response = await NetworkUtils.get('/interactions/ratings/$podcastId');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取评分失败');
    }
  }
}