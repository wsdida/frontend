// frontend/lib/services/image_proxy_service.dart
// 创建图片代理服务处理跨域问题

import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class ImageProxyService {
  final Dio _dio;

  ImageProxyService()
      : _dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      responseType: ResponseType.bytes, // 以字节形式接收图片
    ),
  );

  // 通过代理加载图片
  Future<Uint8List?> loadImageViaProxy(String imageUrl) async {
    try {
      debugPrint('通过代理加载图片: $imageUrl');

      // 移除可能导致跨域问题的头部
      final response = await _dio.get(
        imageUrl,
        options: Options(
          headers: {
            'Accept': 'image/*',
            // 移除可能引起跨域问题的头部
          },
        ),
      );

      if (response.statusCode == 200) {
        debugPrint('图片代理加载成功: $imageUrl');
        return Uint8List.fromList(response.data as List<int>);
      } else {
        debugPrint('图片代理加载失败: 状态码 ${response.statusCode}');
        return null;
      }
    } on DioException catch (e) {
      debugPrint('图片代理加载异常: $imageUrl, 错误: ${e.message}');
      return null;
    } catch (e) {
      debugPrint('图片代理加载错误: $imageUrl, 错误: $e');
      return null;
    }
  }

  // 检查图片是否可访问（不加载完整图片）
  Future<bool> checkImageAccessibility(String imageUrl) async {
    try {
      final response = await _dio.head(
        imageUrl,
        options: Options(
          headers: {
            'Accept': 'image/*',
          },
        ),
      );

      return response.statusCode == 200;
    } on DioException {
      return false;
    }
  }

  // 获取图片信息而不加载完整图片
  Future<Map<String, dynamic>?> getImageInfo(String imageUrl) async {
    try {
      final response = await _dio.head(
        imageUrl,
        options: Options(
          headers: {
            'Accept': 'image/*',
          },
        ),
      );

      if (response.statusCode == 200) {
        return {
          'contentType': response.headers['content-type']?.first,
          'contentLength': response.headers['content-length']?.first,
          'lastModified': response.headers['last-modified']?.first,
        };
      }

      return null;
    } on DioException {
      return null;
    }
  }
}