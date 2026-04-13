import 'package:equatable/equatable.dart';

/// Question type enum
enum QuestionType {
  trueFalse,
  singleChoice,
  multipleChoice,
  ordering,
  fillBlank,
  matching,
  unsupported,
}

/// Quiz model
class QuizEntity extends Equatable {
  final String id;
  final String title;
  final List<QuestionEntity> questions;

  const QuizEntity({
    required this.id,
    required this.title,
    required this.questions,
  });

  @override
  List<Object?> get props => [id, title, questions];
}

/// Question model
class QuestionEntity extends Equatable {
  final String id;
  final String questionText;
  final QuestionType type;
  final List<String> options;
  /// للاختبارات المحلية/الوهمية فقط — لا يُستخدم مع التصحيح من السيرفر.
  final dynamic correctAnswer;
  /// معرفات خيارات السيرفر بنفس ترتيب [options] (فارغة = وضع محلي).
  final List<int> optionIds;
  final String? apiQuestionType;
  final bool isUnsupported;
  /// Right-side options for matching questions (from feedback field).
  final List<String> matchingRightOptions;

  const QuestionEntity({
    required this.id,
    required this.questionText,
    required this.type,
    required this.options,
    this.correctAnswer,
    this.optionIds = const [],
    this.apiQuestionType,
    this.isUnsupported = false,
    this.matchingRightOptions = const [],
  });

  /// سؤال من واجهة الاختبار Laravel (`GET .../attempts/{id}`).
  factory QuestionEntity.fromApiJson(Map<String, dynamic> json) {
    final typeName = json['question_type'] as String? ?? '';
    final mapped = mapApiQuestionType(typeName);
    final opts = (json['options'] as List<dynamic>?) ?? [];
    final labels = <String>[];
    final ids = <int>[];
    for (final o in opts) {
      if (o is! Map<String, dynamic>) continue;
      labels.add(o['option_text']?.toString() ?? '');
      final id = o['id'];
      if (id is num) ids.add(id.toInt());
    }

    // Extract right options for matching questions from feedback field
    final matchingRight = <String>[];
    if (mapped.$1 == QuestionType.matching) {
      for (final o in opts) {
        if (o is! Map<String, dynamic>) continue;
        final fb = o['feedback']?.toString();
        if (fb != null && fb.isNotEmpty) {
          matchingRight.add(fb);
        }
      }
    }

    return QuestionEntity(
      id: (json['id'] as num).toString(),
      questionText: json['question_text'] as String? ?? '',
      type: mapped.$1,
      options: labels,
      correctAnswer: null,
      optionIds: ids,
      apiQuestionType: typeName.isEmpty ? null : typeName,
      isUnsupported: mapped.$2,
      matchingRightOptions: matchingRight,
    );
  }

  @override
  List<Object?> get props =>
      [id, questionText, type, options, correctAnswer, optionIds, apiQuestionType, isUnsupported, matchingRightOptions];
}

/// مطابقة `question_types.name` في Laravel إلى enum الواجهة.
(QuestionType type, bool unsupported) mapApiQuestionType(String name) {
  switch (name) {
    case 'true_false':
      return (QuestionType.trueFalse, false);
    case 'multiple_choice_single':
      return (QuestionType.singleChoice, false);
    case 'multiple_choice_multiple':
      return (QuestionType.multipleChoice, false);
    case 'ordering':
      return (QuestionType.ordering, false);
    case 'fill_blanks':
      return (QuestionType.fillBlank, false);
    case 'matching':
      return (QuestionType.matching, false);
    case 'short_answer':
    case 'essay':
    case 'numerical':
    case 'calculated':
      return (QuestionType.fillBlank, false);
    default:
      return (QuestionType.unsupported, true);
  }
}

/// User answer model
class UserAnswer extends Equatable {
  final String questionId;
  final dynamic answer;

  const UserAnswer({
    required this.questionId,
    required this.answer,
  });

  @override
  List<Object?> get props => [questionId, answer];
}

/// Quiz result model
class QuizResult extends Equatable {
  final String quizId;
  final int totalQuestions;
  final int correctAnswers;
  final List<QuestionResult> questionResults;
  final bool serverGrading;
  final double? serverPercentageScore;
  final double? serverTotalScore;
  final double? serverMaxScore;
  final bool? serverPassed;

  const QuizResult({
    required this.quizId,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.questionResults,
    this.serverGrading = false,
    this.serverPercentageScore,
    this.serverTotalScore,
    this.serverMaxScore,
    this.serverPassed,
  });

  double get scorePercentage {
    if (serverGrading &&
        serverPercentageScore != null &&
        serverPercentageScore! >= 0) {
      return serverPercentageScore!;
    }
    if (totalQuestions <= 0) return 0;
    return (correctAnswers / totalQuestions) * 100;
  }

  @override
  List<Object?> get props => [
        quizId,
        totalQuestions,
        correctAnswers,
        questionResults,
        serverGrading,
        serverPercentageScore,
        serverTotalScore,
        serverMaxScore,
        serverPassed,
      ];
}

/// Individual question result
class QuestionResult extends Equatable {
  final QuestionEntity question;
  final dynamic userAnswer;
  final bool isCorrect;

  const QuestionResult({
    required this.question,
    required this.userAnswer,
    required this.isCorrect,
  });

  @override
  List<Object?> get props => [question, userAnswer, isCorrect];
}
