import 'package:shared_preferences/shared_preferences.dart';
import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/error/result.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Real implementation of ProfileRepository using Laravel API
class ProfileRepositoryImpl implements ProfileRepository {
  final ApiClient _apiClient;

  ProfileRepositoryImpl({ApiClient? externalClient})
      : _apiClient = externalClient ?? ApiClient();

  @override
  Future<Result<UserEntity>> getProfile() async {
    try {
      // Call GET /api/student/profile
      final response = await _apiClient.get(AppConstants.profileEndpoint);

      // Handle 401 - redirect to login handled by auth cubit
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        return Result.success(
          UserEntity(
            id: data['id'].toString(),
            name: data['name_ar'] ?? data['name'] ?? '',
            email: data['email'] ?? '',
            phone: data['phone'] as String?,
            avatarUrl: data['avatar'] as String?,
            bio: data['bio'] as String?,
          ),
        );
      }

      return Result.error(response.message ?? 'فشل جلب بيانات الملف الشخصي');
    } catch (e) {
      return Result.error('فشل الاتصال بالخادم');
    }
  }

  @override
  Future<Result<UserEntity>> updateProfile({
    String? name,
    String? phone,
    String? bio,
  }) async {
    try {
      // Call PUT /api/student/profile
      final body = <String, dynamic>{};
      if (name != null) body['name'] = name;
      if (phone != null) body['phone'] = phone;
      if (bio != null) body['bio'] = bio;

      final response = await _apiClient.put(
        AppConstants.profileEndpoint,
        body: body,
      );

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final data = response.data as Map<String, dynamic>;
        return Result.success(
          UserEntity(
            id: data['id'].toString(),
            name: data['name_ar'] ?? data['name'] ?? '',
            email: data['email'] ?? '',
            phone: data['phone'] as String?,
            avatarUrl: data['avatar'] as String?,
            bio: data['bio'] as String?,
          ),
        );
      }

      return Result.error(response.message ?? 'فشل تحديث الملف الشخصي');
    } catch (e) {
      return Result.error('فشل الاتصال بالخادم');
    }
  }
}
