import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

/// A simple interface to manage authentication tokens.
/// In a real app, this would wrap flutter_secure_storage or shared_preferences.
@lazySingleton
class TokenManager {
  String? _token;

  String? get token => _token;

  Future<void> saveToken(String token) async {
    _token = token;
  }

  Future<void> clearToken() async {
    _token = null;
  }

  bool get hasToken => _token != null && _token!.isNotEmpty;
}

@lazySingleton
class ApiClient {
  final Dio _dio;
  final TokenManager _tokenManager;

  ApiClient(this._tokenManager)
      : _dio = Dio(
          BaseOptions(
            // Local Backend
            baseUrl: 'http://localhost:5063/api/v1',

            connectTimeout: const Duration(seconds: 15),
            receiveTimeout: const Duration(seconds: 15),

            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
            },
          ),
        ) {
    _dio.interceptors.addAll([
      _AuthInterceptor(_tokenManager),
      LogInterceptor(
        requestBody: true,
        responseBody: true,
      ),
    ]);
  }

  Dio get dio => _dio;

  // GET Request
  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _dio.get<T>(
      path,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  // POST Request
  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _dio.post<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  // PUT Request
  Future<Response<T>> put<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _dio.put<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }

  // DELETE Request
  Future<Response<T>> delete<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    return _dio.delete<T>(
      path,
      data: data,
      queryParameters: queryParameters,
      options: options,
      cancelToken: cancelToken,
    );
  }
}

/// Interceptor to automatically inject JWT Bearer Token into headers.
class _AuthInterceptor extends Interceptor {
  final TokenManager _tokenManager;

  _AuthInterceptor(this._tokenManager);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final token = _tokenManager.token;

    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    super.onRequest(options, handler);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401) {
      // TODO: Handle token expiration if needed
    }

    super.onError(err, handler);
  }
}