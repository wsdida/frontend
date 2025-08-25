// frontend/lib/services/user_service.dart
import 'package:dio/dio.dart';
import '../models/user.dart';
import '../models/profile_stats.dart';
import '../utils/network_utils.dart';
import 'api_service.dart';

class UserService {
  final ApiService _apiService;

  UserService(this._apiService);

  Future<User> getCurrentUser() async {
    try {
      final response = await NetworkUtils.get('/users/profile');
      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取用户信息失败');
    }
  }

  Future<User> updateUser({
    String? username,
    String? email,
    String? bio,
    String? avatarUrl,
  }) async {
    try {
      final response = await NetworkUtils.put('/users/profile', data: {
        if (username != null) 'username': username,
        if (email != null) 'email': email,
        if (bio != null) 'bio': bio,
        if (avatarUrl != null) 'avatarUrl': avatarUrl,
      });
      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '更新用户信息失败');
    }
  }

  Future<User> uploadAvatar(dynamic file) async {
    try {
      final formData = FormData.fromMap({
        'file': await MultipartFile.fromFile(file.path, filename: file.name),
      });

      final response = await NetworkUtils.post(
        '/users/avatar',
       data: formData,
        headers: {
          'contentType': 'multipart/form-data',
        },
      );

      return User.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '上传头像失败');
    }
  }

  Future<ProfileStats> getUserStats() async {
    try {
      final response = await NetworkUtils.get('/users/stats');
      return ProfileStats.fromJson(response.data);
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '获取用户统计失败');
    }
  }

  Future<void> deleteAccount() async {
    try {
      await NetworkUtils.delete('/users/account');
    } on DioException catch (e) {
      throw Exception(e.response?.data['message'] ?? '删除账户失败');
    }
  }
}