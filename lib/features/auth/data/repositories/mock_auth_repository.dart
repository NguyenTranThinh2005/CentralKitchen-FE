import 'package:injectable/injectable.dart';
import 'package:central_kitchen_fe/core/network/api_client.dart';
import 'package:central_kitchen_fe/core/network/mock_database.dart';
import 'package:central_kitchen_fe/features/auth/domain/repositories/auth_repository.dart';
import 'package:central_kitchen_fe/models/user.dart';

@Environment(Environment.dev)
@LazySingleton(as: AuthRepository)
class MockAuthRepository implements AuthRepository {
  final MockDatabase _mockDatabase;
  final TokenManager _tokenManager;
  User? _currentUser;

  MockAuthRepository(this._mockDatabase, this._tokenManager);

  @override
  Future<User> login(String email, String password) async {
    // Simulate network latency
    await Future.delayed(const Duration(milliseconds: 600));

    final cleanEmail = email.replaceAll('|demo', '').trim();
    final user = await _mockDatabase.authenticate(cleanEmail, password);
    if (user == null) {
      throw Exception('Email hoặc mật khẩu không chính xác');
    }

    _currentUser = user;
    // Save a mock JWT token
    await _tokenManager.saveToken('mock-jwt-token-for-${user.role.name}');
    return user;
  }

  @override
  Future<void> logout() async {
    await Future.delayed(const Duration(milliseconds: 300));
    _currentUser = null;
    await _tokenManager.clearToken();
  }

  @override
  Future<User?> getCurrentUser() async {
    if (_currentUser != null) return _currentUser;
    
    // Check if token manager has a token
    if (_tokenManager.hasToken) {
      // Decode user role from mock token
      final token = _tokenManager.token!;
      final parts = token.split('-');
      if (parts.length >= 5) {
        final roleStr = parts.last;
        final role = UserRole.values.firstWhere(
          (r) => r.name == roleStr,
          orElse: () => UserRole.storeStaff,
        );
        _currentUser = User(
          id: 'u_${roleStr}_1',
          name: role == UserRole.storeStaff 
              ? 'Store Staff A' 
              : role == UserRole.kitchenStaff 
                  ? 'Kitchen Operator B' 
                  : 'Main Manager C',
          email: '$roleStr@ck.com',
          role: role,
          storeId: role == UserRole.storeStaff ? 'store_franchise_1' : null,
        );
        return _currentUser;
      }
    }
    return null;
  }
}
