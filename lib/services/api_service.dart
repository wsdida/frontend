import 'dart:convert';
import 'package:dio/dio.dart';
import '../models/auth_response.dart';
import '../models/auth_request.dart';
import '../utils/network_utils.dart';

class ApiService {
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final response = await NetworkUtils.post(
        '/auth/register',
        data: request.toJson(),
        headers: {'Content-Type': 'application/json'},
      );

      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData is Map<String, dynamic>) {
          throw Exception(errorData['message'] ?? '注册失败');
        }
      }
      throw Exception('网络错误，请稍后重试');
    }
  }

  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await NetworkUtils.post(
        '/auth/login',
        data: request.toJson(),
        headers: {'Content-Type': 'application/json'},
      );

      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData is Map<String, dynamic>) {
          throw Exception(errorData['message'] ?? '登录失败');
        }
      }
      throw Exception('网络错误，请稍后重试');
    }
  }

  Future<AuthResponse> refreshToken(String refreshToken) async {
    try {
      final response = await NetworkUtils.post(
        '/auth/refresh',
        data: {
          'refreshToken': refreshToken,
        },
        headers: {'Content-Type': 'application/json'},
      );

      return AuthResponse.fromJson(response.data);
    } on DioException catch (e) {
      if (e.response?.data != null) {
        final errorData = e.response!.data;
        if (errorData is Map<String, dynamic>) {
          throw Exception(errorData['message'] ?? '刷新token失败');
        }
      }
      throw Exception('网络错误，请稍后重试');
    }
  }

  void setAuthToken(String token) {
    NetworkUtils.setAuthToken(token);
  }

  void clearAuthToken() {
    NetworkUtils.clearAuthToken();
  }
}
