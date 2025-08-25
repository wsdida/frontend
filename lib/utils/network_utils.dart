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
}
