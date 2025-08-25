// frontend/lib/providers/search_provider.dart
import 'package:flutter/material.dart';
import '../models/search_result.dart';
import '../models/podcast.dart';
import '../models/episode.dart';
import '../models/search_history.dart';
import '../models/trending_search.dart';
import '../models/pagination.dart';
import '../services/search_service.dart';
import '../services/api_service.dart';

class SearchProvider extends ChangeNotifier {
  final SearchService _searchService;

  // 搜索状态
  SearchResult<dynamic>? _searchResult;
  bool _isSearching = false;
  String? _searchError;

  // 搜索建议
  List<String> _suggestions = [];
  bool _isLoadingSuggestions = false;

  // 搜索历史
  Pagination<SearchHistory>? _searchHistory;
  bool _isLoadingHistory = false;

  // 热门搜索
  List<TrendingSearch> _trendingSearches = [];
  bool _isLoadingTrending = false;

  // 搜索参数
  String _currentKeyword = '';
  String _searchType = 'all';
  int? _categoryId;

  SearchProvider() : _searchService = SearchService(ApiService()) {
    loadTrendingSearches();
    loadSearchHistory();
  }

  // Getters
  SearchResult<dynamic>? get searchResult => _searchResult;

  // 修复 setter 方法
  set searchResult(SearchResult<dynamic>? value) {
    _searchResult = value;
    notifyListeners();
  }

  bool get isSearching => _isSearching;
  String? get searchError => _searchError;
  List<String> get suggestions => _suggestions;
  bool get isLoadingSuggestions => _isLoadingSuggestions;
  Pagination<SearchHistory>? get searchHistory => _searchHistory;
  bool get isLoadingHistory => _isLoadingHistory;
  List<TrendingSearch> get trendingSearches => _trendingSearches;
  bool get isLoadingTrending => _isLoadingTrending;
  String get currentKeyword => _currentKeyword;
  String get searchType => _searchType;
  int? get categoryId => _categoryId;

  // 执行搜索
  Future<void> search({
    required String keyword,
    String type = 'all',
    int? categoryId,
    int page = 0,
    int size = 20,
  }) async {
    if (_isSearching) return;

    _isSearching = true;
    _searchError = null;
    _currentKeyword = keyword;
    _searchType = type;
    _categoryId = categoryId;
    notifyListeners();

    try {
      final result = await _searchService.search(
        keyword: keyword,
        type: type,
        categoryId: categoryId,
        page: page,
        size: size,
      );

      _searchResult = result;
    } catch (e) {
      _searchError = e.toString();
      debugPrint('搜索失败: $e');
    } finally {
      _isSearching = false;
      notifyListeners();
    }
  }

  // 获取搜索建议
  Future<void> getSuggestions(String keyword) async {
    if (_isLoadingSuggestions || keyword.isEmpty) {
      if (keyword.isEmpty) {
        _suggestions = [];
        notifyListeners();
      }
      return;
    }

    _isLoadingSuggestions = true;
    notifyListeners();

    try {
      final suggestions = await _searchService.getSuggestions(keyword);
      _suggestions = suggestions;
    } catch (e) {
      _suggestions = [];
      debugPrint('获取搜索建议失败: $e');
    } finally {
      _isLoadingSuggestions = false;
      notifyListeners();
    }
  }

  // 清空搜索建议
  void clearSuggestions() {
    _suggestions = [];
    notifyListeners();
  }

  // 加载搜索历史
  Future<void> loadSearchHistory({int page = 0, int size = 20}) async {
    if (_isLoadingHistory) return;

    _isLoadingHistory = true;
    notifyListeners();

    try {
      final history = await _searchService.getSearchHistory(
        page: page,
        size: size,
      );
      _searchHistory = history;
    } catch (e) {
      debugPrint('加载搜索历史失败: $e');
    } finally {
      _isLoadingHistory = false;
      notifyListeners();
    }
  }

  // 清空搜索历史
  Future<void> clearSearchHistory() async {
    try {
      await _searchService.clearSearchHistory();
      _searchHistory = null;
      notifyListeners();

      // 重新加载
      await loadSearchHistory();
    } catch (e) {
      debugPrint('清空搜索历史失败: $e');
    }
  }

  // 删除搜索历史项
  Future<void> deleteSearchHistoryItem(int historyId) async {
    try {
      await _searchService.deleteSearchHistoryItem(historyId);

      // 从列表中移除
      if (_searchHistory != null) {
        _searchHistory = Pagination<SearchHistory>(
          content: _searchHistory!.content
              .where((item) => item.id != historyId)
              .toList(),
          page: _searchHistory!.page,
          size: _searchHistory!.size,
          totalElements: _searchHistory!.totalElements - 1,
          totalPages: _searchHistory!.totalPages,
          first: _searchHistory!.first,
          last: _searchHistory!.last,
        );
        notifyListeners();
      }
    } catch (e) {
      debugPrint('删除搜索历史项失败: $e');
    }
  }

  // 加载热门搜索
  Future<void> loadTrendingSearches({int limit = 20}) async {
    if (_isLoadingTrending) return;

    _isLoadingTrending = true;
    notifyListeners();

    try {
      final trending = await _searchService.getTrendingSearches(limit: limit);
      _trendingSearches = trending;
    } catch (e) {
      debugPrint('加载热门搜索失败: $e');
    } finally {
      _isLoadingTrending = false;
      notifyListeners();
    }
  }

  // 刷新所有数据
  Future<void> refreshAll() async {
    await Future.wait([
      loadTrendingSearches(),
      loadSearchHistory(),
    ]);
  }
}