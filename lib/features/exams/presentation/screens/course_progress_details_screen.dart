import 'package:flutter/material.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/features/exams/data/models/exam_models.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';

/// Course Progress Details screen with full breakdown
class CourseProgressDetailsScreen extends StatelessWidget {
  final CourseProgressEntity progress;

  const CourseProgressDetailsScreen({super.key, required this.progress});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);

    return CommonScaffold(
      title: progress.title,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Overall progress header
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
                            '${progress.progress.toStringAsFixed(0)}%',
                            style: AppTextStyles.displayMedium.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          Text(
                            'من إجمالي التقدم',
                            style: AppTextStyles.bodySmall.copyWith(
                              color: Colors.white.withValues(alpha: 0.8),
                            ),
                          ),
                        ],
                      ),
                      _StatusBadge(status: progress.status),
                    ],
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: progress.progress / 100,
                      backgroundColor: Colors.white.withValues(alpha: 0.2),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                      minHeight: 10,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Video lessons section
            _buildSectionHeader(context, 'الفيديوهات', Icons.play_circle_outline, Colors.blue),
            const SizedBox(height: 12),
            _buildProgressCard(
              context,
              icon: Icons.play_circle,
              title: 'دروس الفيديو',
              completed: progress.completedVideos,
              total: progress.totalVideos,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),

            // Web content section
            _buildSectionHeader(context, 'المحتوى الإلكتروني', Icons.public, Colors.orange),
            const SizedBox(height: 12),
            _buildProgressCard(
              context,
              icon: Icons.web,
              title: 'صفحات الويب',
              completed: progress.completedWeb,
              total: progress.totalWeb,
              color: Colors.orange,
            ),
            const SizedBox(height: 16),

            // Quizzes section
            _buildSectionHeader(context, 'الاختبارات', Icons.quiz_outlined, Colors.purple),
            const SizedBox(height: 12),
            _buildProgressCard(
              context,
              icon: Icons.quiz,
              title: 'الاختبارات',
              completed: progress.completedQuizzes,
              total: progress.totalQuizzes,
              color: Colors.purple,
            ),
            const SizedBox(height: 24),

            // Lesson breakdown
            if (progress.lessonProgress.isNotEmpty) ...[
              Text(
                'تفاصيل الدروس',
                style: AppTextStyles.heading3.copyWith(color: glass.textPrimary),
              ),
              const SizedBox(height: 12),
              ...progress.lessonProgress.map(
                (lesson) => _LessonProgressItem(lesson: lesson),
              ),
            ],

            const SizedBox(height: 24),

            // Resume button
            if (progress.status != ProgressStatus.completed)
              GlassPrimaryButton(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('استئناف الكورس...'),
                    ),
                  );
                },
                icon: Icons.play_arrow_rounded,
                text: progress.status == ProgressStatus.notStarted
                    ? 'ابدأ الكورس الآن'
                    : 'تابع التعلم',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(5),
          ),
          child: Icon(icon, color: color, size: 18),
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: AppTextStyles.heading3.copyWith(color: GlassTheme.of(context).textPrimary),
        ),
      ],
    );
  }

  Widget _buildProgressCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required int completed,
    required int total,
    required Color color,
  }) {
    final percentage = total > 0 ? (completed / total * 100) : 0.0;

    final glass = GlassTheme.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: glass.cardColor,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: glass.borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: glass.textPrimary,
                  ),
                ),
              ),
              Text(
                '$completed / $total',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: color,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: percentage / 100,
              backgroundColor: glass.cardColorSubtle,
              valueColor: AlwaysStoppedAnimation<Color>(
                glass.isDark ? color.withValues(alpha: 0.8) : color,
              ),
              minHeight: 8,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '$completed مكتمل',
                style: TextStyle(
                  fontSize: 11,
                  color: color,
                ),
              ),
              Text(
                '${percentage.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
              Text(
                '${total - completed} متبقي',
                style: TextStyle(
                  fontSize: 11,
                  color: glass.textSecondary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<Color> _getStatusGradient(GlassTheme glass) {
    if (glass.isDark) {
      return [glass.cardColorStrong, glass.cardColorStrong.withValues(alpha: 0.9)];
    }
    switch (progress.status) {
      case ProgressStatus.notStarted:
        return [Colors.grey.shade600, Colors.grey.shade800];
      case ProgressStatus.inProgress:
        return [AppColors.primaryBlue, AppColors.primaryBlue.withValues(alpha: 0.8)];
      case ProgressStatus.completed:
        return [Colors.green.shade600, Colors.green.shade800];
    }
  }
}

class _LessonProgressItem extends StatelessWidget {
  final LessonProgressEntity lesson;

  const _LessonProgressItem({required this.lesson});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isVideo = lesson.type == LessonProgressType.video;

    final glass = GlassTheme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: glass.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: glass.borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: lesson.isCompleted
                  ? Colors.green.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Icon(
              lesson.isCompleted
                  ? Icons.check_circle
                  : (isVideo ? Icons.play_circle_outline : Icons.public),
              color: lesson.isCompleted ? Colors.green : glass.primaryBlue,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  lesson.title,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: glass.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  isVideo ? 'فيديو' : 'محتوى إلكتروني',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: glass.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (isVideo && !lesson.isCompleted && lesson.watchProgress > 0)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: glass.capsuleColor(glass.primaryBlue),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: glass.capsuleBorder(glass.primaryBlue)),
              ),
              child: Text(
                '${lesson.watchProgress.toStringAsFixed(0)}%',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: glass.primaryBlue,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final ProgressStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String text;
    IconData icon;

    switch (status) {
      case ProgressStatus.notStarted:
        color = Colors.white;
        text = 'لم يبدأ';
        icon = Icons.play_circle_outline;
        break;
      case ProgressStatus.inProgress:
        color = Colors.white;
        text = 'قيد التعلم';
        icon = Icons.pending;
        break;
      case ProgressStatus.completed:
        color = Colors.white;
        text = 'مكتمل';
        icon = Icons.check_circle;
        break;
    }

    final glass = GlassTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: glass.badgeBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
