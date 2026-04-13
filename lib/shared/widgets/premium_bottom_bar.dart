import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_strings.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/shared/cubit/navigation_cubit.dart';
import 'dart:ui' as ui;

class PremiumBottomBar extends StatelessWidget {
  const PremiumBottomBar({super.key});

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);
    
    return BlocBuilder<NavigationCubit, int>(
      builder: (context, currentIndex) {
        return SafeArea(
          child: Container(
            margin: const EdgeInsets.only(left: 20, right: 20, bottom: 20),
            height: 70,
            decoration: BoxDecoration(
              color: glass.bottomBarColor,
              borderRadius: BorderRadius.circular(35),
              border: Border.all(
                color: glass.borderColorSubtle,
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: glass.shadowColor,
                  blurRadius: 30,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(35),
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 20.0, sigmaY: 20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItem(context, Icons.home_outlined, Icons.home, AppStrings.home, 0, currentIndex),
                    _buildNavItem(context, Icons.category_outlined, Icons.category, AppStrings.categories, 1, currentIndex),
                    _buildNavItem(context, Icons.school_outlined, Icons.school, AppStrings.myCourses, 2, currentIndex),
                    _buildNavItem(context, Icons.person_outline, Icons.person, AppStrings.profile, 3, currentIndex),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(BuildContext context, IconData inactiveIcon, IconData activeIcon, String label, int index, int currentIndex) {
    final glass = GlassTheme.of(context);
    final isSelected = currentIndex == index;
    
    return GestureDetector(
      onTap: () {
        // If we are in a sub-page (detail page), we might want to pop until main navigation
        final navigationCubit = context.read<NavigationCubit>();
        navigationCubit.setIndex(index);
        
        // Use a simple check to see if we can pop back to the main shell
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutQuint,
        padding: EdgeInsets.symmetric(horizontal: isSelected ? 18 : 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(25),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: glass.shadowColor,
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  )
                ]
              : [],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : inactiveIcon,
              color: isSelected ? Colors.white : glass.textHint,
              size: 26,
            ),
            if (isSelected) ...[
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.labelMedium.copyWith(
                  fontSize: 13,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
