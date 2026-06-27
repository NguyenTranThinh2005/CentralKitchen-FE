import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A simple interface to manage authentication tokens.
/// In a real app, this would wrap flutter_secure_storage or shared_preferences.
@lazySingleton
class TokenManager {
  static const _tokenKey = 'auth_access_token';
  static const _refreshTokenKey = 'auth_refresh_token';
  static const _userKey = 'auth_user';
  String? _token;
  String? _refreshToken;
  bool _loaded = false;

  String? get token => _token;
  String? get refreshToken => _refreshToken;

  Future<String?> loadToken() async {
    await _loadTokens();
    return _token;
  }

  Future<String?> loadRefreshToken() async {
    await _loadTokens();
    return _refreshToken;
  }

  Future<void> _loadTokens() async {
    if (_loaded) return;

    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString(_tokenKey);
    _refreshToken = prefs.getString(_refreshTokenKey);
    _loaded = true;
  }

  Future<void> saveToken(String token) async {
    await saveTokens(accessToken: token);
  }

  Future<void> saveTokens({
    required String accessToken,
    String? refreshToken,
  }) async {
    _token = accessToken;
    if (refreshToken != null && refreshToken.isNotEmpty) {
      _refreshToken = refreshToken;
    }
    _loaded = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, accessToken);
    if (refreshToken != null && refreshToken.isNotEmpty) {
      await prefs.setString(_refreshTokenKey, refreshToken);
    }
  }

  Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user));
  }

  Future<Map<String, dynamic>?> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    final rawUser = prefs.getString(_userKey);
    if (rawUser == null || rawUser.isEmpty) return null;

    final decoded = jsonDecode(rawUser);
    if (decoded is Map<String, dynamic>) return decoded;
    return null;
  }

  Future<void> clearToken() async {
    _token = null;
    _refreshToken = null;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_refreshTokenKey);
    await prefs.remove(_userKey);
  }

  bool get hasToken => _token != null && _token!.isNotEmpty;
}

@lazySingleton
class ApiClient {
  static String get _defaultBaseUrl {
    const configured = String.fromEnvironment('API_BASE_URL');
    if (configured.isNotEmpty) return configured;

    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:5063/api';
    }

    return 'http://localhost:5063/api';
  }

  final Dio _dio;
  final TokenManager _tokenManager;

  ApiClient(this._tokenManager)
    : _dio = Dio(
        BaseOptions(
          // Local Backend
          baseUrl: _defaultBaseUrl,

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
      LogInterceptor(requestBody: true, responseBody: true),
    ]);
  }

  Dio get dio => _dio;

  dynamic unwrapData(dynamic responseData) {
    if (responseData is Map<String, dynamic> &&
        (responseData.containsKey('success') ||
            responseData.containsKey('data') ||
            responseData.containsKey('message'))) {
      final success = responseData['success'] as bool? ?? true;
      if (!success) {
        throw Exception(responseData['message'] as String? ?? 'Request failed');
      }
      return responseData['data'];
    }

    return responseData;
  }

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
