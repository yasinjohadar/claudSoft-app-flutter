import 'package:claudsoft_app/features/courses/data/models/quiz_model.dart';

/// تحويل إجابات الواجهة إلى شكل يفهمه Laravel (`submit` / `answer`).
class QuizAnswerPayloadBuilder {
  const QuizAnswerPayloadBuilder._();

  static dynamic build(QuestionEntity question, dynamic raw) {
    if (raw == null) return null;
    final type = question.apiQuestionType ?? '';

    if (question.isUnsupported) {
      return null;
    }

    switch (type) {
      case 'multiple_choice_single':
      case 'true_false':
        if (raw is int &&
            raw >= 0 &&
            raw < question.optionIds.length) {
          return [question.optionIds[raw]];
        }
        return null;

      case 'multiple_choice_multiple':
        if (raw is List) {
          final ids = <int>[];
          for (final x in raw) {
            final i = int.tryParse(x.toString());
            if (i != null &&
                i >= 0 &&
                i < question.optionIds.length) {
              ids.add(question.optionIds[i]);
            }
          }
          return ids;
        }
        return null;

      case 'ordering':
        if (raw is List<int>) return raw;
        if (raw is List) {
          return raw.map((e) => (e as num).toInt()).toList();
        }
        return null;

      case 'fill_blanks':
        return raw is String ? raw : raw.toString();

      case 'matching':
        if (raw is Map && raw.isNotEmpty) {
          // Convert Map<int, String> to Map<String, String> for JSON serialization
          final converted = <String, String>{};
          for (final entry in raw.entries) {
            converted[entry.key.toString()] = entry.value?.toString() ?? '';
          }
          return converted;
        }
        return null;

      case 'short_answer':
      case 'essay':
      case 'numerical':
      case 'calculated':
        return raw.toString();

      default:
        return null;
    }
  }
}
