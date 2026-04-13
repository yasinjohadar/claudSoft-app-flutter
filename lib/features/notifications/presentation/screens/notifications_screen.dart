import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/notifications/data/models/notification_model.dart';
import 'package:claudsoft_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:claudsoft_app/features/notifications/presentation/cubit/notifications_state.dart';
import 'package:claudsoft_app/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';

/// Notifications screen with tabs filtering
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    return BlocProvider(
      create: (context) => NotificationsCubit(
            context.read<NotificationsRepository>(),
          )
            ..loadNotifications(),
      child: CommonScaffold(
        title: 'الإشعارات',
        actions: [
          BlocBuilder<NotificationsCubit, NotificationsState>(
            builder: (context, state) {
              if (state is NotificationsLoaded && state.unreadCount > 0) {
                return TextButton(
                  onPressed: () async {
                    await context.read<NotificationsCubit>().markAllAsRead();
                    if (context.mounted) {
                      await context
                          .read<UnreadNotificationsCubit>()
                          .refresh();
                    }
                  },
                  child: Text(
                    'تحديد الكل كمقروء',
                    style: AppTextStyles.labelMedium.copyWith(
                      color: glass.primaryBlue,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
        body: BlocBuilder<NotificationsCubit, NotificationsState>(
          builder: (context, state) {
            if (state is NotificationsLoading) {
              return const LoadingIndicator(message: 'جاري تحميل الإشعارات...');
            }

            if (state is NotificationsError) {
              return ErrorState(
                message: state.message,
                onRetry: () =>
                    context.read<NotificationsCubit>().loadNotifications(),
              );
            }

            if (state is NotificationsLoaded) {
              return DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.fromLTRB(16, 16, 16, 16),
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: glass.cardColorStrong,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: glass.borderColor),
                      ),
                      child: TabBar(
                        isScrollable: true,
                        labelColor: Colors.white,
                        unselectedLabelColor: glass.textHint,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: glass.primaryBlue,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: glass.primaryBlue.withValues(alpha: 0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        dividerColor: Colors.transparent,
                        labelPadding: const EdgeInsets.symmetric(horizontal: 20),
                        tabs: [
                          Tab(text: 'الكل (${state.allNotifications.length})'),
                          Tab(text: 'غير مقروءة (${state.unreadNotifications.length})'),
                          Tab(text: 'مقروءة (${state.readNotifications.length})'),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _NotificationsList(
                            notifications: state.allNotifications,
                          ),
                          _NotificationsList(
                            notifications: state.unreadNotifications,
                          ),
                          _NotificationsList(
                            notifications: state.readNotifications,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _NotificationsList extends StatelessWidget {
  final List<AppNotificationEntity> notifications;

  const _NotificationsList({required this.notifications});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    if (notifications.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_rounded,
              size: 80,
              color: glass.emptyStateIcon,
            ),
            const SizedBox(height: 20),
            Text(
              'لا توجد إشعارات حالياً',
              style: AppTextStyles.heading3.copyWith(
                color: glass.emptyStateText,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'سنوافيك بكل جديد هنا فور وصوله',
              style: AppTextStyles.bodyMedium.copyWith(
                color: glass.textHint,
              ),
            ),
          ],
        ),
      );
    }

    // Group notifications by date
    final grouped = _groupByDate(notifications);

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: grouped.length,
      itemBuilder: (context, index) {
        final entry = grouped.entries.elementAt(index);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _DateHeader(dateLabel: entry.key),
            ...entry.value.map(
              (notification) => _NotificationCard(notification: notification),
            ),
            const SizedBox(height: 8),
          ],
        );
      },
    );
  }

  Map<String, List<AppNotificationEntity>> _groupByDate(
    List<AppNotificationEntity> notifications,
  ) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));

    final grouped = <String, List<AppNotificationEntity>>{};

    for (final notification in notifications) {
      final notifDate = DateTime(
        notification.date.year,
        notification.date.month,
        notification.date.day,
      );

      String label;
      if (notifDate == today) {
        label = 'اليوم';
      } else if (notifDate == yesterday) {
        label = 'أمس';
      } else {
        label = _formatDate(notification.date);
      }

      grouped.putIfAbsent(label, () => []).add(notification);
    }

    return grouped;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _DateHeader extends StatelessWidget {
  final String dateLabel;

  const _DateHeader({required this.dateLabel});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 16, 8, 8),
      child: Text(
        dateLabel,
        style: AppTextStyles.labelLarge.copyWith(
          color: glass.textSecondary,
          fontWeight: FontWeight.w900,
          letterSpacing: 1.2,
        ),
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  final AppNotificationEntity notification;

  const _NotificationCard({required this.notification});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    final isUnread = !notification.isRead;
    final typeColor = _getTypeColor();

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isUnread ? glass.cardColorStrong : glass.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isUnread 
            ? typeColor.withValues(alpha: 0.4) 
            : glass.borderColor,
          width: isUnread ? 1.5 : 1.0,
        ),
        boxShadow: [
          if (isUnread)
            BoxShadow(
              color: typeColor.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: InkWell(
          onTap: () async => _handleNotificationTap(context),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon with premium background
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: glass.capsuleColor(typeColor),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: glass.capsuleBorder(typeColor)),
                  ),
                  child: Icon(
                    _getTypeIcon(),
                    color: typeColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: glass.textPrimary,
                                fontWeight: isUnread ? FontWeight.w900 : FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (isUnread)
                            Container(
                              width: 10,
                              height: 10,
                              decoration: BoxDecoration(
                                color: typeColor,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: typeColor.withValues(alpha: 0.5),
                                    blurRadius: 4,
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.body,
                        style: AppTextStyles.bodySmall.copyWith(
                          color: glass.textSecondary,
                          height: 1.4,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.access_time_rounded,
                                size: 14,
                                color: glass.textHint,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _getTimeAgo(notification.date),
                                style: AppTextStyles.labelMedium.copyWith(
                                  color: glass.textHint,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: glass.capsuleColor(typeColor),
                              borderRadius: BorderRadius.circular(20),
                              border: Border.all(color: glass.capsuleBorder(typeColor)),
                            ),
                            child: Text(
                              _getTypeName(),
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: typeColor,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _handleNotificationTap(BuildContext context) async {
    await context.read<NotificationsCubit>().markAsRead(notification.id);
    if (context.mounted) {
      await context.read<UnreadNotificationsCubit>().refresh();
    }

    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم فتح: ${notification.title}'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  IconData _getTypeIcon() {
    switch (notification.type) {
      case NotificationType.course:
        return Icons.school;
      case NotificationType.payment:
        return Icons.payment;
      case NotificationType.exam:
        return Icons.quiz;
      case NotificationType.invoice:
        return Icons.receipt_long;
      case NotificationType.announcement:
        return Icons.campaign;
      case NotificationType.system:
        return Icons.settings;
    }
  }

  Color _getTypeColor() {
    switch (notification.type) {
      case NotificationType.course:
        return Colors.blue;
      case NotificationType.payment:
        return Colors.green;
      case NotificationType.exam:
        return Colors.purple;
      case NotificationType.invoice:
        return Colors.orange;
      case NotificationType.announcement:
        return Colors.teal;
      case NotificationType.system:
        return Colors.grey;
    }
  }

  String _getTypeName() {
    switch (notification.type) {
      case NotificationType.course:
        return 'دورة';
      case NotificationType.payment:
        return 'دفع';
      case NotificationType.exam:
        return 'اختبار';
      case NotificationType.invoice:
        return 'فاتورة';
      case NotificationType.announcement:
        return 'إعلان';
      case NotificationType.system:
        return 'نظام';
    }
  }

  String _getTimeAgo(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inMinutes < 60) {
      return 'منذ ${difference.inMinutes} دقيقة';
    } else if (difference.inHours < 24) {
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} يوم';
    } else {
      return _formatDate(date);
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}
