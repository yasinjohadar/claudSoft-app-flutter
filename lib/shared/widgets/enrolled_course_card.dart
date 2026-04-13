import 'package:flutter/material.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Enrolled course card with progress indicator (theme-aware Glassmorphism)
class EnrolledCourseCard extends StatelessWidget {
  final EnrolledCourseEntity course;
  final VoidCallback? onTap;

  const EnrolledCourseCard({
    super.key,
    required this.course,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = GlassTheme.of(context);

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: glass.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: glass.borderColor,
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: glass.shadowColor,
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Course Image with Progress Overlay
            _CourseImage(course: course),

            // Course Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title
                  Text(
                    course.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: glass.textPrimary,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                  ),

                  const SizedBox(height: 16),

                  // Meta info (duration, lessons count) as Glass Capsules
                  _MetaSection(course: course),

                  const SizedBox(height: 16),

                  // Progress Bar
                  _ProgressSection(course: course),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Course image with progress badge
class _CourseImage extends StatelessWidget {
  final EnrolledCourseEntity course;

  const _CourseImage({required this.course});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: course.imageUrl != null
                ? Image.network(
                    course.imageUrl!,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => _buildPlaceholder(context),
                  )
                : _buildPlaceholder(context),
          ),
        ),
        // Progress Badge
        Positioned(
          top: 12,
          right: 12,
          child: _ProgressBadge(course: course),
        ),
        // Completion Badge
        if (course.isCompleted)
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.green.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: glass.borderColorSubtle),
                boxShadow: [
                  BoxShadow(color: glass.shadowColorStrong, blurRadius: 4, offset: const Offset(0, 2)),
                ],
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.check_circle, color: Colors.white, size: 14),
                  SizedBox(width: 4),
                  Text(
                    'مكتمل',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Container(
      color: glass.capsuleColor(AppColors.primaryBlue),
      child: const Center(
        child: Icon(
          Icons.school_outlined,
          size: 48,
          color: AppColors.primaryBlueLight,
        ),
      ),
    );
  }
}

/// Progress badge showing percentage
class _ProgressBadge extends StatelessWidget {
  final EnrolledCourseEntity course;

  const _ProgressBadge({required this.course});

  @override
  Widget build(BuildContext context) {
    final color = course.isCompleted ? Colors.green : AppColors.accentOrange;
    final glass = GlassTheme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: glass.badgeBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: glass.capsuleBorder(color), width: 1.5),
        boxShadow: [
           BoxShadow(
              color: glass.shadowColor,
              blurRadius: 5,
              offset: const Offset(0, 2),
           )
        ]
      ),
      child: Text(
        '${course.completionPercentage.toInt()}%',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

/// Progress bar section
class _ProgressSection extends StatelessWidget {
  final EnrolledCourseEntity course;

  const _ProgressSection({required this.course});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = course.isCompleted ? Colors.green : AppColors.accentOrange;
    final glass = GlassTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              course.isCompleted ? 'تم الإنجاز' : 'التقدم المستمر',
              style: textTheme.labelMedium?.copyWith(
                color: glass.textSecondary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${course.completionPercentage.toInt()}%',
              style: textTheme.labelMedium?.copyWith(
                color: color,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          height: 8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            color: glass.cardColorSubtle,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: course.completionPercentage / 100,
              backgroundColor: Colors.transparent,
              valueColor: AlwaysStoppedAnimation<Color>(
                glass.isDark ? color.withValues(alpha: 0.8) : color,
              ),
              minHeight: 8,
            ),
          ),
        ),
      ],
    );
  }
}

/// Meta section with duration and lessons count formatted as capsules
class _MetaSection extends StatelessWidget {
  final EnrolledCourseEntity course;

  const _MetaSection({required this.course});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Row(
      children: [
        if (course.durationInHours != null) ...[
          _buildCapsule(context, glass, Icons.access_time_filled, '${course.durationInHours} ساعة', AppColors.primaryBlueLight),
          const SizedBox(width: 8),
        ],
        _buildCapsule(context, glass, Icons.play_circle_fill, '${_countLessons()} درس', AppColors.primaryBlueLight),
      ],
    );
  }

  Widget _buildCapsule(BuildContext context, GlassTheme glass, IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: glass.capsuleColor(color),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: glass.capsuleBorder(color)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  int _countLessons() {
    int count = 0;
    for (final section in course.sections) {
      count += section.lessons.length;
    }
    return count;
  }
}
