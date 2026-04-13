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
import 'package:claudsoft_app/features/home/presentation/cubit/home_cubit.dart';
import 'package:claudsoft_app/features/home/presentation/cubit/home_state.dart';
import 'package:claudsoft_app/features/my_courses/presentation/cubit/my_courses_cubit.dart';
import 'package:claudsoft_app/features/my_courses/presentation/screens/my_courses_screen.dart';
import 'package:claudsoft_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:claudsoft_app/features/search/presentation/screens/search_screen.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/courses_screen.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/course_details_screen.dart';
import 'package:claudsoft_app/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:claudsoft_app/features/notifications/presentation/cubit/unread_notifications_cubit.dart';
import 'package:claudsoft_app/features/my_courses/presentation/cubit/my_courses_state.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';

/// Main home screen with bottom navigation
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  HomeScreenState createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();

  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [
      const _HomeTab(),
      const CategoriesScreen(),
      const MyCoursesScreen(),
      const ProfileScreen(),
    ];
  }

  void setIndex(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final glass = GlassTheme.of(context);

    return Scaffold(
      key: scaffoldKey,
      drawer: const AppDrawer(),
      body: _screens[_currentIndex],
      bottomNavigationBar: ClipRRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              color: glass.bottomBarColor,
              border: Border(
                top: BorderSide(color: glass.borderColorSubtle),
              ),
              boxShadow: [
                BoxShadow(
                  color: glass.shadowColor,
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                Icons.home_outlined,
                Icons.home,
                AppStrings.home,
                0,
              ),
              _buildNavItem(
                Icons.category_outlined,
                Icons.category,
                AppStrings.categories,
                1,
              ),
              _buildNavItem(
                Icons.school_outlined,
                Icons.school,
                AppStrings.myCourses,
                2,
              ),
              _buildNavItem(
                Icons.person_outline,
                Icons.person,
                AppStrings.profile,
                3,
              ),
            ],
          ),
        ),
        ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    IconData inactiveIcon,
    IconData activeIcon,
    String label,
    int index,
  ) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () => setState(() => _currentIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.accentBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSelected ? activeIcon : inactiveIcon,
              color: isSelected ? AppColors.primaryBlue : AppColors.textHint,
              size: 24,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: AppTextStyles.labelMedium.copyWith(
                fontSize: 10,
                color: isSelected ? AppColors.primaryBlue : AppColors.textHint,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Home tab content
class _HomeTab extends StatelessWidget {
  const _HomeTab();

  @override
  Widget build(BuildContext context) {
    final homeState = context.findAncestorStateOfType<HomeScreenState>();
    final glass = GlassTheme.of(context);

    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) => HomeCubit(
            categoriesRepository: context.read(),
            coursesRepository: context.read(),
          )..loadHomeData(),
        ),
        BlocProvider(
          create: (_) => MyCoursesCubit(context.read())..loadMyCourses(),
        ),
      ],
      child: Container(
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
          // Global Glass Background Orbs
          Positioned(
            top: -100,
            right: -50,
            child: Container(
              width: 300,
              height: 300,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: GlassTheme.of(context).orbBlue,
              ),
            ),
          ),
          Positioned(
            bottom: 100,
            left: -80,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: GlassTheme.of(context).orbOrange,
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 40.0, sigmaY: 40.0),
              child: Container(
                color: GlassTheme.of(context).backdropOverlay,
              ),
            ),
          ),
          
          Scaffold(
            backgroundColor: Colors.transparent,
            extendBody: true,
            appBar: AppBar(
              backgroundColor: GlassTheme.of(context).appBarColor,
              elevation: 0,
              flexibleSpace: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                child: Container(color: Colors.transparent),
              ),
          leading: IconButton(
            icon: PremiumMenuIcon(),
            onPressed: () => homeState?.scaffoldKey.currentState?.openDrawer(),
          ),
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: GlassTheme.of(context).logoContainerColor,
                  borderRadius: BorderRadius.circular(5),
                ),
                child: const Image(
                  image: AssetImage('assets/logo/logo.png'),
                  width: 24,
                  height: 24,
                ),
              ),
              const SizedBox(width: 8),
              Text(AppStrings.appName, style: TextStyle(color: GlassTheme.of(context).textPrimary)),
            ],
          ),
          actions: [
            _buildNotificationBadge(context),
          ],
        ),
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
                  padding: const EdgeInsets.only(bottom: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 16),
                      _buildWelcomeSection(context),
                      _buildSearchBar(context),
                      _buildCategoriesSection(context, state),
                      _buildMyCoursesSection(context),
                    ],
                  ),
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    ],
    ),
    ),
    );
  }

  Widget _buildWelcomeSection(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: glass.cardColorStrong,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: glass.borderColor, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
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
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: glass.shadowColor,
                      blurRadius: 10,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: const Center(
                  child: Image(
                    image: AssetImage('assets/logo/logo.png'),
                    width: 40,
                    height: 40,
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('12', 'دورة', AppColors.primaryBlueLight),
              _buildStatDivider(context),
              _buildStatItem('48', 'ساعة', Colors.purple),
              _buildStatDivider(context),
              _buildStatItem('5', 'شهادات', AppColors.accentOrange),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatDivider(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Container(
      width: 1.5,
      height: 40,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            glass.statDividerStart,
            glass.statDividerMiddle,
            glass.statDividerStart,
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String value, String label, Color color) {
    return Column(
      children: [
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

  Widget _buildSearchBar(BuildContext context) {
    final glass = GlassTheme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SearchScreen()),
          );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          decoration: BoxDecoration(
            color: glass.cardColorStrong,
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
            textDirection: TextDirection.rtl,
            children: [
              Icon(Icons.search_rounded, color: AppColors.primaryBlueLight, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  AppStrings.searchCourses,
                  style: AppTextStyles.bodyLarge.copyWith(
                    color: glass.textHint,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoriesSection(BuildContext context, HomeLoaded state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppStrings.browseCategories, style: AppTextStyles.heading3.copyWith(color: GlassTheme.of(context).textPrimary)),
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CategoriesScreen()),
                  );
                },
                child: Text(
                  AppStrings.viewAll,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: GlassTheme.of(context).primaryBlue,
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

  Widget _buildMyCoursesSection(BuildContext context) {
    return BlocBuilder<MyCoursesCubit, MyCoursesState>(
      builder: (context, state) {
        if (state is MyCoursesLoading) {
          return const Padding(
            padding: EdgeInsets.all(32.0),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state is MyCoursesLoaded) {
          final courses = state.enrolledCourses;
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('دوراتي', style: AppTextStyles.heading3.copyWith(color: GlassTheme.of(context).textPrimary)),
                    TextButton(
                      onPressed: () {
                        context.findAncestorStateOfType<HomeScreenState>()?.setIndex(2);
                      },
                      child: Text(
                        AppStrings.viewAll,
                        style: AppTextStyles.bodyMedium.copyWith(
                          color: GlassTheme.of(context).primaryBlue,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (courses.isEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: GlassTheme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: GlassTheme.of(context).borderColor, width: 1.5),
                  ),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.school_outlined,
                          size: 48,
                          color: GlassTheme.of(context).emptyStateIcon,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'أنت لم تنضم لأي دورة بعد.\nابدأ بتصفح الأقسام والانضمام!',
                          style: AppTextStyles.bodyMedium.copyWith(
                            color: GlassTheme.of(context).emptyStateText,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                )
              else
                SizedBox(
                  height: 330,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: courses.length,
                    reverse: true,
                    itemBuilder: (context, index) {
                      final course = courses[index];
                      return Padding(
                        padding: EdgeInsets.only(
                          left: index == courses.length - 1 ? 0 : 16,
                        ),
                        child: SizedBox(
                          width: 280,
                          child: EnrolledCourseCard(
                            course: course,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => CourseDetailsScreen(
                                    courseId: course.id,
                                    enrolledCourse: course,
                                  ),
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

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildNotificationBadge(BuildContext context) {
    return BlocBuilder<UnreadNotificationsCubit, int>(
      builder: (context, unreadCount) {
        return Stack(
          clipBehavior: Clip.none,
          children: [
            IconButton(
              icon: const Icon(Icons.notifications_outlined),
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
                right: 4,
                top: 4,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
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
}
