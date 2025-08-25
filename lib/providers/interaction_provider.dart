// frontend/lib/providers/interaction_provider.dart
import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../models/favorite.dart';
import '../models/comment.dart';
import '../models/rating.dart';
import '../models/pagination.dart';
import '../services/interaction_service.dart';
import '../services/api_service.dart';

class InteractionProvider extends ChangeNotifier {
  final InteractionService _interactionService;

  // 订阅状态
  Map<int, bool> _subscriptionStatus = {};
  Pagination<Subscription>? _subscriptions;

  // 收藏状态
  Map<int, bool> _favoriteStatus = {};
  Pagination<Favorite>? _favorites;

  // 评论状态
  Map<int, Pagination<Comment>> _episodeComments = {};

  // 评分状态
  Map<int, Rating> _userRatings = {};
  Map<int, double> _averageRatings = {};
  Map<int, int> _ratingCounts = {};

  InteractionProvider() : _interactionService = InteractionService(ApiService());

  // 订阅相关getter
  bool isSubscribed(int podcastId) => _subscriptionStatus[podcastId] ?? false;
  Pagination<Subscription>? get subscriptions => _subscriptions;

  // 收藏相关getter
  bool isFavorite(int episodeId) => _favoriteStatus[episodeId] ?? false;
  Pagination<Favorite>? get favorites => _favorites;

  // 评论相关getter
  Pagination<Comment>? getEpisodeComments(int episodeId) => _episodeComments[episodeId];

  // 评分相关getter
  Rating? getUserRating(int podcastId) => _userRatings[podcastId];
  double getAverageRating(int podcastId) => _averageRatings[podcastId] ?? 0.0;
  int getRatingCount(int podcastId) => _ratingCounts[podcastId] ?? 0;

  // 订阅播客
  Future<void> subscribePodcast(int podcastId) async {
    try {
      await _interactionService.subscribePodcast(podcastId);
      _subscriptionStatus[podcastId] = true;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 取消订阅播客
  Future<void> unsubscribePodcast(int podcastId) async {
    try {
      await _interactionService.unsubscribePodcast(podcastId);
      _subscriptionStatus[podcastId] = false;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 获取用户订阅列表
  Future<void> loadUserSubscriptions({int page = 0, int size = 20}) async {
    try {
      final result = await _interactionService.getUserSubscriptions(
        page: page,
        size: size,
      );
      _subscriptions = result;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 收藏单集
  Future<void> addFavorite(int episodeId) async {
    try {
      await _interactionService.addFavorite(episodeId);
      _favoriteStatus[episodeId] = true;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 取消收藏单集
  Future<void> removeFavorite(int episodeId) async {
    try {
      await _interactionService.removeFavorite(episodeId);
      _favoriteStatus[episodeId] = false;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 获取用户收藏列表
  Future<void> loadUserFavorites({int page = 0, int size = 20}) async {
    try {
      final result = await _interactionService.getUserFavorites(
        page: page,
        size: size,
      );
      _favorites = result;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 发表评论
  Future<void> postComment({
    required int episodeId,
    required String content,
    int? parentId,
  }) async {
    try {
      final comment = await _interactionService.postComment(
        episodeId: episodeId,
        content: content,
        parentId: parentId,
      );

      // 更新评论列表
      if (_episodeComments.containsKey(episodeId)) {
        final currentComments = _episodeComments[episodeId]!;
        _episodeComments[episodeId] = Pagination<Comment>(
          content: [comment, ...currentComments.content],
          page: currentComments.page,
          size: currentComments.size,
          totalElements: currentComments.totalElements + 1,
          totalPages: currentComments.totalPages,
          first: currentComments.first,
          last: currentComments.last,
        );
      }

      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 获取单集评论
  Future<void> loadEpisodeComments({
    required int episodeId,
    int page = 0,
    int size = 20,
  }) async {
    try {
      final result = await _interactionService.getEpisodeComments(
        episodeId: episodeId,
        page: page,
        size: size,
      );
      _episodeComments[episodeId] = result;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 删除评论
  Future<void> deleteComment(int commentId, int episodeId) async {
    try {
      await _interactionService.deleteComment(commentId);

      // 从列表中移除
      if (_episodeComments.containsKey(episodeId)) {
        final currentComments = _episodeComments[episodeId]!;
        _episodeComments[episodeId] = Pagination<Comment>(
          content: currentComments.content
              .where((comment) => comment.id != commentId)
              .toList(),
          page: currentComments.page,
          size: currentComments.size,
          totalElements: currentComments.totalElements - 1,
          totalPages: currentComments.totalPages,
          first: currentComments.first,
          last: currentComments.last,
        );
      }

      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 点赞评论
  Future<void> likeComment(int commentId, int episodeId) async {
    try {
      final updatedComment = await _interactionService.likeComment(commentId);

      // 更新评论列表中的评论
      if (_episodeComments.containsKey(episodeId)) {
        final currentComments = _episodeComments[episodeId]!;
        final updatedContent = currentComments.content.map((comment) {
          return comment.id == commentId ? updatedComment : comment;
        }).toList();

        _episodeComments[episodeId] = Pagination<Comment>(
          content: updatedContent,
          page: currentComments.page,
          size: currentComments.size,
          totalElements: currentComments.totalElements,
          totalPages: currentComments.totalPages,
          first: currentComments.first,
          last: currentComments.last,
        );
      }

      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 提交评分
  Future<void> submitRating({
    required int podcastId,
    required int rating,
    String? review,
  }) async {
    try {
      final ratingResult = await _interactionService.submitRating(
        podcastId: podcastId,
        rating: rating,
        review: review,
      );

      _userRatings[podcastId] = ratingResult;
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  // 获取播客评分
  Future<void> loadPodcastRating(int podcastId) async {
    try {
      final ratingData = await _interactionService.getPodcastRating(podcastId);

      if (ratingData['userRating'] != null) {
        _userRatings[podcastId] = Rating.fromJson(
            ratingData['userRating'] as Map<String, dynamic>);
      }

      _averageRatings[podcastId] =
          (ratingData['averageRating'] as num?)?.toDouble() ?? 0.0;
      _ratingCounts[podcastId] =
          (ratingData['ratingCount'] as num?)?.toInt() ?? 0;

      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }
}