import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/error/result.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/data/mock/mock.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_api_models.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Implementation of CoursesRepository using Laravel API
class CoursesRepositoryImpl implements CoursesRepository {
  final ApiClient _apiClient;

  CoursesRepositoryImpl({ApiClient? externalClient})
      : _apiClient = externalClient ?? ApiClient();

  @override
  Future<Result<List<CourseEntity>>> getCourses({String? categoryId}) async {
    try {
      // Call GET /api/student/catalog (all courses) or /api/student/courses (enrolled)
      final response = await _apiClient.get(AppConstants.catalogEndpoint);

      // Handle 401 - token expired
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final data = response.data;
        List<dynamic> dataList;

        // Handle both {courses: [...]} and [...] response formats
        if (data is Map && data.containsKey('courses')) {
          dataList = data['courses'] as List<dynamic>;
        } else if (data is List) {
          dataList = data;
        } else {
          dataList = [];
        }

        var courses = dataList.map((json) {
          return _parseCourse(json as Map<String, dynamic>);
        }).toList();

        // Filter by category if provided
        if (categoryId != null) {
          courses = courses.where((c) => c.categoryId == categoryId).toList();
        }

        return Result.success(courses);
      }

      // Fallback to mock data
      return _getMockCourses(categoryId);
    } catch (e) {
      // Fallback to mock data on connection error
      return _getMockCourses(categoryId);
    }
  }

  @override
  Future<Result<List<CourseEntity>>> getFeaturedCourses() async {
    try {
      final response = await _apiClient.get(AppConstants.catalogEndpoint);

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final data = response.data;
        List<dynamic> dataList;

        if (data is Map && data.containsKey('courses')) {
          dataList = data['courses'] as List<dynamic>;
        } else if (data is List) {
          dataList = data;
        } else {
          dataList = [];
        }

        final courses = dataList
            .map((json) => _parseCourse(json as Map<String, dynamic>))
            .where((c) => c.rating != null && c.rating! >= 4.0)
            .take(4)
            .toList();

        if (courses.isNotEmpty) {
          return Result.success(courses);
        }
      }

      // Fallback to mock data
      return _getMockFeaturedCourses();
    } catch (e) {
      return _getMockFeaturedCourses();
    }
  }

  @override
  Future<Result<CourseEntity>> getCourseById(String id) async {
    try {
      // Call GET /api/student/catalog/{id} or similar endpoint
      final response = await _apiClient.get('${AppConstants.catalogEndpoint}/$id');

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final course = _parseCourse(response.data as Map<String, dynamic>);
        return Result.success(course);
      }

      // Fallback to mock
      return _getMockCourseById(id);
    } catch (e) {
      return _getMockCourseById(id);
    }
  }

  @override
  Future<Result<List<EnrolledCourseEntity>>> getEnrolledCourses() async {
    try {
      // Call GET /api/student/courses (enrolled courses with sections)
      final response = await _apiClient.get(AppConstants.coursesEndpoint);

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }

      if (response.success && response.data != null) {
        final data = response.data;
        List<dynamic> coursesList;

        if (data is Map && data.containsKey('courses')) {
          coursesList = data['courses'] as List<dynamic>;
        } else if (data is List) {
          coursesList = data;
        } else {
          coursesList = [];
        }

        final courses = coursesList.map((json) {
          return EnrolledCourseEntity.fromJson(json as Map<String, dynamic>);
        }).toList();

        return Result.success(courses);
      }

      // Return empty if no data
      return const Result.success([]);
    } catch (e) {
      return Result.error('فشل تحميل الكورسات المسجلة');
    }
  }

  /// Parse course from API response (كتالوج / تفاصيل كتالوج)
  CourseEntity _parseCourse(Map<String, dynamic> json) {
    final desc = json['description'] as String? ??
        json['short_description'] as String? ??
        '';
    return CourseEntity(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      description: desc,
      imageUrl: json['thumbnail'] as String? ??
          json['image'] as String? ??
          json['image_url'] as String?,
      categoryId: json['category_id']?.toString() ??
          json['category']?.toString() ??
          '',
      categoryName: json['category'] is String
          ? json['category'] as String
          : (json['category']?['name'] as String?),
      instructorName:
          json['instructor']?['name'] ?? json['instructor_name'] ?? '',
      rating: (json['rating'] as num?)?.toDouble(),
      studentsCount: json['students_count'] ?? json['studentsCount'],
      price: (json['price'] as num?)?.toDouble() ?? 0,
      lessonsCount: json['lessons_count'] ?? json['lessonsCount'],
      isFree: json['is_free'] as bool? ?? (json['price'] == 0),
      isEnrolled: json['is_enrolled'] as bool? ?? false,
    );
  }

  @override
  Future<Result<void>> enrollInCourse(String courseId) async {
    try {
      final response = await _apiClient.post(
        '${AppConstants.coursesEndpoint}/$courseId/enroll',
      );
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (response.success) {
        return const Result.success(null);
      }
      return Result.error(response.message ?? 'تعذر التسجيل في الدورة');
    } catch (e) {
      return Result.error('تعذر التسجيل في الدورة');
    }
  }

  @override
  Future<Result<void>> unenrollFromCourse(String courseId) async {
    try {
      final response = await _apiClient.delete(
        '${AppConstants.coursesEndpoint}/$courseId/enroll',
      );
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (response.success) {
        return const Result.success(null);
      }
      return Result.error(response.message ?? 'تعذر إلغاء التسجيل');
    } catch (e) {
      return Result.error('تعذر إلغاء التسجيل');
    }
  }

  @override
  Future<Result<CourseProgressApiStats>> getCourseProgress(
    String courseId,
  ) async {
    try {
      final response = await _apiClient.get(
        '${AppConstants.coursesEndpoint}/$courseId/progress',
      );
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success || response.data == null) {
        return Result.error(response.message ?? 'تعذر تحميل التقدم');
      }
      final data = response.data as Map<String, dynamic>;
      final stats = data['stats'] as Map<String, dynamic>?;
      if (stats == null) {
        return const Result.error('بيانات التقدم غير متوفرة');
      }
      return Result.success(
        CourseProgressApiStats(
          completionPercentage:
              (stats['completion_percentage'] as num?)?.toDouble() ?? 0,
          totalModules: (stats['total_modules'] as num?)?.toInt() ?? 0,
          completedModules:
              (stats['completed_modules'] as num?)?.toInt() ?? 0,
          averageScore: (stats['average_score'] as num?)?.toDouble(),
          timeSpent: (stats['time_spent'] as num?)?.toInt(),
          canGetCertificate: stats['can_get_certificate'] as bool? ?? false,
        ),
      );
    } catch (e) {
      return const Result.error('تعذر تحميل التقدم');
    }
  }

  @override
  Future<Result<QuizPreviewData>> getQuizPreview(String quizId) async {
    try {
      final response =
          await _apiClient.get(AppConstants.quizPreview(quizId));
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success || response.data == null) {
        return Result.error(response.message ?? 'تعذر تحميل الاختبار');
      }
      final data = response.data as Map<String, dynamic>;
      return Result.success(QuizPreviewData.fromJson(data));
    } catch (e) {
      return const Result.error('تعذر تحميل الاختبار');
    }
  }

  @override
  Future<Result<QuizStartData>> startQuiz(
    String quizId, {
    String? quizPassword,
  }) async {
    try {
      final body = <String, dynamic>{};
      if (quizPassword != null && quizPassword.isNotEmpty) {
        body['quiz_password'] = quizPassword;
      }
      final response = await _apiClient.post(
        AppConstants.quizStart(quizId),
        body: body.isEmpty ? null : body,
      );
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success || response.data == null) {
        return Result.error(response.message ?? 'تعذر بدء المحاولة');
      }
      final data = response.data as Map<String, dynamic>;
      return Result.success(QuizStartData.fromJson(data));
    } catch (e) {
      return const Result.error('تعذر بدء المحاولة');
    }
  }

  @override
  Future<Result<QuizAttemptLoadResult>> getQuizAttempt(String attemptId) async {
    try {
      final response =
          await _apiClient.get(AppConstants.quizAttempt(attemptId));
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success || response.data == null) {
        return Result.error(response.message ?? 'تعذر تحميل المحاولة');
      }
      final data = response.data as Map<String, dynamic>;
      return Result.success(parseQuizAttemptResponse(data));
    } catch (e) {
      return const Result.error('تعذر تحميل المحاولة');
    }
  }

  @override
  Future<Result<void>> saveQuizAnswer(
    String attemptId,
    String questionId,
    dynamic answer,
  ) async {
    try {
      final qid = int.tryParse(questionId);
      if (qid == null) {
        return const Result.error('معرّف السؤال غير صالح');
      }
      final response = await _apiClient.post(
        AppConstants.quizAttemptAnswer(attemptId),
        body: {
          'question_id': qid,
          'answer': answer,
        },
      );
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success) {
        return Result.error(response.message ?? 'تعذر حفظ الإجابة');
      }
      return const Result.success(null);
    } catch (e) {
      return const Result.error('تعذر حفظ الإجابة');
    }
  }

  @override
  Future<Result<QuizSubmitResultData>> submitQuiz(
    String attemptId,
    Map<String, dynamic> answers,
  ) async {
    try {
      final response = await _apiClient.post(
        AppConstants.quizAttemptSubmit(attemptId),
        body: {'answers': answers},
      );
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success || response.data == null) {
        return Result.error(response.message ?? 'تعذر تسليم الاختبار');
      }
      final data = response.data as Map<String, dynamic>;
      return Result.success(QuizSubmitResultData.fromJson(data));
    } catch (e) {
      return const Result.error('تعذر تسليم الاختبار');
    }
  }

  @override
  Future<Result<ModuleProgressMarkResult>> markModuleComplete(
    String moduleId,
  ) async {
    try {
      final response = await _apiClient.post(
        AppConstants.moduleMarkComplete(moduleId),
      );
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success || response.data == null) {
        return Result.error(response.message ?? 'تعذر تحديث التقدم');
      }
      final d = response.data as Map<String, dynamic>;
      return Result.success(
        ModuleProgressMarkResult(
          completionPercentage:
              (d['completion_percentage'] as num?)?.toDouble() ?? 0,
          isCompleted: d['is_completed'] as bool? ?? true,
        ),
      );
    } catch (e) {
      return const Result.error('تعذر تحديث التقدم');
    }
  }

  @override
  Future<Result<ModuleProgressMarkResult>> markModuleIncomplete(
    String moduleId,
  ) async {
    try {
      final response = await _apiClient.post(
        AppConstants.moduleMarkIncomplete(moduleId),
      );
      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success || response.data == null) {
        return Result.error(response.message ?? 'تعذر تحديث التقدم');
      }
      final d = response.data as Map<String, dynamic>;
      return Result.success(
        ModuleProgressMarkResult(
          completionPercentage:
              (d['completion_percentage'] as num?)?.toDouble() ?? 0,
          isCompleted: d['is_completed'] as bool? ?? false,
        ),
      );
    } catch (e) {
      return const Result.error('تعذر تحديث التقدم');
    }
  }

  @override
  Future<Result<QuizAttemptsListResult>> getMyQuizAttempts({
    int page = 1,
    int perPage = 20,
    String? status,
    String? result,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        'per_page': perPage.toString(),
      };
      if (status != null) queryParams['status'] = status;
      if (result != null) queryParams['result'] = result;

      final queryString = queryParams.entries
          .map((e) => '${e.key}=${e.value}')
          .join('&');

      final response = await _apiClient.get(
          '${AppConstants.quizAttemptsList}?$queryString');

      if (response.isUnauthorized) {
        return const Result.error('انتهت صلاحية الجلسة');
      }
      if (!response.success || response.data == null) {
        return Result.error(response.message ?? 'تعذر تحميل محاولات الاختبار');
      }

      final data = response.data as Map<String, dynamic>;
      final items = (data['items'] as List<dynamic>?)
              ?.map((e) => QuizAttemptSummary.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [];

      return Result.success(QuizAttemptsListResult(
        items: items,
        total: (data['total'] as num?)?.toInt() ?? 0,
        perPage: (data['per_page'] as num?)?.toInt() ?? perPage,
        currentPage: (data['current_page'] as num?)?.toInt() ?? page,
        lastPage: (data['last_page'] as num?)?.toInt() ?? 1,
        hasMore: data['has_more'] as bool? ?? false,
      ));
    } catch (e) {
      return const Result.error('تعذر تحميل محاولات الاختبار');
    }
  }

  // Fallback to mock data
  Future<Result<List<CourseEntity>>> _getMockCourses(String? categoryId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    var courses = MockCourses.courses;
    if (categoryId != null) {
      courses = courses.where((c) => c.categoryId == categoryId).toList();
    }
    return Result.success(courses);
  }

  Future<Result<List<CourseEntity>>> _getMockFeaturedCourses() async {
    await Future.delayed(const Duration(milliseconds: 300));
    final featured = MockCourses.courses
        .where((c) => c.rating != null && c.rating! >= 4.7)
        .take(4)
        .toList();
    return Result.success(featured);
  }

  Future<Result<CourseEntity>> _getMockCourseById(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    try {
      final course = MockCourses.courses.firstWhere(
        (c) => c.id == id,
        orElse: () => throw Exception('Course not found'),
      );
      return Result.success(course);
    } catch (e) {
      return Result.error('الدورة غير موجودة');
    }
  }
}
