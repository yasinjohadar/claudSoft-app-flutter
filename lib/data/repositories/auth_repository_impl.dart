import 'package:shared_preferences/shared_preferences.dart';
import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/error/result.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Real implementation of AuthRepository using Laravel Sanctum API
class AuthRepositoryImpl implements AuthRepository {
  final ApiClient _apiClient;

  AuthRepositoryImpl({ApiClient? externalClient})
      : _apiClient = externalClient ?? ApiClient();

  @override
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      // Call Laravel API: POST /api/student/login
      final response = await _apiClient.post(
        AppConstants.loginEndpoint,
        body: {
          'email': email,
          'password': password,
        },
      );

      // Check for 401 unauthorized
      if (response.isUnauthorized) {
        await _apiClient.deleteToken();
        return const Result.error('بيانات الدخول غير صحيحة');
      }

      if (response.success && response.token != null) {
        // Save token securely
        await _apiClient.saveToken(response.token!);

        // Get user data from response
        final userData = response.userData;
        if (userData != null) {
          // Save logged in state
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool(AppConstants.keyIsLoggedIn, true);
          await prefs.setInt('user_id', userData.id);

          return Result.success(
            UserEntity(
              id: userData.id.toString(),
              name: userData.displayName,
              email: userData.email,
              avatarUrl: userData.avatar,
            ),
          );
        }
      }

      // Login failed - return error message
      return Result.error(response.message ?? 'فشل تسجيل الدخول');
    } catch (e) {
      return Result.error('فشل الاتصال بالخادم: ${e.toString()}');
    }
  }

  @override
  Future<Result<bool>> logout() async {
    try {
      // Call logout API: POST /api/student/logout
      await _apiClient.post(AppConstants.logoutEndpoint);
    } catch (_) {
      // Ignore API errors on logout
    }

    // Clear local storage regardless of API result
    await _apiClient.deleteToken();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.keyIsLoggedIn);
    await prefs.remove('user_id');

    return const Result.success(true);
  }

  @override
  Future<Result<UserEntity>> getCurrentUser() async {
    try {
      // Call /api/student/me to validate token and get user
      final response = await _apiClient.get(AppConstants.meEndpoint);

      // Handle 401 - token expired or invalid
      if (response.isUnauthorized) {
        await _apiClient.deleteToken();
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove(AppConstants.keyIsLoggedIn);
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.userData != null) {
        final userData = response.userData!;
        return Result.success(
          UserEntity(
            id: userData.id.toString(),
            name: userData.displayName,
            email: userData.email,
            avatarUrl: userData.avatar,
          ),
        );
      }

      return Result.error(response.message ?? 'فشل جلب بيانات المستخدم');
    } catch (e) {
      return Result.error('فشل الاتصال بالخادم');
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      await _apiClient.loadToken();
      return _apiClient.hasAuthToken;
    } catch (e) {
      return false;
    }
  }
}
