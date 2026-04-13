import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/features/exams/data/models/exam_models.dart';
import 'package:claudsoft_app/features/exams/presentation/cubit/exams_cubit.dart';
import 'package:claudsoft_app/features/exams/presentation/cubit/exams_state.dart';
import 'package:claudsoft_app/features/exams/presentation/screens/exam_details_screen.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';

/// My Exams screen showing all quiz attempts
class MyExamsScreen extends StatelessWidget {
  const MyExamsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    return BlocProvider(
      create: (_) => ExamsCubit()..loadExams(),
      child: CommonScaffold(
        title: 'اختباراتي',
        body: BlocBuilder<ExamsCubit, ExamsState>(
          builder: (context, state) {
            if (state is ExamsLoading) {
              return const LoadingIndicator(message: 'جاري تحميل الاختبارات...');
            }

            if (state is ExamsError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context.read<ExamsCubit>().loadExams(),
              );
            }

            if (state is ExamsLoaded) {
              return DefaultTabController(
                length: 3,
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: glass.cardColor,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: glass.borderColor),
                      ),
                      child: TabBar(
                        labelColor: glass.textPrimary,
                        unselectedLabelColor: glass.textSecondary,
                        indicatorSize: TabBarIndicatorSize.tab,
                        indicator: BoxDecoration(
                          color: glass.primaryBlue.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(15),
                          border: Border.all(color: glass.primaryBlue.withValues(alpha: 0.5)),
                        ),
                        dividerColor: Colors.transparent,
                        tabs: [
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.list, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'الكل (${state.allExams.length})',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.check_circle, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'ناجحة (${state.passedExams.length})',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                          Tab(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.cancel, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  'راسب (${state.failedExams.length})',
                                  style: const TextStyle(fontSize: 12),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children: [
                          _buildExamsList(context, state.allExams),
                          _buildExamsList(context, state.passedExams),
                          _buildExamsList(context, state.failedExams),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildExamsList(BuildContext context, List<ExamResultEntity> exams) {
    if (exams.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.quiz_outlined,
              size: 64,
              color: AppColors.textHint.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'لا توجد اختبارات',
              style: AppTextStyles.bodyLarge.copyWith(
                color: AppColors.textHint,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: exams.length,
      itemBuilder: (context, index) {
        return _ExamCard(exam: exams[index]);
      },
    );
  }
}

class _ExamCard extends StatelessWidget {
  final ExamResultEntity exam;

  const _ExamCard({required this.exam});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = GlassTheme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: glass.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: glass.borderColor),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ExamDetailsScreen(exam: exam),
            ),
          );
        },
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: exam.isPassed
                          ? Colors.green.withValues(alpha: 0.1)
                          : Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Icon(
                      exam.isPassed ? Icons.check_circle : Icons.cancel,
                      color: exam.isPassed ? Colors.green : Colors.red,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          exam.quizTitle,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w900,
                            color: glass.textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          exam.courseTitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: glass.textSecondary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusBadge(isPassed: exam.isPassed),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: glass.capsuleColor(glass.primaryBlue),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: glass.capsuleBorder(glass.primaryBlue)),
                          ),
                          child: Text(
                            '${exam.score}/${exam.total}',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: glass.primaryBlue,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                    ],
                  ),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        size: 14,
                        color: glass.textSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        _formatDate(exam.date),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: glass.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _StatusBadge extends StatelessWidget {
  final bool isPassed;

  const _StatusBadge({required this.isPassed});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    final color = isPassed ? Colors.green : Colors.red;
    final text = isPassed ? 'ناجح' : 'راسب';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: glass.capsuleColor(color),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: glass.capsuleBorder(color)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }
}
