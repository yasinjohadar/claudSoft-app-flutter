import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_strings.dart';
import 'package:claudsoft_app/features/categories/presentation/cubit/categories_cubit.dart';
import 'package:claudsoft_app/features/categories/presentation/cubit/categories_state.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/courses_screen.dart';
import 'package:claudsoft_app/shared/widgets/common_scaffold.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';

/// Categories screen displaying all course categories
class CategoriesScreen extends StatelessWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CategoriesCubit(context.read())..loadCategories(),
      child: CommonScaffold(
        title: AppStrings.categories,
        body: BlocBuilder<CategoriesCubit, CategoriesState>(
          builder: (context, state) {
            if (state is CategoriesLoading) {
              return const LoadingIndicator(message: AppStrings.loading);
            }

            if (state is CategoriesError) {
              return ErrorState(
                message: state.message,
                onRetry: () => context.read<CategoriesCubit>().loadCategories(),
              );
            }

            if (state is CategoriesLoaded) {
              return RefreshIndicator(
                onRefresh: () =>
                    context.read<CategoriesCubit>().loadCategories(),
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: state.categories.length,
                  reverse: true,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final category = state.categories[index];
                    return CategoryCard(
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
                    );
                  },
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
