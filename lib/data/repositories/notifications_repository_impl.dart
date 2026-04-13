import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/error/result.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/notifications/data/models/notification_model.dart';

/// Laravel `/api/student/notifications` (Gamification)
class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl({ApiClient? externalClient})
      : _apiClient = externalClient ?? ApiClient();

  final ApiClient _apiClient;

  @override
  Future<Result<List<AppNotificationEntity>>> getNotifications({
    String? filter,
    int limit = 50,
  }) async {
    try {
      final qs = <String, String>{'limit': '$limit'};
      if (filter != null && filter.isNotEmpty) {
        qs['filter'] = filter;
      }
      final query = qs.entries.map((e) => '${e.key}=${Uri.encodeComponent(e.value)}').join('&');
      final path =
          query.isEmpty ? AppConstants.notificationsEndpoint : '${AppConstants.notificationsEndpoint}?$query';

      final response = await _apiClient.get(path);

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (!response.success || response.data == null) {
        return Result.error(response.message ?? 'تعذر تحميل الإشعارات');
      }

      final data = response.data as Map<String, dynamic>;
      final raw = data['notifications'];
      if (raw is! List) {
        return const Result.success([]);
      }

      final list = raw
          .map((e) => _fromJson(e as Map<String, dynamic>))
          .toList();

      return Result.success(list);
    } catch (e) {
      return Result.error('فشل تحميل الإشعارات');
    }
  }

  @override
  Future<Result<int>> getUnreadCount() async {
    try {
      final response =
          await _apiClient.get(AppConstants.notificationsUnreadCountEndpoint);

      if (response.isUnauthorized || !response.success || response.data == null) {
        return const Result.success(0);
      }

      final data = response.data as Map<String, dynamic>;
      final count = data['count'];
      if (count is int) {
        return Result.success(count);
      }
      if (count is num) {
        return Result.success(count.toInt());
      }
      return const Result.success(0);
    } catch (_) {
      return const Result.success(0);
    }
  }

  @override
  Future<Result<bool>> markAsRead(String notificationId) async {
    try {
      final response = await _apiClient.post(
        '${AppConstants.notificationsEndpoint}/$notificationId/mark-read',
      );

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success) {
        return Result.error(response.message ?? 'تعذر تحديث الإشعار');
      }
      return const Result.success(true);
    } catch (e) {
      return const Result.error('فشل تحديث الإشعار');
    }
  }

  @override
  Future<Result<bool>> markAllAsRead() async {
    try {
      final response =
          await _apiClient.post(AppConstants.notificationsMarkAllReadEndpoint);

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success) {
        return Result.error(response.message ?? 'تعذر تحديث الإشعارات');
      }
      return const Result.success(true);
    } catch (e) {
      return const Result.error('فشل تحديث الإشعارات');
    }
  }

  AppNotificationEntity _fromJson(Map<String, dynamic> json) {
    final created = json['created_at'] as String?;
    DateTime date;
    if (created != null) {
      date = DateTime.tryParse(created) ?? DateTime.now();
    } else {
      date = DateTime.now();
    }

    return AppNotificationEntity(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? '',
      body: (json['body'] ?? json['message']) as String? ?? '',
      date: date,
      isRead: json['is_read'] as bool? ?? false,
      type: _parseType(json['type'] as String?),
      relatedId: json['related_id']?.toString(),
      imageUrl: json['image_url'] as String?,
    );
  }

  NotificationType _parseType(String? t) {
    switch (t?.toLowerCase()) {
      case 'course':
        return NotificationType.course;
      case 'payment':
        return NotificationType.payment;
      case 'exam':
      case 'quiz':
        return NotificationType.exam;
      case 'invoice':
        return NotificationType.invoice;
      case 'announcement':
        return NotificationType.announcement;
      default:
        return NotificationType.system;
    }
  }
}
