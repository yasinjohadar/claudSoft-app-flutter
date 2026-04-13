import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_strings.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/course_details_screen.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/courses_screen.dart';
import 'package:claudsoft_app/features/search/presentation/cubit/search_cubit.dart';
import 'package:claudsoft_app/features/search/presentation/cubit/search_state.dart';
import 'package:claudsoft_app/shared/widgets/category_card.dart';
import 'package:claudsoft_app/shared/widgets/course_card.dart';
import 'package:claudsoft_app/shared/widgets/state_widgets.dart';

/// Search screen with real-time filtering
class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SearchCubit(
        coursesRepository: context.read(),
        categoriesRepository: context.read(),
      ),
      child: const _SearchBody(),
    );
  }
}

class _SearchBody extends StatefulWidget {
  const _SearchBody();

  @override
  State<_SearchBody> createState() => _SearchBodyState();
}

class _SearchBodyState extends State<_SearchBody> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    context.read<SearchCubit>().search(query);
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final screenSize = MediaQuery.of(context).size;

    final glass = GlassTheme.of(context);

    return Container(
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
          // Animated / Blurred Background Orbs for Glassmorphism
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
              width: screenSize.width * 0.7,
              height: screenSize.width * 0.7,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: glass.orbOrange,
              ),
            ),
          ),
          Positioned.fill(
            child: BackdropFilter(
              filter: ui.ImageFilter.blur(sigmaX: 40.0, sigmaY: 40.0),
              child: Container(color: glass.backdropOverlay),
            ),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: AppBar(
              backgroundColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: 0,
              iconTheme: IconThemeData(color: glass.textPrimary),
              title: Text('البحث', style: TextStyle(color: glass.textPrimary, fontWeight: FontWeight.bold)),
            ),
      body: Column(
        children: [
          Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Container(
              decoration: BoxDecoration(
                color: glass.cardColor,
                borderRadius: BorderRadius.circular(15),
                border: Border.all(
                  color: glass.borderColor,
                ),
                boxShadow: [
                  BoxShadow(
                    color: glass.shadowColor,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                autofocus: true,
                textAlign: TextAlign.right,
                textDirection: TextDirection.rtl,
                style: TextStyle(color: colorScheme.onSurface),
                decoration: InputDecoration(
                  hintText: AppStrings.searchCourses,
                  prefixIcon: Icon(Icons.search, color: colorScheme.onSurfaceVariant),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.clear, color: colorScheme.onSurfaceVariant),
                    onPressed: () {
                      _searchController.clear();
                      context.read<SearchCubit>().clearSearch();
                      setState(() {});
                    },
                  ),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                onChanged: _onSearchChanged,
              ),
            ),
          ),
          Expanded(
            child: BlocBuilder<SearchCubit, SearchState>(
        builder: (context, state) {
          if (state is SearchInitial) {
            return const EmptyState(
              message: 'ابحث عن دورة أو قسم...',
              icon: Icons.search,
            );
          }

          if (state is SearchLoading) {
            return const LoadingIndicator(message: AppStrings.loading);
          }

          if (state is SearchError) {
            return ErrorState(
              message: state.message,
              onRetry: () =>
                  context.read<SearchCubit>().search(_searchController.text),
            );
          }

          if (state is SearchResults) {
            if (state.courses.isEmpty && state.categories.isEmpty) {
              return EmptyState(
                message: 'لا توجد نتائج لـ "${state.query}"',
                icon: Icons.search_off,
              );
            }

            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Categories results
                if (state.categories.isNotEmpty) ...[
                  Text(
                    'الأقسام (${state.categories.length})',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 12),
                  ...state.categories.map(
                    (category) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: CategoryCard(
                        category: category,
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
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
                // Courses results
                if (state.courses.isNotEmpty) ...[
                  Text(
                    'الدورات (${state.courses.length})',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: colorScheme.onSurface,
                    ),
                    textAlign: TextAlign.right,
                  ),
                  const SizedBox(height: 12),
                  ...state.courses.map(
                    (course) => Padding(
                      padding: const EdgeInsets.only(bottom: 16),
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
                  ),
                ],
              ],
            );
          }

          return const SizedBox.shrink();
        },
      ),
          ),
        ], // Closes Column children
      ), // Closes Column
    ), // Closes Scaffold
        ], // Closes Stack children
      ), // Closes Stack
    ); // Closes Container
  }
}
