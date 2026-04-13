import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_strings.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/features/courses/presentation/cubit/courses_cubit.dart';
import 'package:claudsoft_app/features/courses/presentation/cubit/courses_state.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/course_details_screen.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';

/// Courses screen displaying courses by category or all courses
class CoursesScreen extends StatelessWidget {
  final String? categoryId;
  final String? categoryName;

  const CoursesScreen({super.key, this.categoryId, this.categoryName});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          CoursesCubit(context.read())..loadCourses(categoryId: categoryId),
      child: CommonScaffold(
        title: categoryName ?? AppStrings.courses,
        showBackButton: true,
        body: BlocBuilder<CoursesCubit, CoursesState>(
          builder: (context, state) {
            if (state is CoursesLoading) {
              return const LoadingIndicator(message: AppStrings.loading);
            }

            if (state is CoursesError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context.read<CoursesCubit>().loadCourses(
                  categoryId: categoryId,
                ),
              );
            }

            if (state is CoursesLoaded) {
              if (state.courses.isEmpty) {
                return const EmptyState(
                  message: 'لا توجد دورات في هذا القسم',
                  icon: Icons.school_outlined,
                );
              }

              return RefreshIndicator(
                onRefresh: () => context.read<CoursesCubit>().loadCourses(
                  categoryId: categoryId,
                ),
                child: CustomScrollView(
                  slivers: [
                    // Category header
                    if (categoryName != null)
                      SliverToBoxAdapter(
                        child: Builder(
                          builder: (context) {
                            final glass = GlassTheme.of(context);
                            return Padding(
                              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                              child: Container(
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
                                child: Row(
                                  children: [
                                    Container(
                                      width: 65,
                                      height: 65,
                                      padding: const EdgeInsets.all(12),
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
                                        Icons.category_rounded,
                                        color: AppColors.primaryBlueLight,
                                        size: 32,
                                      ),
                                    ),
                                    const SizedBox(width: 20),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            categoryName!,
                                            style: AppTextStyles.heading2.copyWith(
                                              color: glass.textPrimary,
                                              fontWeight: FontWeight.w900,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                            decoration: BoxDecoration(
                                              color: glass.capsuleColor(AppColors.primaryBlue),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              '${state.courses.length} دورة تدريبية',
                                              style: AppTextStyles.labelMedium.copyWith(
                                                color: AppColors.primaryBlueLight,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    // Courses grid
                    SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      sliver: SliverGrid(
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 1,
                              childAspectRatio: 1.1,
                              crossAxisSpacing: 16,
                              mainAxisSpacing: 16,
                            ),
                        delegate: SliverChildBuilderDelegate((context, index) {
                          final course = state.courses[index];
                          return CourseCard(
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
                          );
                        }, childCount: state.courses.length),
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 24)),
                  ],
                ),
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
