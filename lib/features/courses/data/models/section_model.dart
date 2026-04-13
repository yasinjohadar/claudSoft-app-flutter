import 'package:equatable/equatable.dart';

/// Lesson type enum
enum LessonType {
  video,
  web,
  quiz,
}

/// Section model for accordion structure
class SectionEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final List<LessonItemEntity> lessons;
  final bool isExpanded;

  const SectionEntity({
    required this.id,
    required this.title,
    this.description,
    required this.lessons,
    this.isExpanded = false,
  });

  SectionEntity copyWith({
    String? id,
    String? title,
    String? description,
    List<LessonItemEntity>? lessons,
    bool? isExpanded,
  }) {
    return SectionEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      lessons: lessons ?? this.lessons,
      isExpanded: isExpanded ?? this.isExpanded,
    );
  }

  @override
  List<Object?> get props => [id, title, description, lessons, isExpanded];
}

/// Lesson item model for each lesson in a section
class LessonItemEntity extends Equatable {
  final String id;
  final String title;
  final String? description;
  final String duration;
  final bool isLocked;
  final bool isCompleted;
  final LessonType type;
  final String? videoUrl;
  final String? webUrl;
  final String? htmlContent;

  /// عند [type] == [LessonType.quiz] — من حمولة الكورس المسجّل
  final String? quizId;
  final bool quizIsAvailable;
  final bool quizRequiresPassword;
  final bool quizCanAttempt;
  final String? currentQuizAttemptId;
  final int? quizRemainingAttempts;
  final int? quizQuestionCount;

  const LessonItemEntity({
    required this.id,
    required this.title,
    this.description,
    required this.duration,
    this.isLocked = false,
    this.isCompleted = false,
    this.type = LessonType.video,
    this.videoUrl,
    this.webUrl,
    this.htmlContent,
    this.quizId,
    this.quizIsAvailable = true,
    this.quizRequiresPassword = false,
    this.quizCanAttempt = true,
    this.currentQuizAttemptId,
    this.quizRemainingAttempts,
    this.quizQuestionCount,
  });

  /// Get video URL (prioritize videoUrl over videoPath)
  String? get effectiveVideoUrl => videoUrl;

  /// Get web URL for WebView
  String? get effectiveWebUrl {
    if (webUrl != null && webUrl!.isNotEmpty) {
      return webUrl;
    }
    return null;
  }

  /// Check if lesson has HTML content (for articles/resources)
  bool get hasHtmlContent => htmlContent != null && htmlContent!.isNotEmpty;

  /// Check if lesson is a video type
  bool get isVideo => type == LessonType.video;

  bool get isQuiz => type == LessonType.quiz;

  /// Check if lesson is a web/article type
  bool get isWeb => type == LessonType.web;

  LessonItemEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? duration,
    bool? isLocked,
    bool? isCompleted,
    LessonType? type,
    String? videoUrl,
    String? webUrl,
    String? htmlContent,
    String? quizId,
    bool? quizIsAvailable,
    bool? quizRequiresPassword,
    bool? quizCanAttempt,
    String? currentQuizAttemptId,
    int? quizRemainingAttempts,
    int? quizQuestionCount,
  }) {
    return LessonItemEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      duration: duration ?? this.duration,
      isLocked: isLocked ?? this.isLocked,
      isCompleted: isCompleted ?? this.isCompleted,
      type: type ?? this.type,
      videoUrl: videoUrl ?? this.videoUrl,
      webUrl: webUrl ?? this.webUrl,
      htmlContent: htmlContent ?? this.htmlContent,
      quizId: quizId ?? this.quizId,
      quizIsAvailable: quizIsAvailable ?? this.quizIsAvailable,
      quizRequiresPassword: quizRequiresPassword ?? this.quizRequiresPassword,
      quizCanAttempt: quizCanAttempt ?? this.quizCanAttempt,
      currentQuizAttemptId: currentQuizAttemptId ?? this.currentQuizAttemptId,
      quizRemainingAttempts: quizRemainingAttempts ?? this.quizRemainingAttempts,
      quizQuestionCount: quizQuestionCount ?? this.quizQuestionCount,
    );
  }

  @override
  List<Object?> get props => [
        id,
        title,
        description,
        duration,
        isLocked,
        isCompleted,
        type,
        videoUrl,
        webUrl,
        htmlContent,
        quizId,
        quizIsAvailable,
        quizRequiresPassword,
        quizCanAttempt,
        currentQuizAttemptId,
      ];
}
