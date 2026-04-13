import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/search/presentation/cubit/search_state.dart';

class SearchCubit extends Cubit<SearchState> {
  final CoursesRepository _coursesRepository;
  final CategoriesRepository _categoriesRepository;

  SearchCubit({
    required CoursesRepository coursesRepository,
    required CategoriesRepository categoriesRepository,
  }) : _coursesRepository = coursesRepository,
       _categoriesRepository = categoriesRepository,
       super(SearchInitial());

  Future<void> search(String query) async {
    if (query.trim().isEmpty) {
      emit(SearchInitial());
      return;
    }

    emit(SearchLoading());

    try {
      final coursesResult = await _coursesRepository.getCourses();
      final categoriesResult = await _categoriesRepository.getCategories();

      if (coursesResult.isSuccess && categoriesResult.isSuccess) {
        final filteredCourses = coursesResult.data!
            .where(
              (course) =>
                  course.title.toLowerCase().contains(query.toLowerCase()) ||
                  course.description.toLowerCase().contains(
                    query.toLowerCase(),
                  ) ||
                  (course.categoryName?.toLowerCase().contains(
                        query.toLowerCase(),
                      ) ??
                      false) ||
                  (course.instructorName?.toLowerCase().contains(
                        query.toLowerCase(),
                      ) ??
                      false),
            )
            .toList();

        final filteredCategories = categoriesResult.data!
            .where(
              (category) =>
                  category.name.toLowerCase().contains(query.toLowerCase()) ||
                  (category.description?.toLowerCase().contains(
                        query.toLowerCase(),
                      ) ??
                      false),
            )
            .toList();

        emit(
          SearchResults(
            courses: filteredCourses,
            categories: filteredCategories,
            query: query,
          ),
        );
      } else {
        emit(SearchError(coursesResult.error ?? 'حدث خطأ'));
      }
    } catch (e) {
      emit(SearchError('حدث خطأ أثناء البحث'));
    }
  }

  void clearSearch() {
    emit(SearchInitial());
  }
}
