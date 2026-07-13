import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:central_kitchen_fe/features/auth/domain/repositories/auth_repository.dart';
import 'package:central_kitchen_fe/core/network/api_client.dart';
import 'auth_state.dart';

@injectable
class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;
  final TokenManager _tokenManager;
  StreamSubscription? _tokenSubscription;

  AuthCubit(this._authRepository, this._tokenManager) : super(const AuthInitial()) {
    _tokenSubscription = _tokenManager.onTokenExpired.listen((_) {
      logout();
    });
  }

  /// Checks if a user session is active (e.g. valid cached token).
  Future<void> checkAuth() async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.getCurrentUser();
      if (user != null) {
        emit(Authenticated(user, justLoggedIn: false));
      } else {
        emit(const Unauthenticated());
      }
    } catch (e) {
      emit(const Unauthenticated());
    }
  }

  /// Attempts credentials login.
  Future<void> login(String email, String password) async {
    emit(const AuthLoading());
    try {
      final user = await _authRepository.login(email, password);
      emit(Authenticated(user, justLoggedIn: true));
    } catch (e) {
      emit(AuthError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  /// Logs out the active user and clears cached authentication details.
  Future<void> logout() async {
    emit(const AuthLoading());
    try {
      await _authRepository.logout();
      emit(const Unauthenticated());
    } catch (e) {
      emit(const Unauthenticated());
    }
  }

  @override
  Future<void> close() {
    _tokenSubscription?.cancel();
    return super.close();
  }
}
