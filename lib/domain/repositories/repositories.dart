import 'package:equatable/equatable.dart';
import 'package:claudsoft_app/core/error/result.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_api_models.dart';
import 'package:claudsoft_app/features/notifications/data/models/notification_model.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Auth repository interface
abstract class AuthRepository {
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Result<bool>> logout();

  Future<Result<UserEntity>> getCurrentUser();

  Future<bool> isLoggedIn();
}

/// Courses repository interface
abstract class CoursesRepository {
  Future<Result<List<CourseEntity>>> getCourses({String? categoryId});

  Future<Result<List<CourseEntity>>> getFeaturedCourses();

  Future<Result<CourseEntity>> getCourseById(String id);

  /// Get enrolled courses with progress (from /api/student/courses)
  Future<Result<List<EnrolledCourseEntity>>> getEnrolledCourses();

  Future<Result<void>> enrollInCourse(String courseId);

  Future<Result<void>> unenrollFromCourse(String courseId);

  /// إحصائيات التقدم وإمكانية الشهادة (`GET .../courses/{id}/progress`)
  Future<Result<CourseProgressApiStats>> getCourseProgress(String courseId);

  /// اختبار — معاينة (`GET .../quizzes/{id}/preview`)
  Future<Result<QuizPreviewData>> getQuizPreview(String quizId);

  /// بدء أو استئناف محاولة (`POST .../quizzes/{id}/start`)
  Future<Result<QuizStartData>> startQuiz(
    String quizId, {
    String? quizPassword,
  });

  /// أسئلة محاولة جارية أو ملخص عند الاكتمال (`GET .../quizzes/attempts/{id}`)
  Future<Result<QuizAttemptLoadResult>> getQuizAttempt(String attemptId);

  /// حفظ إجابة واحدة (اختياري — استئناف لاحقاً)
  Future<Result<void>> saveQuizAnswer(
    String attemptId,
    String questionId,
    dynamic answer,
  );

  /// تسليم وتصحيح على السيرفر (`POST .../submit`)
  Future<Result<QuizSubmitResultData>> submitQuiz(
    String attemptId,
    Map<String, dynamic> answers,
  );

  /// تحديد وحدة كمكتملة (نسبة إكمال الكورس تُحدَّث على السيرفر)
  Future<Result<ModuleProgressMarkResult>> markModuleComplete(String moduleId);

  /// إلغاء إكمال وحدة
  Future<Result<ModuleProgressMarkResult>> markModuleIncomplete(String moduleId);

  /// قائمة محاولات الاختبارات (`GET .../quizzes/attempts`)
  Future<Result<QuizAttemptsListResult>> getMyQuizAttempts({
    int page = 1,
    int perPage = 20,
    String? status, // completed, in_progress
    String? result, // passed, failed
  });
}

/// نتيجة `POST .../modules/{id}/mark-complete|mark-incomplete`
class ModuleProgressMarkResult extends Equatable {
  final double completionPercentage;
  final bool isCompleted;

  const ModuleProgressMarkResult({
    required this.completionPercentage,
    required this.isCompleted,
  });

  @override
  List<Object?> get props => [completionPercentage, isCompleted];
}

/// نتيجة قائمة محاولات الاختبارات
class QuizAttemptsListResult extends Equatable {
  final List<QuizAttemptSummary> items;
  final int total;
  final int perPage;
  final int currentPage;
  final int lastPage;
  final bool hasMore;

  const QuizAttemptsListResult({
    required this.items,
    required this.total,
    required this.perPage,
    required this.currentPage,
    required this.lastPage,
    required this.hasMore,
  });

  @override
  List<Object?> get props => [items, total, perPage, currentPage, lastPage, hasMore];
}

/// ملخص محاولة اختبار واحدة
class QuizAttemptSummary extends Equatable {
  final int id;
  final int quizId;
  final String quizTitle;
  final int? courseId;
  final String courseTitle;
  final String status; // completed, in_progress
  final bool passed;
  final double totalScore;
  final double maxScore;
  final double percentageScore;
  final DateTime? startedAt;
  final DateTime? completedAt;
  final int? timeSpent;

