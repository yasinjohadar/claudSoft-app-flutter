import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_strings.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/core/utils/app_helper.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:claudsoft_app/features/auth/presentation/screens/login_screen.dart';
import 'package:claudsoft_app/features/billing/presentation/screens/invoices_screen.dart';
import 'package:claudsoft_app/features/billing/presentation/screens/payments_screen.dart';
import 'package:claudsoft_app/features/categories/presentation/screens/categories_screen.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/courses_screen.dart';
import 'package:claudsoft_app/features/exams/presentation/screens/my_exams_screen.dart';
import 'package:claudsoft_app/features/exams/presentation/screens/course_progress_screen.dart';
import 'package:claudsoft_app/features/exams/presentation/cubit/exams_cubit.dart';
import 'package:claudsoft_app/features/my_courses/presentation/screens/my_courses_screen.dart';
import 'package:claudsoft_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:claudsoft_app/features/resources/presentation/screens/external_resources_screen.dart';
import 'package:claudsoft_app/features/search/presentation/screens/search_screen.dart';
import 'package:claudsoft_app/features/settings/presentation/cubit/theme_cubit.dart';
import 'package:claudsoft_app/shared/screens/main_navigation_screen.dart';
import 'package:claudsoft_app/shared/widgets/state_widgets.dart';

