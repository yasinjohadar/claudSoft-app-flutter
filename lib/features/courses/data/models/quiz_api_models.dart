import 'package:claudsoft_app/features/courses/data/models/quiz_model.dart';

/// معاينة اختبار من `GET .../quizzes/{id}/preview`
class QuizPreviewData {
  final int quizId;
  final String title;
  final int? currentAttemptId;

  const QuizPreviewData({
    required this.quizId,
    required this.title,
    this.currentAttemptId,
  });

  factory QuizPreviewData.fromJson(Map<String, dynamic> json) {
    final quiz = json['quiz'] as Map<String, dynamic>? ?? json;
    return QuizPreviewData(
      quizId: (quiz['id'] as num).toInt(),
      title: quiz['title'] as String? ?? '',
      currentAttemptId: (json['current_attempt_id'] as num?)?.toInt() ??
          (quiz['current_attempt_id'] as num?)?.toInt(),
    );
  }
}

/// `POST .../quizzes/{id}/start`
class QuizStartData {
  final int attemptId;
  final bool resumed;

  const QuizStartData({
    required this.attemptId,
    required this.resumed,
  });

  factory QuizStartData.fromJson(Map<String, dynamic> json) {
    return QuizStartData(
      attemptId: (json['attempt_id'] as num).toInt(),
      resumed: json['resumed'] as bool? ?? false,
    );
  }
}

/// نتيجة تسليم من السيرفر
class QuizSubmitResultData {
  final int attemptId;
  final String status;
  final double totalScore;
  final double maxScore;
  final double percentageScore;
  final bool passed;
  final List<QuizQuestionGradeApi> questionGrades;

  const QuizSubmitResultData({
    required this.attemptId,
    required this.status,
    required this.totalScore,
    required this.maxScore,
    required this.percentageScore,
    required this.passed,
    required this.questionGrades,
  });

  factory QuizSubmitResultData.fromJson(Map<String, dynamic> json) {
    final grades = (json['question_results'] as List<dynamic>?)
            ?.map(
              (e) => QuizQuestionGradeApi.fromJson(e as Map<String, dynamic>),
            )
            .toList() ??
        [];
    return QuizSubmitResultData(
      attemptId: (json['attempt_id'] as num).toInt(),
      status: json['status'] as String? ?? '',
      totalScore: (json['total_score'] as num?)?.toDouble() ?? 0,
      maxScore: (json['max_score'] as num?)?.toDouble() ?? 0,
      percentageScore: (json['percentage_score'] as num?)?.toDouble() ?? 0,
      passed: json['passed'] as bool? ?? false,
      questionGrades: grades,
    );
  }
}

class QuizQuestionGradeApi {
  final int questionId;
  final bool? isCorrect;
  final double? scoreObtained;
  final double maxScore;
  final bool requiresManualGrading;

  const QuizQuestionGradeApi({
    required this.questionId,
    this.isCorrect,
    this.scoreObtained,
    required this.maxScore,
    required this.requiresManualGrading,
  });

  factory QuizQuestionGradeApi.fromJson(Map<String, dynamic> json) {
    return QuizQuestionGradeApi(
      questionId: (json['question_id'] as num).toInt(),
      isCorrect: json['is_correct'] as bool?,
      scoreObtained: (json['score_obtained'] as num?)?.toDouble(),
      maxScore: (json['max_score'] as num?)?.toDouble() ?? 0,
      requiresManualGrading:
          json['requires_manual_grading'] as bool? ?? false,
    );
  }
}

/// محاولة مكتملة مسبقاً من `GET .../attempts/{id}`
class QuizCompletedAttemptSummary {
  final int attemptId;
  final int quizId;
  final String status;
  final double totalScore;
  final double maxScore;
  final double percentageScore;
  final bool passed;
  final List<QuizQuestionGradeApi> questionGrades;

  const QuizCompletedAttemptSummary({
    required this.attemptId,
    required this.quizId,
    required this.status,
    required this.totalScore,
    required this.maxScore,
    required this.percentageScore,
    required this.passed,
    required this.questionGrades,
  });

  factory QuizCompletedAttemptSummary.fromJson(Map<String, dynamic> json) {
    final grades = (json['question_results'] as List<dynamic>?)
            ?.map(
              (e) => QuizQuestionGradeApi.fromJson(e as Map<String, dynamic>),
            )
            .toList() ??
        [];
    return QuizCompletedAttemptSummary(
      attemptId: (json['attempt_id'] as num).toInt(),
      quizId: (json['quiz_id'] as num).toInt(),
      status: json['status'] as String? ?? '',
      totalScore: (json['total_score'] as num?)?.toDouble() ?? 0,
      maxScore: (json['max_score'] as num?)?.toDouble() ?? 0,
      percentageScore: (json['percentage_score'] as num?)?.toDouble() ?? 0,
      passed: json['passed'] as bool? ?? false,
      questionGrades: grades,
    );
  }
}

/// محاولة جارية + أسئلة
class QuizInProgressAttemptData {
  final int attemptId;
  final int quizId;
  final String status;
  final int? remainingSeconds;
  final List<QuestionEntity> questions;

  const QuizInProgressAttemptData({
    required this.attemptId,
    required this.quizId,
    required this.status,
    this.remainingSeconds,
    required this.questions,
  });

  factory QuizInProgressAttemptData.fromJson(Map<String, dynamic> json) {
    final rawQuestions = json['questions'] as List<dynamic>? ?? [];
    return QuizInProgressAttemptData(
      attemptId: (json['attempt_id'] as num).toInt(),
      quizId: (json['quiz_id'] as num).toInt(),
      status: json['status'] as String? ?? 'in_progress',
      remainingSeconds: (json['remaining_seconds'] as num?)?.toInt(),
      questions: rawQuestions
          .map((e) => QuestionEntity.fromApiJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// نتيجة موحّدة لـ `getQuizAttempt`
sealed class QuizAttemptLoadResult {
  const QuizAttemptLoadResult();
}

final class QuizAttemptInProgress extends QuizAttemptLoadResult {
  final QuizInProgressAttemptData data;
  const QuizAttemptInProgress(this.data);
}

final class QuizAttemptAlreadyCompleted extends QuizAttemptLoadResult {
  final QuizCompletedAttemptSummary summary;
  const QuizAttemptAlreadyCompleted(this.summary);
}

QuizAttemptLoadResult parseQuizAttemptResponse(Map<String, dynamic> json) {
  if (json['completed'] == true) {
    return QuizAttemptAlreadyCompleted(
      QuizCompletedAttemptSummary.fromJson(json),
    );
  }
  return QuizAttemptInProgress(QuizInProgressAttemptData.fromJson(json));
}
