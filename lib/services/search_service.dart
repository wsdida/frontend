// frontend/lib/services/search_service.dart
import 'package:dio/dio.dart';
import '../models/search_result.dart';
import '../models/podcast.dart';
import '../models/episode.dart';
import '../models/search_history.dart';
import '../models/trending_search.dart';
import '../models/pagination.dart';
import '../utils/network_utils.dart';
import 'api_service.dart';

class SearchService {
  final ApiService _apiService;

  SearchService(this._apiService);

  Future<SearchResult<dynamic>> search({
    String? keyword,
    String type = 'all',
    int? categoryId,
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await NetworkUtils.get('/search', queryParameters: {
        if (keyword != null) 'q': keyword,
        'type': type,
        if (categoryId != null) 'category': categoryId,
        'page': page,
        'size': size,
      });

      return SearchResult<dynamic>.fromJson(
          response.data,
              (item) {
            // 根据类型决定如何解析
            if (type == 'podcast' || (type == 'all' && response.data['facets'] != null)) {
              return Podcast.fromJson(item);
            } else if (type == 'episode') {
              return Episode.fromJson(item);
            }
            return item; // 返回原始数据
          }
      );
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '搜索失败');
    }
  }


  Future<List<String>> getSuggestions(String keyword) async {
    try {
      final response = await NetworkUtils.get('/search/suggestions', queryParameters: {
        'q': keyword,
      });
      return List<String>.from(response.data as List);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取搜索建议失败');
    }
  }

  Future<Pagination<SearchHistory>> getSearchHistory({
    int page = 0,
    int size = 20,
  }) async {
    try {
      final response = await NetworkUtils.get('/search/history', queryParameters: {
        'page': page,
        'size': size,
      });
      return Pagination.fromJson(response.data, SearchHistory.fromJson);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取搜索历史失败');
    }
  }

  Future<void> clearSearchHistory() async {
    try {
      await NetworkUtils.delete('/search/history');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '清空搜索历史失败');
    }
  }

  Future<void> deleteSearchHistoryItem(int historyId) async {
    try {
      await NetworkUtils.delete('/search/history/$historyId');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '删除搜索历史项失败');
    }
  }

  Future<List<TrendingSearch>> getTrendingSearches({int limit = 20}) async {
    try {
      final response = await NetworkUtils.get('/search/trending', queryParameters: {
        'limit': limit,
      });
      return (response.data as List)
          .map((item) => TrendingSearch.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取热门搜索失败');
    }
  }
}