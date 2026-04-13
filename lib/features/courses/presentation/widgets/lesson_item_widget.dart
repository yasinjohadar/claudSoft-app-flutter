import 'package:flutter/material.dart';
import 'package:claudsoft_app/features/courses/data/models/section_model.dart';

/// Lesson item widget for individual lesson display
class LessonItemWidget extends StatelessWidget {
  final LessonItemEntity lesson;
  final VoidCallback onTap;
  final bool isLast;

  const LessonItemWidget({
    super.key,
    required this.lesson,
    required this.onTap,
    this.isLast = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isLocked = lesson.isLocked;
    final isVideo = lesson.isVideo;
    final isQuiz = lesson.isQuiz;

    return InkWell(
      onTap: isLocked ? () => _showLockedMessage(context) : onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: isLast
              ? null
              : Border(
                  bottom: BorderSide(
                    color: colorScheme.outlineVariant.withOpacity(0.2),
                  ),
                ),
        ),
        child: Row(
          children: [
            // Lesson type icon (Video/Web or Lock)
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: isLocked
                    ? colorScheme.surfaceContainerHighest
                    : isQuiz
                        ? Colors.purple
                        : isVideo
                            ? colorScheme.primary
                            : Colors.orange,
                borderRadius: BorderRadius.circular(5),
              ),
              child: Center(
                  child: Icon(
                  isLocked
                      ? Icons.lock_outline
                      : isQuiz
                          ? Icons.quiz_outlined
                          : isVideo
                              ? Icons.play_arrow
                              : Icons.public,
                  size: 18,
                  color: isLocked
                      ? colorScheme.onSurfaceVariant
                      : Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 12),

            // Lesson info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    lesson.title,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: isLocked
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.onSurface,
                      fontWeight: isLocked ? FontWeight.w500 : FontWeight.w600,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Lesson type badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isQuiz
                              ? Colors.purple.withOpacity(0.12)
                              : isVideo
                                  ? colorScheme.primary.withOpacity(0.1)
                                  : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isQuiz
                                  ? Icons.quiz_outlined
                                  : isVideo
                                      ? Icons.videocam
                                      : Icons.web,
                              size: 12,
                              color: isQuiz
                                  ? Colors.purple
                                  : isVideo
                                      ? colorScheme.primary
                                      : Colors.orange,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isQuiz
                                  ? 'اختبار'
                                  : isVideo
                                      ? 'فيديو'
                                      : 'ويب',
                              style: theme.textTheme.labelSmall?.copyWith(
                                color: isQuiz
                                    ? Colors.purple
                                    : isVideo
                                        ? colorScheme.primary
                                        : Colors.orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Icon(
                        Icons.timer_outlined,
                        size: 14,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        lesson.duration,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Free/Locked badge
            if (!isLocked)
              Container(
                margin: const EdgeInsets.only(right: 8),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Text(
                  'مجاني',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showLockedMessage(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Row(
          children: [
            Icon(Icons.lock_outline, color: Colors.white, size: 20),
            SizedBox(width: 8),
            Text('يجب الاشتراك أولاً للوصول لهذا الدرس'),
          ],
        ),
        backgroundColor: Colors.orange.shade700,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}