  const QuizAttemptSummary({
    required this.id,
    required this.quizId,
    required this.quizTitle,
    this.courseId,
    required this.courseTitle,
    required this.status,
    required this.passed,
    required this.totalScore,
    required this.maxScore,
    required this.percentageScore,
    this.startedAt,
    this.completedAt,
    this.timeSpent,
  });

  factory QuizAttemptSummary.fromJson(Map<String, dynamic> json) {
    return QuizAttemptSummary(
      id: json['id'] as int,
      quizId: json['quiz_id'] as int,
      quizTitle: json['quiz_title'] as String? ?? '',
      courseId: json['course_id'] as int?,
      courseTitle: json['course_title'] as String? ?? '',
      status: json['status'] as String? ?? '',
      passed: json['passed'] as bool? ?? false,
      totalScore: (json['total_score'] as num?)?.toDouble() ?? 0,
      maxScore: (json['max_score'] as num?)?.toDouble() ?? 0,
      percentageScore: (json['percentage_score'] as num?)?.toDouble() ?? 0,
      startedAt: json['started_at'] != null ? DateTime.tryParse(json['started_at'] as String) : null,
      completedAt: json['completed_at'] != null ? DateTime.tryParse(json['completed_at'] as String) : null,
      timeSpent: json['time_spent'] as int?,
    );
  }

  int get score => totalScore.round();

  @override
  List<Object?> get props => [
        id, quizId, quizTitle, courseId, courseTitle, status, passed,
        totalScore, maxScore, percentageScore, startedAt, completedAt, timeSpent,
      ];
}

/// إحصائيات من API التقدم
class CourseProgressApiStats extends Equatable {
  final double completionPercentage;
  final int totalModules;
  final int completedModules;
  final double? averageScore;
  final int? timeSpent;
  final bool canGetCertificate;

  const CourseProgressApiStats({
    required this.completionPercentage,
    required this.totalModules,
    required this.completedModules,
    this.averageScore,
    this.timeSpent,
    required this.canGetCertificate,
  });

  @override
  List<Object?> get props => [
        completionPercentage,
        totalModules,
        completedModules,
        averageScore,
        timeSpent,
        canGetCertificate,
      ];
}

/// مورد خارجي من المكتبة
class ExternalResourceItem extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String resourceType;
  final String? resourceUrl;
  final String? openUrl;

  const ExternalResourceItem({
    required this.id,
    required this.title,
    this.description,
    required this.resourceType,
    this.resourceUrl,
    this.openUrl,
  });

  @override
  List<Object?> get props =>
      [id, title, description, resourceType, resourceUrl, openUrl];
}

/// Invoices repository interface
abstract class InvoicesRepository {
  Future<Result<InvoicesListResult>> getInvoices({
    int page = 1,
    int perPage = 30,
    String? status,
  });

  Future<Result<InvoiceEntity>> getInvoiceById(String id);
}

/// Payments repository interface
abstract class PaymentsRepository {
  Future<Result<PaymentsListResult>> getPayments({
    int page = 1,
    int perPage = 30,
    String? status,
  });

  Future<Result<PaymentEntity>> getPaymentById(String id);
}

/// مكتبة الموارد الخارجية
abstract class ExternalResourcesRepository {
  Future<Result<List<ExternalResourceItem>>> getResources({
    int page = 1,
    String? search,
  });
}

/// Categories repository interface
abstract class CategoriesRepository {
  Future<Result<List<CategoryEntity>>> getCategories();

  Future<Result<CategoryEntity>> getCategoryById(String id);
}

/// Profile repository interface
abstract class ProfileRepository {
  Future<Result<UserEntity>> getProfile();

  Future<Result<UserEntity>> updateProfile({
    String? name,
    String? phone,
    String? bio,
  });
}

/// Student notifications (Laravel Gamification)
abstract class NotificationsRepository {
  Future<Result<List<AppNotificationEntity>>> getNotifications({
    String? filter,
    int limit = 50,
  });

  Future<Result<int>> getUnreadCount();

  Future<Result<bool>> markAsRead(String notificationId);

  Future<Result<bool>> markAllAsRead();
}
