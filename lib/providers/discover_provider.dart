// frontend/lib/providers/discover_provider.dart
import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/podcast.dart';
import '../models/pagination.dart';
import '../services/category_service.dart';
import '../services/podcast_service.dart';
import '../services/api_service.dart';

class DiscoverProvider extends ChangeNotifier {
  final CategoryService _categoryService;
  final PodcastService _podcastService;

  // 分类状态
  List<Category> _categories = [];
  bool _isLoadingCategories = false;
  String? _categoriesError;

  // 播客状态
  Map<int, Pagination<Podcast>> _podcastsByCategory = {};
  Map<int, bool> _loadingPodcasts = {};
  Map<int, String?> _podcastsErrors = {};

  // 选中的分类
  int _selectedCategoryId = 0; // 0 表示全部

  DiscoverProvider()
      : _categoryService = CategoryService(),
        _podcastService = PodcastService() {
    loadCategories();
  }

  // Getters
  List<Category> get categories => _categories;
  bool get isLoadingCategories => _isLoadingCategories;
  String? get categoriesError => _categoriesError;

  int get selectedCategoryId => _selectedCategoryId;

  Pagination<Podcast>? getPodcastsByCategory(int categoryId) => _podcastsByCategory[categoryId];
  bool isLoadingPodcasts(int categoryId) => _loadingPodcasts[categoryId] ?? false;
  String? getPodcastsError(int categoryId) => _podcastsErrors[categoryId];

  // 加载所有分类
  Future<void> loadCategories() async {
    if (_isLoadingCategories) return;

    _isLoadingCategories = true;
    _categoriesError = null;
    notifyListeners();

    try {
      final categories = await _categoryService.getActiveCategories();

      // 添加"全部"分类作为第一个选项
      final allCategory = Category(
        id: 0,
        name: '全部',
        slug: 'all',
        createdAt: DateTime.now(),
      );

      _categories = [allCategory, ...categories];
    } catch (e) {
      _categoriesError = e.toString();
      debugPrint('加载分类失败: $e');
    } finally {
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  // 选择分类
  void selectCategory(int categoryId) {
    if (_selectedCategoryId != categoryId) {
      _selectedCategoryId = categoryId;
      notifyListeners();

      // 如果还没有加载该分类下的播客，则加载
      if (!_podcastsByCategory.containsKey(categoryId) && categoryId != 0) {
        loadPodcastsByCategory(categoryId);
      }
    }
  }

  // 加载分类下的播客
  Future<void> loadPodcastsByCategory(int categoryId, {int page = 0, int size = 20}) async {
    if (categoryId == 0) {
      // "全部"分类，加载所有播客
      await loadAllPodcasts(page: page, size: size);
      return;
    }

    if (_loadingPodcasts[categoryId] ?? false) return;

    _loadingPodcasts[categoryId] = true;
    _podcastsErrors[categoryId] = null;
    notifyListeners();

    try {
      final podcasts = await _podcastService.getPodcastsByCategory(
        categoryId: categoryId,
        page: page,
        size: size,
      );

      if (page == 0) {
        _podcastsByCategory[categoryId] = podcasts;
      } else {
        final existing = _podcastsByCategory[categoryId];
        if (existing != null) {
          _podcastsByCategory[categoryId] = Pagination<Podcast>(
            content: [...existing.content, ...podcasts.content],
            page: podcasts.page,
            size: podcasts.size,
            totalElements: podcasts.totalElements,
            totalPages: podcasts.totalPages,
            first: podcasts.first,
            last: podcasts.last,
          );
        }
      }
    } catch (e) {
      _podcastsErrors[categoryId] = e.toString();
      debugPrint('加载分类播客失败: categoryId=$categoryId, error=$e');
    } finally {
      _loadingPodcasts[categoryId] = false;
      notifyListeners();
    }
  }

  // 加载所有播客（用于"全部"分类）
  Future<void> loadAllPodcasts({int page = 0, int size = 20}) async {
    const categoryId = 0; // "全部"分类的特殊ID

    if (_loadingPodcasts[categoryId] ?? false) return;

    _loadingPodcasts[categoryId] = true;
    _podcastsErrors[categoryId] = null;
    notifyListeners();

    try {
      final podcasts = await _podcastService.getAllPodcasts(
        page: page,
        size: size,
      );

      if (page == 0) {
        _podcastsByCategory[categoryId] = podcasts;
      } else {
        final existing = _podcastsByCategory[categoryId];
        if (existing != null) {
          _podcastsByCategory[categoryId] = Pagination<Podcast>(
            content: [...existing.content, ...podcasts.content],
            page: podcasts.page,
            size: podcasts.size,
            totalElements: podcasts.totalElements,
            totalPages: podcasts.totalPages,
            first: podcasts.first,
            last: podcasts.last,
          );
        }
      }
    } catch (e) {
      _podcastsErrors[categoryId] = e.toString();
      debugPrint('加载所有播客失败: error=$e');
    } finally {
      _loadingPodcasts[categoryId] = false;
      notifyListeners();
    }
  }

  // 刷新分类
  Future<void> refreshCategories() async {
    await loadCategories();
  }

  // 刷新选中分类下的播客
  Future<void> refreshSelectedCategoryPodcasts() async {
    if (_selectedCategoryId != -1) {
      await loadPodcastsByCategory(_selectedCategoryId, page: 0, size: 20);
    }
  }

  // 加载更多播客
  Future<void> loadMorePodcasts() async {
    final categoryId = _selectedCategoryId;
    final currentPodcasts = _podcastsByCategory[categoryId];

    if (currentPodcasts != null && !currentPodcasts.last) {
      await loadPodcastsByCategory(
          categoryId,
          page: currentPodcasts.page + 1,
          size: currentPodcasts.size
      );
    }
  }
}