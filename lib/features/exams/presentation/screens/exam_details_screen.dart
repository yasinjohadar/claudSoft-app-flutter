import 'package:flutter/material.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_model.dart';
import 'package:claudsoft_app/features/exams/data/models/exam_models.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';

/// Exam details screen with full question review
class ExamDetailsScreen extends StatelessWidget {
  final ExamResultEntity exam;

  const ExamDetailsScreen({super.key, required this.exam});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);

    return CommonScaffold(
      title: exam.quizTitle,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Score header card
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _getStatusGradient(glass),
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                ),
                borderRadius: BorderRadius.circular(25),
                border: Border.all(color: glass.borderColor, width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: glass.shadowColor,
                    blurRadius: 15,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            exam.isPassed ? 'ناجح' : 'راسب',
                            style: AppTextStyles.heading2.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            exam.courseTitle,
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
                        ),
                        child: Column(
                          children: [
                            Text(
                              '${exam.score}/${exam.total}',
                              style: AppTextStyles.heading3.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            Text(
                              '${exam.scorePercentage.toStringAsFixed(0)}%',
                              style: AppTextStyles.caption.copyWith(
                                color: Colors.white.withValues(alpha: 0.8),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildInfoItem(
                        context,
                        Icons.calendar_today,
                        'التاريخ',
                        _formatDate(exam.date),
                      ),
                      if (exam.timeTaken != null)
                        _buildInfoItem(
                          context,
                          Icons.timer_outlined,
                          'المدة',
                          _formatDuration(exam.timeTaken!),
                        ),
                      _buildInfoItem(
                        context,
                        Icons.list,
                        'الأسئلة',
                        '${exam.review.length}',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Questions review header
            Text(
              'مراجعة الأسئلة',
              style: AppTextStyles.heading3.copyWith(color: glass.textPrimary),
            ),
            const SizedBox(height: 12),

            // Questions list
            for (int i = 0; i < exam.review.length; i++) ...[
              _QuestionReviewCard(
                question: exam.review[i],
                index: i + 1,
              ),
              const SizedBox(height: 12),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(BuildContext context, IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(height: 6),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: Colors.white.withValues(alpha: 0.7),
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          value,
          style: AppTextStyles.bodySmall.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String _formatDuration(Duration duration) {
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    return '${minutes}m ${seconds}s';
  }

  List<Color> _getStatusGradient(GlassTheme glass) {
    if (glass.isDark) {
      return [glass.cardColorStrong, glass.cardColorStrong.withValues(alpha: 0.9)];
    }
    return exam.isPassed
        ? [Colors.green.shade600, Colors.green.shade800]
        : [Colors.red.shade600, Colors.red.shade800];
  }
}

class _QuestionReviewCard extends StatelessWidget {
  final QuestionReviewEntity question;
  final int index;

  const _QuestionReviewCard({
    required this.question,
    required this.index,
  });

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    final isCorrect = question.isCorrect;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: glass.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: isCorrect
              ? Colors.green.withValues(alpha: 0.5)
              : Colors.red.withValues(alpha: 0.5),
          width: 1.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question header
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: isCorrect ? Colors.green : Colors.red,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Center(
                  child: Text(
                    '$index',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      fontSize: 12,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  question.questionText,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: glass.textPrimary,
                  ),
                ),
              ),
              Icon(
                isCorrect ? Icons.check_circle : Icons.cancel,
                color: isCorrect ? Colors.green : Colors.red,
                size: 20,
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Question type badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: glass.capsuleColor(_getTypeColor()),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: glass.capsuleBorder(_getTypeColor())),
            ),
            child: Text(
              _getTypeName(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: _getTypeColor(),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // User answer
          _buildAnswerRow(
            context,
            'إجابتك',
            _getAnswerText(question.userAnswer, question.type),
            isCorrect ? Colors.green : Colors.red,
          ),

          if (!isCorrect) ...[
            const SizedBox(height: 8),
            _buildAnswerRow(
              context,
              'الإجابة الصحيحة',
              _getAnswerText(question.correctAnswer, question.type),
              Colors.green,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildAnswerRow(BuildContext context, String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const Spacer(),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _getAnswerText(dynamic answer, QuestionType type) {
    switch (type) {
      case QuestionType.trueFalse:
        return answer == true ? 'صحيح' : 'خطأ';
      case QuestionType.singleChoice:
        return answer.toString();
      case QuestionType.multipleChoice:
        return (answer as List<String>).join(', ');
      case QuestionType.ordering:
        return (answer as List<String>).join(' ← ');
      case QuestionType.fillBlank:
        return answer.toString();
      case QuestionType.matching:
        if (answer is Map) {
          final entries = answer.entries.toList();
          return entries.map((e) => '${e.key} → ${e.value}').join('\n');
        }
        return answer?.toString() ?? '';
      case QuestionType.unsupported:
        return answer?.toString() ?? '';
    }
  }

  Color _getTypeColor() {
    switch (question.type) {
      case QuestionType.trueFalse:
        return Colors.blue;
      case QuestionType.singleChoice:
        return Colors.green;
      case QuestionType.multipleChoice:
        return Colors.orange;
      case QuestionType.ordering:
        return Colors.purple;
      case QuestionType.fillBlank:
        return Colors.teal;
      case QuestionType.matching:
        return Colors.indigo;
      case QuestionType.unsupported:
        return Colors.grey;
    }
  }

  String _getTypeName() {
    switch (question.type) {
      case QuestionType.trueFalse:
        return 'صح / خطأ';
      case QuestionType.singleChoice:
        return 'اختيار واحد';
      case QuestionType.multipleChoice:
        return 'اختيار متعدد';
      case QuestionType.ordering:
        return 'ترتيب';
      case QuestionType.fillBlank:
        return 'إكمال';
      case QuestionType.matching:
        return 'مطابقة';
      case QuestionType.unsupported:
        return 'غير مدعوم';
    }
  }
}