/// App drawer widget with profile and navigation links
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final glass = GlassTheme.of(context);

    return Drawer(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Stack(
        children: [
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 25, sigmaY: 25),
              child: Container(
                decoration: BoxDecoration(
                  color: glass.drawerBackground,
                  border: Border(
                    left: BorderSide(color: glass.borderColorSubtle, width: 1.5),
                  ),
                ),
              ),
            ),
          ),
          Column(
            children: [
              // Profile Header
              Container(
                width: double.infinity,
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 24,
                  left: 20,
                  right: 20,
                  bottom: 24,
                ),
                decoration: BoxDecoration(
                  color: glass.drawerHeaderBackground,
                  border: Border(
                    bottom: BorderSide(color: glass.borderColorSubtle, width: 1),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Avatar with Logo
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: glass.logoContainerColor,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: glass.shadowColor,
                            blurRadius: 15,
                            offset: const Offset(0, 5),
                          )
                        ],
                        border: Border.all(
                          color: glass.borderColor,
                          width: 3,
                        ),
                      ),
                      child: const Center(
                        child: Image(
                          image: AssetImage('assets/logo/logo.png'),
                          width: 45,
                          height: 45,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    // Name - from AuthCubit
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        final userName = state is AuthAuthenticated && state.user != null
                            ? state.user!.name
                            : 'طالب';
                        return Text(
                          userName,
                          style: AppTextStyles.heading2.copyWith(
                            color: glass.textPrimary,
                            fontWeight: FontWeight.bold,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 4),
                    // Email - from AuthCubit
                    BlocBuilder<AuthCubit, AuthState>(
                      builder: (context, state) {
                        final userEmail = state is AuthAuthenticated && state.user != null
                            ? state.user!.email
                            : '';
                        return Text(
                          userEmail,
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: glass.textHint,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    // Stats row
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      decoration: BoxDecoration(
                        color: glass.drawerStatsBackground,
                        borderRadius: BorderRadius.circular(15),
                        border: Border.all(color: glass.borderColor, width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: glass.shadowColor,
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildDrawerStatItem('12', 'دورة'),
                          Container(
                            width: 1,
                            height: 30,
                            color: glass.dividerColor,
                          ),
                          _buildDrawerStatItem('48', 'ساعة'),
                          Container(
                            width: 1,
                            height: 30,
                            color: glass.dividerColor,
                          ),
                          _buildDrawerStatItem('5', 'شهادة'),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

          // Menu Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                const SizedBox(height: 8),

                // Home
                _buildDrawerItem(
                  context,
                  icon: Icons.home_outlined,
                  title: AppStrings.home,
                  onTap: () => _navigateAndClose(context, 0),
                ),

                // My Courses
                _buildDrawerItem(
                  context,
                  icon: Icons.school_outlined,
                  title: AppStrings.myCourses,
                  onTap: () => _navigateAndClose(context, 2),
                ),

                // Categories
                _buildDrawerItem(
                  context,
                  icon: Icons.category_outlined,
                  title: AppStrings.categories,
                  onTap: () => _navigateAndClose(context, 1),
                ),

                // Search
                _buildDrawerItem(
                  context,
                  icon: Icons.search,
                  title: AppStrings.search,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SearchScreen(),
                      ),
                    );
                  },
                ),

                const Divider(indent: 16, endIndent: 16),

                // All Courses
                _buildDrawerItem(
                  context,
                  icon: Icons.play_circle_outline,
                  title: AppStrings.courses,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CoursesScreen(),
                      ),
                    );
                  },
                ),

                // Profile
                _buildDrawerItem(
                  context,
                  icon: Icons.person_outline,
                  title: AppStrings.profile,
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfileScreen(),
                      ),
                    );
                  },
                ),

                const Divider(indent: 16, endIndent: 16),

                // Invoices
                _buildDrawerItem(
                  context,
                  icon: Icons.receipt_long_outlined,
                  title: 'فواتيري',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const InvoicesScreen(),
                      ),
                    );
                  },
                ),

                // Payments
                _buildDrawerItem(
                  context,
                  icon: Icons.payment_outlined,
                  title: 'مدفوعاتي',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const PaymentsScreen(),
                      ),
                    );
                  },
                ),

                // My Exams
                _buildDrawerItem(
                  context,
                  icon: Icons.quiz_outlined,
                  title: 'اختباراتي',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BlocProvider(
                          create: (_) => ExamsCubit(
                            repository: context.read<CoursesRepository>(),
                          )..loadExams(),
                          child: const MyExamsScreen(),
                        ),
                      ),
                    );
                  },
                ),

                // Course Progress
                _buildDrawerItem(
                  context,
                  icon: Icons.trending_up,
                  title: 'تقدمي في الكورسات',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CourseProgressScreen(),
                      ),
                    );
                  },
                ),

                // External resources library
                _buildDrawerItem(
                  context,
                  icon: Icons.library_books_outlined,
                  title: 'مكتبة الموارد',
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ExternalResourcesScreen(),
                      ),
                    );
                  },
                ),

                const Divider(indent: 16, endIndent: 16),

                // Theme Toggle
                BlocBuilder<ThemeCubit, ThemeState>(
                  builder: (context, themeState) {
                    return _buildDrawerItem(
                      context,
                      icon: themeState.isDark
                          ? Icons.light_mode_outlined
                          : Icons.dark_mode_outlined,
                      title: themeState.isDark
                          ? 'الوضع الفاتح'
                          : 'الوضع الداكن',
                      onTap: () => context.read<ThemeCubit>().toggleTheme(),
                    );
                  },
                ),

                // Help
                _buildDrawerItem(
                  context,
                  icon: Icons.help_outline,
                  title: AppStrings.help,
                  onTap: () => _showComingSoon(context),
                ),

                // About
                _buildDrawerItem(
                  context,
                  icon: Icons.info_outline,
                  title: AppStrings.about,
                  onTap: () => _showAboutDialog(context),
                ),

                const Divider(indent: 16, endIndent: 16),

                // Logout
                _buildDrawerItem(
                  context,
                  icon: Icons.logout,
                  title: AppStrings.logout,
                  iconColor: AppColors.error,
                  textColor: AppColors.error,
                  onTap: () async {
                    Navigator.pop(context);
                    final confirmed = await AppHelper.showConfirmationDialog(
                      context,
                      title: AppStrings.logout,
                      message: AppStrings.logoutConfirmation,
                    );
                    if (confirmed && context.mounted) {
                      context.read<AuthCubit>().logout();
                      Navigator.pushAndRemoveUntil(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const LoginScreen(),
                        ),
                        (route) => false,
                      );
                    }
                  },
                ),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ],
      ),
        ],
      ),
    );
  }

  Widget _buildDrawerStatItem(String value, String label) {
    return Builder(
      builder: (context) {
        final glass = GlassTheme.of(context);
        return Column(
          children: [
            Text(
              value,
              style: AppTextStyles.labelLarge.copyWith(
                color: glass.textPrimary,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: AppTextStyles.caption.copyWith(
                color: glass.textHint,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildDrawerItem(
    BuildContext context, {
    required IconData icon,
    required String title,
    required VoidCallback onTap,
    Color? iconColor,
    Color? textColor,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return ListTile(
      leading: Icon(
        icon,
        color: iconColor ?? colorScheme.primary,
      ),
      title: Text(
        title,
        style: AppTextStyles.labelLarge.copyWith(
          color: textColor ?? colorScheme.onSurface,
        ),
      ),
      trailing: Icon(
        Icons.arrow_back_ios_new,
        size: 16,
        color: colorScheme.onSurfaceVariant,
      ),
      onTap: onTap,
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
    );
  }

  void _navigateAndClose(BuildContext context, int index) {
    Navigator.pop(context);
    final mainNavState = context.findAncestorStateOfType<MainNavigationScreenState>();
    mainNavState?.setIndex(index);
  }

  void _showComingSoon(BuildContext context) {
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('قريباً...'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    Navigator.pop(context);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          AppStrings.appName,
          style: AppTextStyles.heading3,
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'الإصدار: 1.0.0',
              style: AppTextStyles.bodyMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'تطبيق أكاديمية كلاود سوفت للتعلم الإلكتروني',
              style: AppTextStyles.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إغلاق'),
          ),
        ],
      ),
    );
  }
}
