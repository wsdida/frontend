// frontend/lib/services/category_service.dart
import 'package:dio/dio.dart';
import '../models/category.dart';
import '../utils/network_utils.dart';
import 'api_service.dart';

class CategoryService {


  Future<List<Category>> getAllCategories() async {
    try {
      final response = await NetworkUtils.get('/categories');
      return (response.data as List)
          .map((item) => Category.fromJson(item as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取分类失败');
    }
  }

  Future<List<Category>> getActiveCategories() async {
    try {
      final response = await NetworkUtils.get('/categories');
      final categories = (response.data as List)
          .map((item) => Category.fromJson(item as Map<String, dynamic>))
          .toList();

      // 过滤活跃分类
      return categories.where((category) => category.isActive ?? true).toList();
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取活跃分类失败');
    }
  }
}