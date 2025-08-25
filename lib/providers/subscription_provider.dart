// frontend/lib/providers/subscription_provider.dart
import 'package:flutter/material.dart';
import '../models/subscription.dart';
import '../models/pagination.dart';
import '../services/interaction_service.dart';
import '../services/api_service.dart';

class SubscriptionProvider extends ChangeNotifier {
  final InteractionService _interactionService;

  Pagination<Subscription>? _subscriptions;
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _currentPage = 0;
  final int _pageSize = 20;

  SubscriptionProvider() : _interactionService = InteractionService(ApiService()) {
    loadSubscriptions();
  }

  // Getters
  Pagination<Subscription>? get subscriptions => _subscriptions;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  bool get hasNextPage => _subscriptions != null && !_subscriptions!.last;

  // 加载订阅列表
  Future<void> loadSubscriptions({int page = 0}) async {
    if (page == 0 && _isLoading) return;
    if (page > 0 && _isLoadingMore) return;

    if (page == 0) {
      _isLoading = true;
    } else {
      _isLoadingMore = true;
      _currentPage = page;
    }

    _error = null;
    notifyListeners();

    try {
      final result = await _interactionService.getUserSubscriptions(
        page: page,
        size: _pageSize,
      );

      if (page == 0) {
        _subscriptions = result;
      } else {
        _subscriptions = Pagination<Subscription>(
          content: [..._subscriptions!.content, ...result.content],
          page: result.page,
          size: result.size,
          totalElements: result.totalElements,
          totalPages: result.totalPages,
          first: result.first,
          last: result.last,
        );
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('加载订阅列表失败: $e');
    } finally {
      if (page == 0) {
        _isLoading = false;
      } else {
        _isLoadingMore = false;
      }
      notifyListeners();
    }
  }

  // 取消订阅
  Future<bool> unsubscribePodcast(int podcastId) async {
    try {
      await _interactionService.unsubscribePodcast(podcastId);

      // 从列表中移除
      if (_subscriptions != null) {
        _subscriptions = Pagination<Subscription>(
          content: _subscriptions!.content
              .where((sub) => sub.podcast.id != podcastId)
              .toList(),
          page: _subscriptions!.page,
          size: _subscriptions!.size,
          totalElements: _subscriptions!.totalElements - 1,
          totalPages: _subscriptions!.totalPages,
          first: _subscriptions!.first,
          last: _subscriptions!.last,
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('取消订阅失败: $e');
      return false;
    }
  }

  // 加载更多
  Future<void> loadMore() async {
    if (hasNextPage && !_isLoadingMore) {
      await loadSubscriptions(page: _currentPage + 1);
    }
  }

  // 刷新
  Future<void> refresh() async {
    await loadSubscriptions(page: 0);
  }
}