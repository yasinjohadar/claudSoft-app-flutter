import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/courses/presentation/cubit/courses_state.dart';

class CoursesCubit extends Cubit<CoursesState> {
  final CoursesRepository _coursesRepository;

  CoursesCubit(this._coursesRepository) : super(CoursesInitial());

  Future<void> loadCourses({String? categoryId}) async {
    emit(CoursesLoading());

    final result = await _coursesRepository.getCourses(categoryId: categoryId);

    result.when(
      success: (courses) => emit(CoursesLoaded(courses)),
      error: (message) => emit(CoursesError(message)),
    );
  }
}
