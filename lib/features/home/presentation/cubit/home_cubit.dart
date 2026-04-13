import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/home/presentation/cubit/home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final CategoriesRepository _categoriesRepository;
  final CoursesRepository _coursesRepository;

  HomeCubit({
    required CategoriesRepository categoriesRepository,
    required CoursesRepository coursesRepository,
  }) : _categoriesRepository = categoriesRepository,
       _coursesRepository = coursesRepository,
       super(HomeInitial());

  Future<void> loadHomeData() async {
    if (isClosed) return;

    emit(HomeLoading());

    try {
      final categoriesResult = await _categoriesRepository.getCategories();
      if (isClosed) return;

      final featuredResult = await _coursesRepository.getFeaturedCourses();
      if (isClosed) return;

      if (categoriesResult.isSuccess && featuredResult.isSuccess) {
        emit(
          HomeLoaded(
            categories: categoriesResult.data!,
            featuredCourses: featuredResult.data!,
          ),
        );
      } else {
        final errorMsg =
            categoriesResult.error ?? featuredResult.error ?? 'حدث خطأ';
        emit(HomeError(errorMsg));
      }
    } catch (e) {
      if (!isClosed) {
        emit(HomeError('حدث خطأ أثناء تحميل البيانات'));
      }
    }
  }
}
