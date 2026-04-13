import 'package:equatable/equatable.dart';

/// Enrolled course entity with progress info from API
class EnrolledCourseEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String? shortDescription;
  final String? imageUrl;
  final String? level;
  final String? language;
  final double? durationInHours;
  final bool isFree;
  final String enrollmentStatus;
  final double completionPercentage;
  final DateTime? lastAccessedAt;
  final List<EnrolledSectionEntity> sections;

  const EnrolledCourseEntity({
    required this.id,
    required this.title,
    this.description,
    this.shortDescription,
    this.imageUrl,
    this.level,
    this.language,
    this.durationInHours,
    this.isFree = false,
    required this.enrollmentStatus,
    required this.completionPercentage,
    this.lastAccessedAt,
    this.sections = const [],
  });

  bool get isCompleted => enrollmentStatus == 'completed';
  bool get isActive => enrollmentStatus == 'active';

  factory EnrolledCourseEntity.fromJson(Map<String, dynamic> json) {
    final enrollment = json['enrollment'] as Map<String, dynamic>?;

    return EnrolledCourseEntity(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      shortDescription: json['short_description'] as String?,
      imageUrl: json['image'] as String?,
      level: json['level'] as String?,
      language: json['language'] as String?,
      durationInHours: (json['duration_in_hours'] as num?)?.toDouble(),
      isFree: json['is_free'] as bool? ?? false,
      enrollmentStatus: enrollment?['enrollment_status'] as String? ?? 'active',
      completionPercentage: (enrollment?['completion_percentage'] as num?)?.toDouble() ?? 0.0,
      lastAccessedAt: enrollment?['last_accessed_at'] != null
          ? DateTime.tryParse(enrollment!['last_accessed_at'] as String)
          : null,
      sections: (json['sections'] as List<dynamic>?)
              ?.map((s) => EnrolledSectionEntity.fromJson(s as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        imageUrl,
        enrollmentStatus,
        completionPercentage,
        lastAccessedAt,
        sections,
      ];
}

/// Section within an enrolled course
class EnrolledSectionEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final List<EnrolledLessonEntity> lessons;

  const EnrolledSectionEntity({
    required this.id,
    required this.title,
    this.description,
    this.lessons = const [],
  });

  factory EnrolledSectionEntity.fromJson(Map<String, dynamic> json) {
    return EnrolledSectionEntity(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      lessons: (json['lessons'] as List<dynamic>?)
              ?.map((l) => EnrolledLessonEntity.fromJson(l as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  @override
  List<Object?> get props => [id, title, description, lessons];
}

/// Lesson within an enrolled course section
class EnrolledLessonEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String moduleType;
  final int? estimatedDuration;
  final bool isCompleted;
  final LessonContentEntity? content;

  const EnrolledLessonEntity({
    required this.id,
    required this.title,
    this.description,
    required this.moduleType,
    this.estimatedDuration,
    this.isCompleted = false,
    this.content,
  });

  factory EnrolledLessonEntity.fromJson(Map<String, dynamic> json) {
    return EnrolledLessonEntity(
      id: json['id'].toString(),
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      moduleType: json['module_type'] as String? ?? 'video',
      estimatedDuration: json['estimated_duration'] as int?,
      isCompleted: json['is_completed'] as bool? ?? false,
      content: json['content'] != null
          ? LessonContentEntity.fromJson(json['content'] as Map<String, dynamic>)
          : null,
    );
  }

  @override
  List<Object?> get props => [id, title, moduleType, isCompleted, content];
}

/// Content of a lesson (video, resource, etc.)
class LessonContentEntity extends Equatable {
  final String? videoUrl;
  final String? videoPath;
  final String? content;        // HTML content for "lesson" type
  final String? resourceUrl;   // URL for "resource" type
  final int? duration;
  final String? thumbnail;

  /// حقول وحدة `quiz` من `GET /api/student/courses`
  final String? quizId;
  final int? courseId;
  final String? quizType;
  final int? timeLimitMinutes;
  final double? maxScore;
  final double? passingGrade;
  final int? attemptsAllowed;
  final int? questionCount;
  final bool quizIsAvailable;
  final bool quizRequiresPassword;
  final bool quizCanAttempt;
  final int? remainingAttempts;
  final String? currentAttemptId;

  const LessonContentEntity({
    this.videoUrl,
    this.videoPath,
    this.content,
    this.resourceUrl,
    this.duration,
    this.thumbnail,
    this.quizId,
    this.courseId,
    this.quizType,
    this.timeLimitMinutes,
    this.maxScore,
    this.passingGrade,
    this.attemptsAllowed,
    this.questionCount,
    this.quizIsAvailable = true,
    this.quizRequiresPassword = false,
    this.quizCanAttempt = true,
    this.remainingAttempts,
    this.currentAttemptId,
  });

  factory LessonContentEntity.fromJson(Map<String, dynamic> json) {
    return LessonContentEntity(
      videoUrl: json['video_url'] as String?,
      videoPath: json['video_path'] as String?,
      content: json['content'] is String ? json['content'] as String? : null,
      resourceUrl: json['resource_url'] as String?,
      duration: (json['duration'] as num?)?.toInt(),
      thumbnail: json['thumbnail'] as String?,
      quizId: json['quiz_id']?.toString(),
      courseId: (json['course_id'] as num?)?.toInt(),
      quizType: json['quiz_type'] as String?,
      timeLimitMinutes: (json['time_limit_minutes'] as num?)?.toInt(),
      maxScore: (json['max_score'] as num?)?.toDouble(),
      passingGrade: (json['passing_grade'] as num?)?.toDouble(),
      attemptsAllowed: (json['attempts_allowed'] as num?)?.toInt(),
      questionCount: (json['question_count'] as num?)?.toInt(),
      quizIsAvailable: json['is_available'] as bool? ?? true,
      quizRequiresPassword: json['requires_password'] as bool? ?? false,
      quizCanAttempt: json['can_attempt'] as bool? ?? true,
      remainingAttempts: (json['remaining_attempts'] as num?)?.toInt(),
      currentAttemptId: json['current_attempt_id']?.toString(),
    );
  }

  @override
  List<Object?> get props => [
        videoUrl,
        videoPath,
        content,
        resourceUrl,
        duration,
        thumbnail,
        quizId,
        quizIsAvailable,
        quizRequiresPassword,
        quizCanAttempt,
        currentAttemptId,
      ];
}
