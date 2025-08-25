// frontend/lib/providers/home_provider.dart
// 更新 HomeProvider 添加最新单集相关状态

import 'package:flutter/material.dart';
import '../models/podcast.dart';
import '../models/episode.dart';
import '../models/pagination.dart';
import '../services/podcast_service.dart';
import '../services/episode_service.dart';
import '../services/api_service.dart';

class HomeProvider extends ChangeNotifier {
  final PodcastService _podcastService;
  final EpisodeService _episodeService;

  // 推荐播客状态
  Pagination<Podcast>? _recommendedPodcasts;
  bool _isLoadingRecommended = false;
  String? _errorRecommended;

  // 最新单集状态
  Pagination<Episode>? _latestEpisodes;
  bool _isLoadingLatest = false;
  String? _errorLatest;

  // 继续收听状态
  List<Episode> _continueListening = [];
  bool _isLoadingContinue = false;
  String? _errorContinue;

  HomeProvider()
      : _podcastService = PodcastService(),
        _episodeService = EpisodeService() {
    loadRecommendedPodcasts();
    loadLatestEpisodes();
    loadContinueListening();
  }

  // 推荐播客相关getter
  Pagination<Podcast>? get recommendedPodcasts => _recommendedPodcasts;
  bool get isLoadingRecommended => _isLoadingRecommended;
  String? get errorRecommended => _errorRecommended;

  // 最新单集相关getter
  Pagination<Episode>? get latestEpisodes => _latestEpisodes;
  bool get isLoadingLatest => _isLoadingLatest;
  String? get errorLatest => _errorLatest;

  // 继续收听相关getter
  List<Episode> get continueListening => _continueListening;
  bool get isLoadingContinue => _isLoadingContinue;
  String? get errorContinue => _errorContinue;

  // 加载推荐播客
  Future<void> loadRecommendedPodcasts({int page = 0, int size = 10}) async {
    if (_isLoadingRecommended) return;

    _isLoadingRecommended = true;
    _errorRecommended = null;
    notifyListeners();

    try {
      final result = await _podcastService.getRecommendations(
        page: page,
        size: size,
      );

      _recommendedPodcasts = result;
    } catch (e) {
      _errorRecommended = e.toString();
      debugPrint('加载推荐播客失败: $e');
    } finally {
      _isLoadingRecommended = false;
      notifyListeners();
    }
  }

  // 加载最新单集
  Future<void> loadLatestEpisodes({int page = 0, int size = 20}) async {
    if (_isLoadingLatest) return;

    _isLoadingLatest = true;
    _errorLatest = null;
    notifyListeners();

    try {
      final result = await _episodeService.getLatestEpisodes(
        page: page,
        size: size,
      );

      _latestEpisodes = result;
    } catch (e) {
      _errorLatest = e.toString();
      debugPrint('加载最新单集失败: $e');
    } finally {
      _isLoadingLatest = false;
      notifyListeners();
    }
  }

  // 加载继续收听
  Future<void> loadContinueListening() async {
    if (_isLoadingContinue) return;

    _isLoadingContinue = true;
    _errorContinue = null;
    notifyListeners();

    try {
      // 这里可以调用播放历史API获取继续收听的单集
      // 暂时使用模拟数据
      await Future.delayed(const Duration(milliseconds: 500));
      _continueListening = [];
    } catch (e) {
      _errorContinue = e.toString();
      debugPrint('加载继续收听失败: $e');
    } finally {
      _isLoadingContinue = false;
      notifyListeners();
    }
  }

  // 刷新推荐播客
  Future<void> refreshRecommendedPodcasts() async {
    await loadRecommendedPodcasts(page: 0, size: 10);
  }

  // 刷新最新单集
  Future<void> refreshLatestEpisodes() async {
    await loadLatestEpisodes(page: 0, size: 20);
  }

  // 刷新继续收听
  Future<void> refreshContinueListening() async {
    await loadContinueListening();
  }

  // 刷新所有数据
  Future<void> refreshAll() async {
    await Future.wait([
      refreshRecommendedPodcasts(),
      refreshLatestEpisodes(),
      refreshContinueListening(),
    ]);
  }
}