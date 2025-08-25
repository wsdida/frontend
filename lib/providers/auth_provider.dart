import 'dart:async';
import 'dart:developer' as developer;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/auth_response.dart';
import '../models/auth_request.dart';
import '../services/api_service.dart';
import '../services/podcast_service.dart';
import '../utils/network_utils.dart';

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final PodcastService _podcastService = PodcastService();

  AuthStatus _status = AuthStatus.unknown;
  User? _user;
  String? _token;
  String? _refreshToken;
  int? _tokenExpiresIn;
  Timer? _refreshTimer;

  AuthStatus get status => _status;
  User? get user => _user;
  String? get token => _token;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider() {
    developer.log('AuthProvider 初始化');
    _loadTokenFromStorage();
  }

  Future<void> _loadTokenFromStorage() async {
    developer.log('加载存储的token');
    try {
      final prefs = await SharedPreferences.getInstance();
      final storedToken = prefs.getString('auth_token');
      final storedRefreshToken = prefs.getString('refresh_token');
      final storedTokenExpiresIn = prefs.getInt('token_expires_in');
      
      if (storedToken != null && storedToken.isNotEmpty) {
        developer.log('找到存储的认证信息');
        _token = storedToken;
        _refreshToken = storedRefreshToken; // 可能为 null
        _tokenExpiresIn = storedTokenExpiresIn; // 可能为 null
        
        // 设置所有服务的认证token
        _setAllServiceTokens(storedToken);
        
        _status = AuthStatus.authenticated;
        // 设置定时器在token过期前刷新token（仅当refreshToken存在时）
        if (storedRefreshToken != null) {
          _scheduleTokenRefresh();
        }
      } else {
        developer.log('未找到有效的存储认证信息');
        _status = AuthStatus.unauthenticated;
      }
    } catch (e) {
      developer.log('加载token时出错: $e');
      _status = AuthStatus.unauthenticated;
    }
    
    notifyListeners();
  }

  // 为所有服务设置认证token
  void _setAllServiceTokens(String token) {
    NetworkUtils.setAuthToken(token);
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    developer.log('开始注册过程: username=$username, email=$email');
    try {
      final request = RegisterRequest(
        username: username,
        email: email,
        password: password,
      );

      developer.log('发送注册请求');
      final response = await _apiService.register(request);
      developer.log('注册请求成功: token=${response.token}, refreshToken=${response.refreshToken}');
      await _handleAuthSuccess(response, rememberMe: true);
      developer.log('注册处理完成');
    } catch (e) {
      developer.log('注册过程中发生错误: $e');
      rethrow;
    }
  }

  Future<void> login({
    required String email,
    required String password,
    bool rememberMe = false,
  }) async {
    developer.log('开始登录过程: email=$email');
    try {
      final request = LoginRequest(
        email: email,
        password: password,
        rememberMe: rememberMe,
      );

      developer.log('发送登录请求');
      final response = await _apiService.login(request);
      developer.log('登录请求成功: token=${response.token}, refreshToken=${response.refreshToken}');
      await _handleAuthSuccess(response, rememberMe: rememberMe);
      developer.log('登录处理完成');
    } catch (e) {
      developer.log('登录过程中发生错误: $e');
      rethrow;
    }
  }

  Future<void> _handleAuthSuccess(AuthResponse response, {bool rememberMe = false}) async {
    developer.log('处理认证成功');
    _status = AuthStatus.authenticated;
    _user = response.user;
    _token = response.token;
    _refreshToken = response.refreshToken;
    _tokenExpiresIn = response.expiresIn;
    
    // 设置所有服务的认证token
    if (response.token != null) {
      _setAllServiceTokens(response.token!);
    }
    
    // 如果需要记住登录状态，保存到本地存储（只保存非null值）
    if (rememberMe) {
      developer.log('保存认证信息到本地存储');
      final prefs = await SharedPreferences.getInstance();
      if (response.token != null) {
        await prefs.setString('auth_token', response.token!);
      }
      if (response.refreshToken != null) {
        await prefs.setString('refresh_token', response.refreshToken!);
      }
      if (response.expiresIn != null) {
        await prefs.setInt('token_expires_in', response.expiresIn!);
      }
    }
    
    // 设置定时器在token过期前刷新token（仅当refreshToken存在时）
    if (response.refreshToken != null) {
      _scheduleTokenRefresh();
    }
    
    notifyListeners();
  }

  void _scheduleTokenRefresh() {
    // 取消之前的定时器
    _refreshTimer?.cancel();
    
    if (_tokenExpiresIn != null && _refreshToken != null) {
      // 在token过期前5分钟刷新
      final refreshTime = _tokenExpiresIn! - 300; // 5分钟 = 300秒
      if (refreshTime > 0) {
        developer.log('设置token刷新定时器: ${refreshTime}秒后');
        _refreshTimer = Timer(Duration(seconds: refreshTime), () {
          _refreshTokenSilently();
        });
      }
    }
  }

  Future<void> _refreshTokenSilently() async {
    developer.log('尝试静默刷新token');
    try {
      if (_refreshToken != null) {
        final response = await _apiService.refreshToken(_refreshToken!);
        await _handleAuthSuccess(response, rememberMe: true);
        developer.log('token刷新成功');
      }
    } catch (e) {
      developer.log('token刷新失败: $e');
      // 刷新失败，清除认证信息
      await logout();
    }
  }

  Future<void> logout() async {
    developer.log('用户登出');
    try {
      _status = AuthStatus.unauthenticated;
      _user = null;
      _token = null;
      _refreshToken = null;
      _tokenExpiresIn = null;
      
      // 清除所有服务的认证token
      NetworkUtils.clearAuthToken();
      
      // 取消定时器
      _refreshTimer?.cancel();
      
      // 清除本地存储的 token
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
      await prefs.remove('refresh_token');
      await prefs.remove('token_expires_in');
      
      notifyListeners();
    } catch (e) {
      developer.log('登出过程中发生错误: $e');
      rethrow;
    }
  }

  Future<void> checkLoginStatus() async {
    // 这个方法可以用于手动检查登录状态
    await _loadTokenFromStorage();
  }
}
