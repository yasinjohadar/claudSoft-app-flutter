import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_strings.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:claudsoft_app/features/categories/presentation/screens/categories_screen.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/course_details_screen.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/courses_screen.dart';
import 'package:claudsoft_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:claudsoft_app/features/home/presentation/cubit/home_state.dart';
import 'package:claudsoft_app/features/my_courses/presentation/screens/my_courses_screen.dart';
import 'package:claudsoft_app/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:claudsoft_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:claudsoft_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:claudsoft_app/features/search/presentation/screens/search_screen.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';
import 'package:claudsoft_app/shared/cubit/navigation_cubit.dart';

/// Main navigation screen that holds the persistent bottom navigation bar
/// and displays the selected tab content using IndexedStack to preserve state
class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  MainNavigationScreenState createState() => MainNavigationScreenState();
}

class MainNavigationScreenState extends State<MainNavigationScreen> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const _HomeTabContent(),
      const CategoriesScreen(),
      const MyCoursesScreen(),
      const ProfileScreen(),
    ];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<UnreadNotificationsCubit>().refresh();
    });
  }

  void setIndex(int index) {
    context.read<NavigationCubit>().setIndex(index);
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;

    final glass = GlassTheme.of(context);

    return BlocBuilder<NavigationCubit, int>(
      builder: (context, currentIndex) {
        return Scaffold(
          key: scaffoldKey,
          extendBody: true,
          drawer: const AppDrawer(),
          body: Container(
            width: double.infinity,
            height: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: glass.scaffoldGradient,
                stops: glass.scaffoldGradientStops,
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  top: -screenSize.height * 0.1,
                  right: -screenSize.width * 0.1,
                  child: Container(
                    width: screenSize.width * 0.6,
                    height: screenSize.width * 0.6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: glass.orbBlue,
                    ),
                  ),
                ),
                Positioned(
                  top: screenSize.height * 0.3,
                  left: -screenSize.width * 0.2,
                  child: Container(
                    width: screenSize.width * 0.35,
                    height: screenSize.width * 0.35,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: glass.orbOrange,
                    ),
                  ),
                ),
                Positioned.fill(
                  child: BackdropFilter(
                    filter: ui.ImageFilter.blur(sigmaX: 40.0, sigmaY: 40.0),
                    child: Container(
                      color: glass.backdropOverlay,
                    ),
                  ),
                ),
                IndexedStack(
                  index: currentIndex,
                  children: _screens,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Home tab content - extracted from HomeScreen to avoid duplicate scaffold
class _HomeTabContent extends StatelessWidget {
  const _HomeTabContent();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeCubit(
        categoriesRepository: context.read(),
        coursesRepository: context.read(),
      )..loadHomeData(),
      child: CommonScaffold(
        title: AppStrings.appName,
        actions: [
          _buildNotificationBadge(context),
        ],
        body: BlocBuilder<HomeCubit, HomeState>(
          builder: (context, state) {
            if (state is HomeLoading) {
              return const LoadingIndicator(message: AppStrings.loading);
            }

            if (state is HomeError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context.read<HomeCubit>().loadHomeData(),
              );
            }

            if (state is HomeLoaded) {
              return RefreshIndicator(
                onRefresh: () => context.read<HomeCubit>().loadHomeData(),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Padding(
                    // Add padding at the bottom so content doesn't get hidden behind the floating nav bar
                    padding: const EdgeInsets.only(bottom: 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        _buildWelcomeSection(context),
                        const SizedBox(height: 12),
                        _buildSearchBar(context),
                        _buildCategoriesSection(context, state),
                        _buildFeaturedCoursesSection(context, state),
                      ],
                    ),
                  ),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildNotificationBadge(BuildContext context) {
    final glass = GlassTheme.of(context);
    return BlocBuilder<UnreadNotificationsCubit, int>(
      builder: (context, unreadCount) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined, color: AppColors.primaryBlueDark),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationsScreen(),
                  ),
                ).then((_) {
                  if (context.mounted) {
                    context.read<UnreadNotificationsCubit>().refresh();
                  }
                });
              },
              iconSize: 26,
            ),
            if (unreadCount > 0)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange.withValues(alpha: 0.8),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(color: glass.shadowColor, blurRadius: 4),
                    ]
                  ),
                  constraints: const BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  child: Center(
                    child: Text(
                      unreadCount > 99 ? '99+' : unreadCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: glass.cardColorStrong,
        borderRadius: BorderRadius.circular(25),
        border: Border.all(
          color: glass.borderColor,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 15.0, sigmaY: 15.0),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: glass.logoContainerColor,
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: glass.shadowColor,
                            blurRadius: 10,
                            offset: const Offset(0, 5),
                          ),
                        ],
                        border: Border.all(color: glass.borderColorSubtle),
                      ),
                      child: const Center(
                        child: Image(
                          image: AssetImage('assets/logo/logo.png'),
                          width: 36,
                          height: 36,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppStrings.welcome,
                            style: AppTextStyles.bodyMedium.copyWith(
                              color: glass.textSecondary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          BlocBuilder<AuthCubit, AuthState>(
                            builder: (context, state) {
                              final userName = state is AuthAuthenticated && state.user != null
                                  ? state.user!.name
                                  : 'طالب';
                              return Text(
                                userName,
                                style: AppTextStyles.heading2.copyWith(
                                  color: glass.textPrimary,
                                  fontWeight: FontWeight.w900,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                  decoration: BoxDecoration(
                    color: glass.isDark 
                        ? glass.cardColor // More subtle in dark mode
                        : glass.primaryBlue.withValues(alpha: 0.8),
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(color: glass.borderColorSubtle),
                    boxShadow: [
                      BoxShadow(
                        color: glass.shadowColor,
                        blurRadius: 15,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildStatItem('12', 'دورة', context),
                      Container(width: 1, height: 35, color: glass.borderColorSubtle),
                      _buildStatItem('48', 'ساعة', context),
                      Container(width: 1, height: 35, color: glass.borderColorSubtle),
                      _buildStatItem('5', 'شهادات', context),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, BuildContext context) {
    final glass = GlassTheme.of(context);
    final color = glass.isDark ? glass.textPrimary : Colors.white;
    return Column(
      children: [
        Text(
          value,
          style: AppTextStyles.heading3.copyWith(color: color, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 4),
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

  Widget _buildSearchBar(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        decoration: BoxDecoration(
          color: glass.cardColorStrong,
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
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 10.0, sigmaY: 10.0),
            child: TextField(
              textAlign: TextAlign.right,
              textDirection: TextDirection.rtl,
              style: TextStyle(color: glass.textPrimary, fontWeight: FontWeight.bold),
              decoration: InputDecoration(
                hintText: AppStrings.searchCourses,
                hintStyle: AppTextStyles.bodyMedium.copyWith(color: glass.textHint),
                prefixIcon: Icon(Icons.search, color: glass.primaryBlue),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                errorBorder: InputBorder.none,
                focusedErrorBorder: InputBorder.none,
                filled: false,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 16,
                ),
              ),
              readOnly: true,
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SearchScreen()),
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(BuildContext context, HomeLoaded state) {
    final glass = GlassTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.browseCategories, style: AppTextStyles.heading3.copyWith(color: glass.textPrimary, fontWeight: FontWeight.w900)),
              TextButton(
                onPressed: () {
                  final mainNavState = context.findAncestorStateOfType<MainNavigationScreenState>();
                  mainNavState?.setIndex(1);
                },
                child: Text(
                  AppStrings.viewAll,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: glass.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 190,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: state.categories.length,
            reverse: true,
            itemBuilder: (context, index) {
              final category = state.categories[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: index == state.categories.length - 1 ? 0 : 12,
                ),
                child: CategoryCard(
                  category: category,
                  isHorizontal: true,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => CoursesScreen(
                          categoryId: category.id,
                          categoryName: category.name,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturedCoursesSection(BuildContext context, HomeLoaded state) {
    final glass = GlassTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.featuredCourses, style: AppTextStyles.heading3.copyWith(color: glass.textPrimary, fontWeight: FontWeight.w900)),
              TextButton(
                onPressed: () {
                  final mainNavState = context.findAncestorStateOfType<MainNavigationScreenState>();
                  mainNavState?.setIndex(1);
                },
                child: Text(
                  AppStrings.viewAll,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: glass.primaryBlue,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 330,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: state.featuredCourses.length,
            reverse: true,
            itemBuilder: (context, index) {
              final course = state.featuredCourses[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: index == state.featuredCourses.length - 1 ? 0 : 16,
                ),
                child: SizedBox(
                  width: 280,
                  child: CourseCard(
                    course: course,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              CourseDetailsScreen(courseId: course.id),
                        ),
                      );
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
