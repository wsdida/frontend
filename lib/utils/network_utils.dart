import 'package:dio/dio.dart';
import 'package:logger/logger.dart';

class NetworkUtils {
  static const String baseUrl = 'http://127.0.0.1:8080/api';
  static Dio? _dio;
  static final Logger _logger = Logger();

  // 私有构造函数，防止实例化
  NetworkUtils._();

  // 初始化 Dio 实例
  static Dio get dio {
    if (_dio == null) {
      _dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(seconds: 30),
        ),
      );
      _setupInterceptors();
    }
    return _dio!;
  }

  // 设置拦截器
  static void _setupInterceptors() {
    _dio!.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        _logger.i('请求: ${options.method} ${options.path}');
        _logger.i('请求头: ${options.headers}');
        if (options.data != null) {
          _logger.i('请求体: ${options.data}');
        }
        return handler.next(options);
      },
      onResponse: (response, handler) {
        _logger.i('响应: ${response.statusCode} ${response.requestOptions.path}');
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        _logger.e('错误: ${e.message}');
        _logger.e('错误详情: ${e.response?.data}');
        _logger.e('请求URL: ${e.requestOptions.uri}');
        _logger.e('请求体: ${e.requestOptions.data}');
        return handler.next(e);
      },
    ));
  }

  // 设置认证 token
  static void setAuthToken(String token) {
    dio.options.headers['Authorization'] = 'Bearer $token';
  }

  // 清除认证 token
  static void clearAuthToken() {
    dio.options.headers.remove('Authorization');
  }

  // 通用 GET 请求
  static Future<Response<T>> get<T>(
      String path, {
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
      }) async {
    try {
      final options = Options(headers: headers);
      return await dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _logger.e('GET 请求失败: $path, 错误: ${e.message}');
      rethrow;
    }
  }

  // 通用 POST 请求
  static Future<Response<T>> post<T>(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
      }) async {
    try {
      final options = Options(headers: headers);
      return await dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _logger.e('POST 请求失败: $path, 错误: ${e.message}');
      rethrow;
    }
  }

  // 通用 PUT 请求
  static Future<Response<T>> put<T>(
      String path, {
        dynamic data,
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
      }) async {
    try {
      final options = Options(headers: headers);
      return await dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _logger.e('PUT 请求失败: $path, 错误: ${e.message}');
      rethrow;
    }
  }

  // 通用 DELETE 请求
  static Future<Response<T>> delete<T>(
      String path, {
        Map<String, dynamic>? queryParameters,
        Map<String, dynamic>? headers,
      }) async {
    try {
      final options = Options(headers: headers);
      return await dio.delete<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      _logger.e('DELETE 请求失败: $path, 错误: ${e.message}');
      rethrow;
    }
  }

  // 专门用于图片加载的 GET 请求（处理跨域问题）
  static Future<Response> getImage(
      String imageUrl, {
        Map<String, dynamic>? headers,
        int maxRetries = 3,
      }) async {
    int retryCount = 0;

    _logger.i('开始加载图片: $imageUrl');

    while (retryCount <= maxRetries) {
      try {
        // 使用后端代理端点
        final proxyUrl = '$baseUrl/proxy/image?url=${Uri.encodeQueryComponent(imageUrl)}';
        _logger.d('使用代理端点: $proxyUrl');

        final response = await dio.get(
          proxyUrl,
          options: Options(
            headers: {
              'Accept': 'image/*',
              'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
              ...?headers,
            },
            responseType: ResponseType.bytes, // 图片数据为字节流
          ),
        );

        _logger.i('图片加载成功: $imageUrl, 状态码: ${response.statusCode}, 内容长度: ${response.data?.length ?? 0}');
        return response;

      } on DioException catch (e) {
        retryCount++;
        _logger.e('图片加载失败 (尝试 $retryCount/$maxRetries): $imageUrl, 错误类型: ${e.type}, 错误信息: ${e.message}');
        _logger.e('错误详情: ${e.response?.data}');
        _logger.e('请求URL: ${e.requestOptions.uri}');

        if (retryCount > maxRetries) {
          _logger.e('图片加载最终失败，已达到最大重试次数: $imageUrl');
          rethrow;
        }

        _logger.i('等待 ${retryCount * 2} 秒后进行第 ${retryCount + 1} 次重试');
        await Future.delayed(Duration(seconds: retryCount * 2));
      } catch (e) {
        retryCount++;
        _logger.e('图片加载出现未预期的错误 (尝试 $retryCount/$maxRetries): $imageUrl, 错误: $e');

        if (retryCount > maxRetries) {
          _logger.e('图片加载最终失败，出现未预期的错误: $imageUrl');
          rethrow;
        }

        _logger.i('等待 ${retryCount * 2} 秒后进行第 ${retryCount + 1} 次重试');
        await Future.delayed(Duration(seconds: retryCount * 2));
      }
    }

    _logger.e('图片加载失败，循环异常退出: $imageUrl');
    throw DioException(
      error: '图片加载失败，已达到最大重试次数',
      requestOptions: RequestOptions(path: imageUrl),
    );
  }

  // 检查图片URL是否有效
  static bool isValidImageUrl(String? url) {
    if (url == null || url.isEmpty) return false;

    try {
      final trimmedUrl = url.trim();
      final uri = Uri.parse(trimmedUrl);

      if (!uri.hasScheme || (uri.scheme != 'http' && uri.scheme != 'https')) {
        return false;
      }

      final path = uri.path.toLowerCase();
      return path.endsWith('.png') ||
          path.endsWith('.jpg') ||
          path.endsWith('.jpeg') ||
          path.endsWith('.gif') ||
          path.contains('cloudfront.net') ||
          path.contains('amazonaws.com') ||
          path.contains('oss.aliyuncs.com');
    } catch (e) {
      _logger.e('图片URL验证失败: $url, 错误: $e');
      return false;
    }
  }

  // 新增：代理图片请求
  static Future<String?> proxyImage(String imageUrl) async {
    if (!isValidImageUrl(imageUrl)) {
      _logger.e('无效的图片URL: $imageUrl');
      return null;
    }

    try {
      final response = await getImage(imageUrl);
      if (response.statusCode == 200) {
        _logger.i('图片代理成功: $imageUrl');
        // 返回代理后的图片 URL（在实际使用中，图片数据通常直接渲染）
        return '$baseUrl/proxy/image?url=${Uri.encodeQueryComponent(imageUrl)}';
      } else {
        _logger.e('图片代理失败: $imageUrl, 状态码: ${response.statusCode}');
        return null;
      }
    } catch (e) {
      _logger.e('图片代理错误: $imageUrl, 错误: $e');
      return null;
    }
  }
}