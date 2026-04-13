import 'package:flutter/material.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/shared/models/models.dart';

/// Premium Category card widget with Glassmorphism aesthetic (theme-aware)
class CategoryCard extends StatelessWidget {
  final CategoryEntity category;
  final VoidCallback? onTap;
  final bool isHorizontal;

  const CategoryCard({
    super.key,
    required this.category,
    this.onTap,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    if (isHorizontal) {
      return _buildHorizontalCard(context);
    }
    return _buildVerticalCard(context);
  }

  Widget _buildHorizontalCard(BuildContext context) {
    final glass = GlassTheme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 155,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        decoration: BoxDecoration(
          color: glass.cardColor,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(color: glass.borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: glass.shadowColor,
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                color: glass.iconCircleBackground,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: glass.shadowColor,
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(
                _getCategoryIcon(),
                color: AppColors.primaryBlueLight,
                size: 30,
              ),
            ),
            const Spacer(),
            Text(
              category.name,
              style: AppTextStyles.labelLarge.copyWith(
                fontWeight: FontWeight.w900,
                color: glass.textPrimary,
                height: 1.2,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: glass.capsuleColor(AppColors.primaryBlue),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${category.coursesCount} دورة',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.primaryBlueLight,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVerticalCard(BuildContext context) {
    final glass = GlassTheme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: glass.cardColor,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: glass.borderColor, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: glass.shadowColor,
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: glass.iconCircleBackground,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: glass.shadowColor,
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Icon(
                _getCategoryIcon(),
                color: AppColors.primaryBlueLight,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    category.name,
                    style: AppTextStyles.labelLarge.copyWith(
                      fontWeight: FontWeight.w900,
                      color: glass.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: glass.capsuleColor(AppColors.primaryBlue),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      '${category.coursesCount} دورة تدريبية',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primaryBlueLight,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: glass.iconCircleBackground,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(color: glass.shadowColor, blurRadius: 5),
                ],
              ),
              child: Icon(
                Icons.arrow_back_ios_new,
                size: 16,
                color: AppColors.primaryBlueLight,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getCategoryIcon() {
    final name = category.name.toLowerCase();
    if (name.contains('برمج') || name.contains('تطوير')) {
      return Icons.code_rounded;
    } else if (name.contains('ويب')) {
      return Icons.web_rounded;
    } else if (name.contains('موبايل') || name.contains('تطبيقات')) {
      return Icons.phone_android_rounded;
    } else if (name.contains('بيانات') || name.contains('تحليل')) {
      return Icons.analytics_rounded;
    } else if (name.contains('أمن') || name.contains('حماية')) {
      return Icons.security_rounded;
    } else if (name.contains('تصميم')) {
      return Icons.design_services_rounded;
    } else if (name.contains('شبكات')) {
      return Icons.wifi_rounded;
    } else if (name.contains('ذكاء') || name.contains('اصطناعي')) {
      return Icons.psychology_rounded;
    } else if (name.contains('سحابة') || name.contains('cloud')) {
      return Icons.cloud_rounded;
    }
    return Icons.category_rounded;
  }
}
