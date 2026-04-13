import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/features/exams/data/models/exam_models.dart';
import 'package:claudsoft_app/features/exams/presentation/cubit/exams_cubit.dart';
import 'package:claudsoft_app/features/exams/presentation/cubit/exams_state.dart';
import 'package:claudsoft_app/features/exams/presentation/screens/course_progress_details_screen.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';

/// Course Progress screen showing all enrolled courses progress
class CourseProgressScreen extends StatelessWidget {
  const CourseProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ProgressCubit()..loadProgress(),
      child: CommonScaffold(
        title: 'تقدمي في الكورسات',
        body: BlocBuilder<ProgressCubit, ExamsState>(
          builder: (context, state) {
            if (state is ProgressLoading) {
              return const LoadingIndicator(message: 'جاري تحميل التقدم...');
            }

            if (state is ProgressError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context.read<ProgressCubit>().loadProgress(),
              );
            }

            if (state is ProgressLoaded) {
              return Column(
                children: [
                  // Overall progress summary
                  _buildOverallSummary(context, state),

                  // Courses list
                  Expanded(
                    child: ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: state.coursesProgress.length,
                      itemBuilder: (context, index) {
                        return _CourseProgressCard(
                          progress: state.coursesProgress[index],
                        );
                      },
                    ),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildOverallSummary(BuildContext context, ProgressLoaded state) {
    final glass = GlassTheme.of(context);
    final cardColor = glass.isDark ? glass.cardColorStrong : glass.primaryBlue.withValues(alpha: 0.85);

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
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
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem(
                context,
                '${state.averageProgress.toStringAsFixed(0)}%',
                'متوسط التقدم',
                Icons.trending_up,
              ),
              Container(width: 1, height: 35, color: glass.borderColor),
              _buildStatItem(
                context,
                '${state.totalCompletedCourses}',
                'كورس مكتمل',
                Icons.check_circle,
              ),
              Container(width: 1, height: 35, color: glass.borderColor),
              _buildStatItem(
                context,
                '${state.coursesProgress.length}',
                'إجمالي الكورسات',
                Icons.play_circle,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(BuildContext context, String value, String label, IconData icon) {
    final glass = GlassTheme.of(context);
    final color = glass.isDark ? glass.textPrimary : Colors.white;

    return Column(
      children: [
        Icon(icon, color: glass.isDark ? glass.primaryBlue : Colors.white, size: 24),
        const SizedBox(height: 8),
        Text(
          value,
          style: AppTextStyles.heading3.copyWith(
            color: color,
            fontWeight: FontWeight.w900,
          ),
        ),
        Text(
          label,
          style: AppTextStyles.caption.copyWith(
            color: color.withValues(alpha: 0.8),
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _CourseProgressCard extends StatelessWidget {
  final CourseProgressEntity progress;

  const _CourseProgressCard({required this.progress});

  @override
  Widget build(BuildContext context) {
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
              builder: (_) => CourseProgressDetailsScreen(progress: progress),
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
                      color: _getStatusColor().withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Icon(
                      _getStatusIcon(),
                      color: _getStatusColor(),
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          progress.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w900,
                            color: glass.textPrimary,
                            fontSize: 14,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        _StatusBadge(status: progress.status),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${progress.progress.toStringAsFixed(0)}%',
                        style: AppTextStyles.heading3.copyWith(
                          color: _getStatusColor(),
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'مكتمل',
                        style: AppTextStyles.caption.copyWith(
                          color: glass.textSecondary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: progress.progress / 100,
                  backgroundColor: glass.cardColorSubtle,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    glass.isDark ? _getStatusColor().withValues(alpha: 0.8) : _getStatusColor(),
                  ),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 12),

              // Progress details row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildProgressItem(
                    context,
                    Icons.play_circle_outline,
                    'الفيديو',
                    '${progress.completedVideos}/${progress.totalVideos}',
                  ),
                  _buildProgressItem(
                    context,
                    Icons.public,
                    'الويب',
                    '${progress.completedWeb}/${progress.totalWeb}',
                  ),
                  _buildProgressItem(
                    context,
                    Icons.quiz_outlined,
                    'الاختبارات',
                    '${progress.completedQuizzes}/${progress.totalQuizzes}',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressItem(BuildContext context, IconData icon, String label, String value) {
    final glass = GlassTheme.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: glass.primaryBlue),
        const SizedBox(width: 4),
        Text(
          '$label: $value',
          style: TextStyle(
            fontSize: 11,
            color: glass.textSecondary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Color _getStatusColor() {
    switch (progress.status) {
      case ProgressStatus.notStarted:
        return Colors.grey;
      case ProgressStatus.inProgress:
        return AppColors.primaryBlue;
      case ProgressStatus.completed:
        return Colors.green;
    }
  }

  IconData _getStatusIcon() {
    switch (progress.status) {
      case ProgressStatus.notStarted:
        return Icons.play_circle_outline;
      case ProgressStatus.inProgress:
        return Icons.pending;
      case ProgressStatus.completed:
        return Icons.check_circle;
    }
  }
}

class _StatusBadge extends StatelessWidget {
  final ProgressStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;

    switch (status) {
      case ProgressStatus.notStarted:
        color = Colors.grey;
        text = 'لم يبدأ';
        break;
      case ProgressStatus.inProgress:
        color = AppColors.primaryBlue;
        text = 'قيد التعلم';
        break;
      case ProgressStatus.completed:
        color = Colors.green;
        text = 'مكتمل';
        break;
    }

    final glass = GlassTheme.of(context);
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
          fontSize: 10,
          fontWeight: FontWeight.w900,
          color: color,
        ),
      ),
    );
  }
}
