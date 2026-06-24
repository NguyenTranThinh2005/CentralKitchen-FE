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
      print('Chế độ Demo kích hoạt. Đang xác thực qua MockDatabase.');
      
      // Try to authenticate with MockDatabase accounts
      final mockUser = await _mockDatabase.authenticate(cleanEmail, password);
      if (mockUser != null) {
        await _tokenManager.saveToken('mock-jwt-token-for-${mockUser.role.name}');
        return mockUser;
      }
      
      // If credentials do not match predefined accounts but email/password are provided,
      // dynamically generate a fallback mock user so the developer can log in with any custom email (e.g. staff1@gmail.com).
      if (cleanEmail.isNotEmpty && password.isNotEmpty) {
        UserRole role = UserRole.storeStaff;
        if (cleanEmail.contains('kitchen')) {
          role = UserRole.kitchenStaff;
        } else if (cleanEmail.contains('manager') || cleanEmail.contains('admin')) {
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
      throw Exception('Vui lòng nhập đầy đủ email và mật khẩu cho chế độ Demo.');
    }

    // Real API Login flow (no silent mock fallback)
    final base = _apiClient.dio.options.baseUrl;
    final uri = Uri.parse(base);
    final portString = uri.hasPort ? ':${uri.port}' : '';
    final loginUrl = '${uri.scheme}://${uri.host}$portString/api/Auth/login';

    final response = await _apiClient.post(
      loginUrl,
      data: {
        'email': cleanEmail,
        'password': password,
      },
    );
    
    final responseData = response.data as Map<String, dynamic>;
    
    final success = responseData['success'] as bool? ?? true;
    if (!success) {
      final errorMessage = responseData['message'] as String? ?? 'Đăng nhập thất bại';
      throw Exception(errorMessage);
    }
    
    final envelopeData = (responseData['data'] ?? responseData) as Map<String, dynamic>;
    final token = (envelopeData['accessToken'] ?? envelopeData['AccessToken']) as String?;
    
    if (token == null || token.isEmpty) {
      throw Exception('Không nhận được token từ hệ thống');
    }
    
    await _tokenManager.saveToken(token);
    
    final user = User.fromJson(envelopeData);
    if (user.email.isEmpty) {
      return user.copyWith(email: cleanEmail);
    }
    return user;
  }

  @override
  Future<void> logout() async {
    await _tokenManager.clearToken();
  }

  @override
  Future<User?> getCurrentUser() async {
    if (!_tokenManager.hasToken) return null;
    
    // Check if the current token is a mock token
    final token = _tokenManager.token;
    if (token != null && token.startsWith('mock-jwt-token-for-')) {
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
      final responseData = response.data as Map<String, dynamic>;
      
      final dynamic dataField = responseData['data'];
      final Map<String, dynamic> userData = (dataField is Map<String, dynamic>) 
          ? dataField 
          : responseData;
      
      return User.fromJson(userData);
    } catch (e) {
      // If endpoint fails or token invalid, clear token
      await _tokenManager.clearToken();
      return null;
    }
  }
}
