import 'package:injectable/injectable.dart';
import 'package:central_kitchen_fe/core/network/api_client.dart';
import 'package:central_kitchen_fe/core/network/mock_database.dart';
import 'package:central_kitchen_fe/features/auth/domain/repositories/auth_repository.dart';
import 'package:central_kitchen_fe/models/user.dart';

@Environment(Environment.prod)
@LazySingleton(as: AuthRepository)
class ApiAuthRepository implements AuthRepository {
  final ApiClient _apiClient;
  final TokenManager _tokenManager;
  final MockDatabase _mockDatabase;

  ApiAuthRepository(this._apiClient, this._tokenManager, this._mockDatabase);

  @override
  Future<User> login(String email, String password) async {
    final isDemo = email.contains('|demo');
    final cleanEmail = email.replaceAll('|demo', '').trim();

    if (isDemo) {
      // Try to authenticate with MockDatabase accounts
      final mockUser = await _mockDatabase.authenticate(cleanEmail, password);
      if (mockUser != null) {
        await _tokenManager.saveToken(
          'mock-jwt-token-for-${mockUser.role.name}',
        );
        return mockUser;
      }

      // If credentials do not match predefined accounts but email/password are provided,
      // dynamically generate a fallback mock user so the developer can log in with any custom email (e.g. staff1@gmail.com).
      if (cleanEmail.isNotEmpty && password.isNotEmpty) {
        UserRole role = UserRole.storeStaff;
        if (cleanEmail.contains('kitchen')) {
          role = UserRole.kitchenStaff;
        } else if (cleanEmail.contains('manager') ||
            cleanEmail.contains('admin')) {
          role = UserRole.manager;
        } else if (cleanEmail.contains('staff')) {
          if (cleanEmail.contains('staff2')) {
            role = UserRole.kitchenStaff;
          } else {
            role = UserRole.storeStaff;
          }
        }

        final fallbackUser = User(
          id: 'mock_fallback_${role.name}_id',
          name: 'Tài khoản Demo (${cleanEmail.split('@').first})',
          email: cleanEmail,
          role: role,
          storeId: role == UserRole.storeStaff ? 'store_franchise_1' : null,
        );
        await _tokenManager.saveToken('mock-jwt-token-for-${role.name}');
        return fallbackUser;
      }
      throw Exception(
        'Vui lòng nhập đầy đủ email và mật khẩu cho chế độ Demo.',
      );
    }

    // Real API Login flow (no silent mock fallback)
    final response = await _apiClient.post(
      '/auth/login',
      data: {'email': cleanEmail, 'password': password},
    );

    final envelopeData =
        _apiClient.unwrapData(response.data) as Map<String, dynamic>;
    final token =
        (envelopeData['accessToken'] ?? envelopeData['AccessToken']) as String?;

    if (token == null || token.isEmpty) {
      throw Exception('Không nhận được token từ hệ thống');
    }

    final refreshToken =
        (envelopeData['refreshToken'] ?? envelopeData['RefreshToken'])
            as String?;
    await _tokenManager.saveTokens(
      accessToken: token,
      refreshToken: refreshToken,
    );

    final user = User.fromJson(envelopeData);
    final resolvedUser = user.email.isEmpty
        ? user.copyWith(email: cleanEmail)
        : user;
    await _tokenManager.saveUser(resolvedUser.toJson());
    return resolvedUser;
  }

  Future<User?> _refreshSession() async {
    final refreshToken = await _tokenManager.loadRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) return null;

    try {
      final refreshResponse = await _apiClient.post(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );
      final envelopeData =
          _apiClient.unwrapData(refreshResponse.data) as Map<String, dynamic>;
      final accessToken =
          (envelopeData['accessToken'] ?? envelopeData['AccessToken'])
              as String?;
      if (accessToken == null || accessToken.isEmpty) return null;

      final newRefreshToken =
          (envelopeData['refreshToken'] ?? envelopeData['RefreshToken'])
              as String?;
      await _tokenManager.saveTokens(
        accessToken: accessToken,
        refreshToken: newRefreshToken ?? refreshToken,
      );

      final meResponse = await _apiClient.get('/auth/me');
      final userData =
          _apiClient.unwrapData(meResponse.data) as Map<String, dynamic>;
      final user = User.fromJson(userData);
      await _tokenManager.saveUser(user.toJson());
      return user;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> logout() async {
    await _tokenManager.clearToken();
  }

  @override
  Future<User?> getCurrentUser() async {
    final token = await _tokenManager.loadToken();
    if (token == null || token.isEmpty) return null;

    final cachedUserData = await _tokenManager.loadUser();
    final cachedUser = cachedUserData != null
        ? User.fromJson(cachedUserData)
        : null;

    // Check if the current token is a mock token
    if (token.startsWith('mock-jwt-token-for-')) {
      final roleStr = token.replaceFirst('mock-jwt-token-for-', '');
      final role = UserRole.values.firstWhere(
        (r) => r.name == roleStr,
        orElse: () => UserRole.storeStaff,
      );
      return User(
        id: 'mock_fallback_${role.name}_id',
        name: 'Tài khoản Demo ($roleStr)',
        email: 'demo@ck.com',
        role: role,
        storeId: role == UserRole.storeStaff ? 'store_franchise_1' : null,
      );
    }

    try {
      final response = await _apiClient.get('/auth/me');
      final userData =
          _apiClient.unwrapData(response.data) as Map<String, dynamic>;
      final user = User.fromJson(userData);
      await _tokenManager.saveUser(user.toJson());
      return user;
    } catch (e) {
      final refreshedUser = await _refreshSession();
      if (refreshedUser != null) return refreshedUser;
      if (cachedUser != null) return cachedUser;

      await _tokenManager.clearToken();
      return null;
    }
  }
}
