import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_api_models.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_model.dart';
import 'package:claudsoft_app/features/courses/data/models/section_model.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/quiz_screen.dart';

Future<String?> promptQuizPassword(BuildContext context) async {
  final controller = TextEditingController();
  final result = await showDialog<String?>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) {
      return AlertDialog(
        title: const Text('كلمة مرور الاختبار'),
        content: TextField(
          controller: controller,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'أدخل كلمة المرور',
          ),
          textAlign: TextAlign.right,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text.trim()),
            child: const Text('متابعة'),
          ),
        ],
      );
    },
  );
  controller.dispose();
  if (result == null || result.isEmpty) return null;
  return result;
}

Future<void> _showCompletedSummaryDialog(
  BuildContext context,
  QuizCompletedAttemptSummary summary,
) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('المحاولة مكتملة'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'الدرجة: ${summary.totalScore.toStringAsFixed(1)} / ${summary.maxScore.toStringAsFixed(1)}',
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 8),
          Text(
            'النسبة: ${summary.percentageScore.toStringAsFixed(1)}%',
            textAlign: TextAlign.right,
          ),
          const SizedBox(height: 8),
          Text(
            summary.passed ? 'ناجح' : 'غير ناجح',
            textAlign: TextAlign.right,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: summary.passed ? Colors.green : Colors.orange,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('حسناً'),
        ),
      ],
    ),
  );
}

/// فتح اختبار مسجّل من قائمة الدروس (Sanctum + API السيرفر).
///
/// [onFlowEnded] يُستدعى بعد إغلاق الاختبار أو حوار المحاولة المكتملة لتحديث التقدم في الواجهة.
Future<void> openEnrolledQuizLesson(
  BuildContext context, {
  required LessonItemEntity lesson,
  required String courseTitle,
  VoidCallback? onFlowEnded,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final repo = context.read<CoursesRepository>();
  final quizId = lesson.quizId;

  void notifyEnded() {
    if (context.mounted) {
      onFlowEnded?.call();
    }
  }

  if (quizId == null || quizId.isEmpty) {
    messenger.showSnackBar(
      const SnackBar(content: Text('معرّف الاختبار غير متوفر')),
    );
    return;
  }

  if (!lesson.quizIsAvailable) {
    messenger.showSnackBar(
      const SnackBar(content: Text('الاختبار غير متاح حالياً')),
    );
    return;
  }

  final hasInProgress = lesson.currentQuizAttemptId != null &&
      lesson.currentQuizAttemptId!.isNotEmpty;
  if (!lesson.quizCanAttempt && !hasInProgress) {
    messenger.showSnackBar(
      const SnackBar(content: Text('لا يمكنك بدء محاولة جديدة')),
    );
    return;
  }

  String? password;
  if (lesson.quizRequiresPassword && !hasInProgress) {
    password = await promptQuizPassword(context);
    if (!context.mounted) return;
    if (password == null) return;
  }

  var loadingOpen = false;
  void closeLoading() {
    if (loadingOpen && context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      loadingOpen = false;
    }
  }

  if (context.mounted) {
    loadingOpen = true;
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(child: CircularProgressIndicator()),
    );
  }

  int attemptId;
  try {
    if (hasInProgress) {
      attemptId = int.parse(lesson.currentQuizAttemptId!);
    } else {
      final start = await repo.startQuiz(quizId, quizPassword: password);
      if (!context.mounted) return;
      final newId = start.when<int?>(
        success: (d) => d.attemptId,
        error: (message) {
          closeLoading();
          messenger.showSnackBar(SnackBar(content: Text(message)));
          return null;
        },
      );
      if (newId == null) return;
      attemptId = newId;
    }

    final load = await repo.getQuizAttempt(attemptId.toString());
    if (!context.mounted) return;
    closeLoading();

    if (!load.isSuccess) {
      load.when(
        success: (_) {},
        error: (message) {
          messenger.showSnackBar(SnackBar(content: Text(message)));
        },
      );
      return;
    }

    final quizLoad = load.data as QuizAttemptLoadResult;

    if (quizLoad is QuizAttemptAlreadyCompleted) {
      await _showCompletedSummaryDialog(context, quizLoad.summary);
      notifyEnded();
      return;
    }

    if (quizLoad is! QuizAttemptInProgress) {
      return;
    }

    final data = quizLoad.data;
    if (data.questions.isEmpty) {
      messenger.showSnackBar(
        const SnackBar(content: Text('لا توجد أسئلة في هذه المحاولة')),
      );
      return;
    }

    final unsupported =
        data.questions.where((q) => q.isUnsupported).length;
    if (unsupported > 0) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'تخطّي $unsupported سؤالاً غير مدعوم في التطبيق حالياً',
          ),
        ),
      );
    }

    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => QuizScreen(
          quiz: QuizEntity(
            id: quizId,
            title: lesson.title,
            questions: data.questions,
          ),
          courseTitle: courseTitle,
          serverAttemptId: attemptId.toString(),
          coursesRepository: repo,
        ),
      ),
    );
    notifyEnded();
  } catch (_) {
    closeLoading();
    if (context.mounted) {
      messenger.showSnackBar(
        const SnackBar(content: Text('حدث خطأ أثناء فتح الاختبار')),
      );
    }
  }
}
