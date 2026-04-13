import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final AuthRepository _authRepository;

  AuthCubit(this._authRepository) : super(AuthInitial());

  /// Check if user is already logged in by validating token with /student/me
  Future<void> checkAuthStatus() async {
    emit(AuthLoading());

    final result = await _authRepository.getCurrentUser();

    result.when(
      success: (user) => emit(AuthAuthenticated(user: user)),
      error: (message) {
        // If 401 or any auth error, clear token and go to login
        emit(AuthUnauthenticated());
      },
    );
  }

  /// Login with email and password
  Future<void> login({required String email, required String password}) async {
    emit(AuthLoading());

    final result = await _authRepository.login(
      email: email,
      password: password,
    );

    result.when(
      success: (user) => emit(AuthAuthenticated(user: user)),
      error: (message) => emit(AuthError(message)),
    );
  }

  /// Logout the current user
  Future<void> logout() async {
    emit(AuthLoading());

    final result = await _authRepository.logout();

    result.when(
      success: (_) {
        // Clear API client token
        ApiClient.instance.clearAuthToken();
        emit(AuthUnauthenticated());
      },
      error: (message) {
        // Even on error, clear state and go to login
        ApiClient.instance.clearAuthToken();
        emit(AuthUnauthenticated());
      },
    );
  }
}
