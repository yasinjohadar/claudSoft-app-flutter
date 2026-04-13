import 'package:flutter/material.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Premium Course card widget with Glassmorphism aesthetic (theme-aware)
class CourseCard extends StatelessWidget {
  final CourseEntity course;
  final VoidCallback? onTap;
  final bool showCategory;

  const CourseCard({
    super.key,
    required this.course,
    this.onTap,
    this.showCategory = true,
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
          borderRadius: BorderRadius.circular(25),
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
            // Course Image with Badge
            _CourseImage(course: course),

            // Course Info
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Category & Title
                  if (showCategory && course.categoryName != null) ...[
                    Text(
                      course.categoryName!,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.primaryBlueLight,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                  ],
                  
                  Text(
                    course.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                      color: glass.textPrimary,
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                  ),

                  const SizedBox(height: 8),

                  // Description
                  Text(
                    course.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: glass.textSecondary,
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: 16),

                  // Meta info row with Glass Pills
                  _MetaRow(course: course),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CourseImage extends StatelessWidget {
  final CourseEntity course;

  const _CourseImage({required this.course});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Stack(
      children: [
        ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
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
        // Glassy Gradient Overlay for depth
        Positioned.fill(
          child: Container(
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(23)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withValues(alpha: 0.05),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.1),
                ],
              ),
            ),
          ),
        ),
        // Price Badge
        Positioned(
          top: 12,
          left: 12,
          child: _PriceBadge(course: course),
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
          Icons.play_circle_fill,
          size: 48,
          color: AppColors.primaryBlueLight,
        ),
      ),
    );
  }
}

class _PriceBadge extends StatelessWidget {
  final CourseEntity course;

  const _PriceBadge({required this.course});

  @override
  Widget build(BuildContext context) {
    final isFree = course.isFree;
    final color = isFree ? Colors.green : AppColors.accentOrange;
    final glass = GlassTheme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: glass.badgeBackground,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
          BoxShadow(
            color: glass.shadowColorStrong,
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Text(
        isFree ? 'مجاني' : '${course.price ?? 0} ر.س',
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class _MetaRow extends StatelessWidget {
  final CourseEntity course;

  const _MetaRow({required this.course});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Row(
      children: [
        if (course.rating != null) ...[
          _buildPill(
            context,
            glass,
            Icons.star_rounded,
            course.rating!.toStringAsFixed(1),
            Colors.amber.shade700,
          ),
          const SizedBox(width: 8),
        ],
        if (course.studentsCount != null) ...[
          _buildPill(
            context,
            glass,
            Icons.people_alt_rounded,
            _formatNumber(course.studentsCount!),
            AppColors.primaryBlueLight,
          ),
        ],
      ],
    );
  }

  Widget _buildPill(BuildContext context, GlassTheme glass, IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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

  String _formatNumber(int number) {
    if (number >= 1000) return '${(number / 1000).toStringAsFixed(1)}k';
    return number.toString();
  }
}
