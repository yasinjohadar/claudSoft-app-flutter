import 'package:equatable/equatable.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_model.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';

/// Exam result model for tracking quiz attempts
class ExamResultEntity extends Equatable {
  final String id;
  final String quizTitle;
  final String courseTitle;
  final String courseId;
  final String? lessonTitle;
  final int score;
  final int total;
  final bool isPassed;
  final DateTime date;
  final Duration? timeTaken;
  final List<QuestionReviewEntity> review;

  const ExamResultEntity({
    required this.id,
    required this.quizTitle,
    required this.courseTitle,
    required this.courseId,
    this.lessonTitle,
    required this.score,
    required this.total,
    required this.isPassed,
    required this.date,
    this.timeTaken,
    this.review = const [],
  });

  factory ExamResultEntity.fromAttemptSummary(QuizAttemptSummary attempt) {
    return ExamResultEntity(
      id: attempt.id.toString(),
      quizTitle: attempt.quizTitle,
      courseTitle: attempt.courseTitle,
      courseId: attempt.courseId?.toString() ?? '',
      score: attempt.score,
      total: attempt.maxScore.round(),
      isPassed: attempt.passed,
      date: attempt.completedAt ?? attempt.startedAt ?? DateTime.now(),
      timeTaken: attempt.timeSpent != null
          ? Duration(seconds: attempt.timeSpent!)
          : null,
    );
  }

  double get scorePercentage => total > 0 ? (score / total) * 100 : 0;

  @override
  List<Object?> get props => [
        id,
        quizTitle,
        courseTitle,
        courseId,
        lessonTitle,
        score,
        total,
        isPassed,
        date,
        timeTaken,
        review,
      ];
}

/// Question review for detailed exam review
class QuestionReviewEntity extends Equatable {
  final String questionText;
  final QuestionType type;
  final dynamic userAnswer;
  final dynamic correctAnswer;
  final bool isCorrect;

  const QuestionReviewEntity({
    required this.questionText,
    required this.type,
    required this.userAnswer,
    required this.correctAnswer,
    required this.isCorrect,
  });

  @override
  List<Object?> get props =>
      [questionText, type, userAnswer, correctAnswer, isCorrect];
}

/// Course progress model
class CourseProgressEntity extends Equatable {
  final String courseId;
  final String title;
  final String description;
  final double progress;
  final int completedVideos;
  final int totalVideos;
  final int completedWeb;
  final int totalWeb;
  final int completedQuizzes;
  final int totalQuizzes;
  final List<LessonProgressEntity> lessonProgress;

  const CourseProgressEntity({
    required this.courseId,
    required this.title,
    required this.description,
    required this.progress,
    required this.completedVideos,
    required this.totalVideos,
    required this.completedWeb,
    required this.totalWeb,
    required this.completedQuizzes,
    required this.totalQuizzes,
    this.lessonProgress = const [],
  });

  int get totalLessons => totalVideos + totalWeb;
  int get completedLessons => completedVideos + completedWeb;
  int get completedQuizzesCount => completedQuizzes;

  ProgressStatus get status {
    if (progress == 0) return ProgressStatus.notStarted;
    if (progress >= 100) return ProgressStatus.completed;
    return ProgressStatus.inProgress;
  }

  @override
  List<Object?> get props => [
        courseId,
        title,
        description,
        progress,
        completedVideos,
        totalVideos,
        completedWeb,
        totalWeb,
        completedQuizzes,
        totalQuizzes,
        lessonProgress,
      ];
}

/// Lesson progress for individual lessons
class LessonProgressEntity extends Equatable {
  final String lessonId;
  final String title;
  final LessonProgressType type;
  final bool isCompleted;
  final double watchProgress;

  const LessonProgressEntity({
    required this.lessonId,
    required this.title,
    required this.type,
    this.isCompleted = false,
    this.watchProgress = 0,
  });

  @override
  List<Object?> get props => [lessonId, title, type, isCompleted, watchProgress];
}

/// Quiz progress for tracking quiz attempts per course
class QuizProgressEntity extends Equatable {
  final String quizId;
  final String quizTitle;
  final bool isCompleted;
  final int? bestScore;
  final int attempts;

  const QuizProgressEntity({
    required this.quizId,
    required this.quizTitle,
    this.isCompleted = false,
    this.bestScore,
    this.attempts = 0,
  });

  @override
  List<Object?> get props =>
      [quizId, quizTitle, isCompleted, bestScore, attempts];
}

/// Progress status enum
enum ProgressStatus {
  notStarted,
  inProgress,
  completed,
}

/// Lesson progress type enum
enum LessonProgressType {
  video,
  web,
}
