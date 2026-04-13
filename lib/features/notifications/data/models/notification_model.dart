import 'package:equatable/equatable.dart';

/// Notification type enum
enum NotificationType {
  course,
  payment,
  exam,
  invoice,
  announcement,
  system,
}

/// App notification model
class AppNotificationEntity extends Equatable {
  final String id;
  final String title;
  final String body;
  final DateTime date;
  final bool isRead;
  final NotificationType type;
  final String? relatedId;
  final String? imageUrl;

  const AppNotificationEntity({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.isRead = false,
    required this.type,
    this.relatedId,
    this.imageUrl,
  });

  AppNotificationEntity copyWith({
    String? id,
    String? title,
    String? body,
    DateTime? date,
    bool? isRead,
    NotificationType? type,
    String? relatedId,
    String? imageUrl,
  }) {
    return AppNotificationEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      body: body ?? this.body,
      date: date ?? this.date,
      isRead: isRead ?? this.isRead,
      type: type ?? this.type,
      relatedId: relatedId ?? this.relatedId,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }

  @override
  List<Object?> get props =>
      [id, title, body, date, isRead, type, relatedId, imageUrl];
}
