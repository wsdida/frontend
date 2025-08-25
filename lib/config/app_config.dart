// frontend/lib/config/app_config.dart
import 'package:flutter/foundation.dart';
import 'dart:io' show Platform;

class AppConfig {
  static bool get isWeb => kIsWeb;
  static bool get isMobile => !kIsWeb;
  static bool get isIOS => !kIsWeb && Platform.isIOS;
  static bool get isAndroid => !kIsWeb && Platform.isAndroid;

  static String get apiUrl {
    if (kIsWeb) {
      return 'http://localhost:8080/api';
    } else if (Platform.isAndroid) {
      return 'http://10.0.2.2:8080/api'; // Android emulator
    } else {
      return 'http://localhost:8080/api';
    }
  }

  static const String appName = 'Podcast App';
  static const String appVersion = '1.0.0';

  // 主题配置
  static const int primaryColor = 0xFF6200EE;
  static const int secondaryColor = 0xFF03DAC6;
}