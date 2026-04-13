import 'package:flutter/material.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/features/courses/data/models/section_model.dart';
import 'package:claudsoft_app/features/courses/presentation/widgets/lesson_item_widget.dart';

/// Accordion section widget for course content (theme-aware Glassmorphism)
class SectionWidget extends StatelessWidget {
  final SectionEntity section;
  final ValueChanged<bool> onExpansionChanged;
  final Function(LessonItemEntity) onLessonTap;

  const SectionWidget({
    super.key,
    required this.section,
    required this.onExpansionChanged,
    required this.onLessonTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final glass = GlassTheme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: glass.cardColorSubtle,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: section.isExpanded
              ? AppColors.primaryBlue.withOpacity(0.4)
              : glass.borderColor,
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
          ),
          child: ExpansionTile(
            key: PageStorageKey(section.id),
            initiallyExpanded: section.isExpanded,
            onExpansionChanged: onExpansionChanged,
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            childrenPadding: EdgeInsets.zero,
            trailing: AnimatedRotation(
              turns: section.isExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                decoration: BoxDecoration(color: glass.cardColorSubtle, shape: BoxShape.circle),
                padding: const EdgeInsets.all(4),
                child: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.primaryBlueLight,
                ),
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    section.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: glass.textPrimary,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: glass.capsuleColor(AppColors.primaryBlue),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: glass.capsuleBorder(AppColors.primaryBlue)),
                  ),
                  child: Text(
                    '${section.lessons.length} درس',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: AppColors.primaryBlueLight,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            children: [
              // Lessons list
              Container(
                decoration: BoxDecoration(
                  color: glass.cardColor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(15),
                    bottomRight: Radius.circular(15),
                  ),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < section.lessons.length; i++) ...[
                      LessonItemWidget(
                        lesson: section.lessons[i],
                        onTap: () => onLessonTap(section.lessons[i]),
                        isLast: i == section.lessons.length - 1,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
