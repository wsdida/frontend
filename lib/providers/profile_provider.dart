// frontend/lib/providers/profile_provider.dart
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/profile_stats.dart';
import '../services/api_service.dart';
import '../services/user_service.dart';

class ProfileProvider extends ChangeNotifier {
  final UserService _userService;

  User? _user;
  ProfileStats? _stats;
  bool _isLoading = false;
  bool _isLoadingStats = false;
  String? _error;

  ProfileProvider() : _userService = UserService(ApiService()) {
    loadUserProfile();
    loadProfileStats();
  }

  // Getters
  User? get user => _user;
  ProfileStats? get stats => _stats;
  bool get isLoading => _isLoading;
  bool get isLoadingStats => _isLoadingStats;
  String? get error => _error;

  // 加载用户资料
  Future<void> loadUserProfile() async {
    if (_isLoading) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final user = await _userService.getCurrentUser();
      _user = user;
    } catch (e) {
      _error = e.toString();
      debugPrint('加载用户资料失败: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // 加载用户统计
  Future<void> loadProfileStats() async {
    if (_isLoadingStats) return;

    _isLoadingStats = true;
    notifyListeners();

    try {
      final stats = await _userService.getUserStats();
      _stats = stats;
    } catch (e) {
      debugPrint('加载用户统计失败: $e');
    } finally {
      _isLoadingStats = false;
      notifyListeners();
    }
  }

  // 更新用户资料
  Future<bool> updateUserProfile({
    String? username,
    String? email,
    String? bio,
    String? avatarUrl,
  }) async {
    try {
      final updatedUser = await _userService.updateUser(
        username: username,
        email: email,
        bio: bio,
        avatarUrl: avatarUrl,
      );
      _user = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('更新用户资料失败: $e');
      return false;
    }
  }

  // 上传头像
  Future<bool> uploadAvatar(dynamic file) async {
    try {
      final updatedUser = await _userService.uploadAvatar(file);
      _user = updatedUser;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      debugPrint('上传头像失败: $e');
      return false;
    }
  }

  // 刷新所有数据
  Future<void> refreshAll() async {
    await Future.wait([
      loadUserProfile(),
      loadProfileStats(),
    ]);
  }
}