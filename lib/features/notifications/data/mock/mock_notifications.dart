import 'package:claudsoft_app/features/notifications/data/models/notification_model.dart';

/// Mock notifications data
class MockNotifications {
  static final List<AppNotificationEntity> notifications = [
    // Unread notifications
    AppNotificationEntity(
      id: 'N-001',
      title: '🎉 مبروك! لقد أتممت الاختبار',
      body: 'لقد حصلت على درجة 9/10 في اختبار Python',
      date: DateTime.now().subtract(const Duration(hours: 2)),
      isRead: false,
      type: NotificationType.exam,
      relatedId: 'EX-003',
    ),
    AppNotificationEntity(
      id: 'N-002',
      title: '💳 تم تأكيد الدفع بنجاح',
      body: 'تم دفع 299.00 ر.س بنجاح. الفاتورة: INV-001',
      date: DateTime.now().subtract(const Duration(hours: 5)),
      isRead: false,
      type: NotificationType.payment,
      relatedId: 'PAY-001',
    ),
    AppNotificationEntity(
      id: 'N-003',
      title: '📚 دورة جديدة متاحة',
      body: 'تم إضافة دورة "أساسيات الذكاء الاصطناعي" - سجل الآن!',
      date: DateTime.now().subtract(const Duration(hours: 8)),
      isRead: false,
      type: NotificationType.course,
      relatedId: '5',
    ),
    AppNotificationEntity(
      id: 'N-004',
      title: '🔔 تذكير: فاتورة معلقة',
      body: 'لديك فاتورة غير مدفوعة بقيمة 349.00 ر.س - تاريخ الاستحقاق: 20 أبريل',
      date: DateTime.now().subtract(const Duration(days: 1)),
      isRead: false,
      type: NotificationType.invoice,
      relatedId: 'INV-002',
    ),

    // Read notifications
    AppNotificationEntity(
      id: 'N-005',
      title: '✅ تم فتح درس جديد',
      body: 'درس "إدارة الحالة" أصبح متاح الآن في دورة Flutter',
      date: DateTime.now().subtract(const Duration(days: 2)),
      isRead: true,
      type: NotificationType.course,
      relatedId: '1',
    ),
    AppNotificationEntity(
      id: 'N-006',
      title: '📊 تقدمك لهذا الأسبوع',
      body: 'لقد أتممت 3 دروس وحققت تقدم 15% هذا الأسبوع._keep_it_up!',
      date: DateTime.now().subtract(const Duration(days: 3)),
      isRead: true,
      type: NotificationType.announcement,
    ),
    AppNotificationEntity(
      id: 'N-007',
      title: '🎓恭喜! حصلت على شهادة',
      body: 'تم إصدار شهادة إتمام دورة React.js - يمكنك الآن تحميلها',
      date: DateTime.now().subtract(const Duration(days: 5)),
      isRead: true,
      type: NotificationType.course,
      relatedId: '2',
    ),
    AppNotificationEntity(
      id: 'N-008',
      title: '💰 خصم خاص 20%',
      body: 'احصل على خصم 20% على جميع دورات الحوسبة السحابية - العرض ساري لمدة أسبوع',
      date: DateTime.now().subtract(const Duration(days: 7)),
      isRead: true,
      type: NotificationType.announcement,
    ),
    AppNotificationEntity(
      id: 'N-009',
      title: '🔐 تم تحديث الأمان',
      body: 'تم تحديث كلمة المرور الخاصة بك بنجاح',
      date: DateTime.now().subtract(const Duration(days: 10)),
      isRead: true,
      type: NotificationType.system,
    ),
    AppNotificationEntity(
      id: 'N-010',
      title: '📝 اختبار جديد متاح',
      body: 'تم إضافة اختبار جديد في دورة "أساسيات Python" - جربه الآن!',
      date: DateTime.now().subtract(const Duration(days: 12)),
      isRead: true,
      type: NotificationType.exam,
      relatedId: 'quiz_1',
    ),
  ];

  static List<AppNotificationEntity> get unreadNotifications =>
      notifications.where((n) => !n.isRead).toList();

  static List<AppNotificationEntity> get readNotifications =>
      notifications.where((n) => n.isRead).toList();

  static int get unreadCount => unreadNotifications.length;

  static List<AppNotificationEntity> getNotificationsByType(NotificationType type) =>
      notifications.where((n) => n.type == type).toList();

  static AppNotificationEntity? getById(String id) {
    try {
      return notifications.firstWhere((n) => n.id == id);
    } catch (_) {
      return null;
    }
  }
}
