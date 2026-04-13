import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/my_courses/presentation/cubit/my_courses_state.dart';

class MyCoursesCubit extends Cubit<MyCoursesState> {
  final CoursesRepository _coursesRepository;

  MyCoursesCubit(this._coursesRepository) : super(MyCoursesInitial());

  Future<void> loadMyCourses() async {
    emit(MyCoursesLoading());

    final result = await _coursesRepository.getEnrolledCourses();

    result.when(
      success: (enrolledCourses) {
        // Separate active and completed courses based on enrollment status
        final activeCourses = enrolledCourses
            .where((c) => c.enrollmentStatus == 'active')
            .toList();
        final completedCourses = enrolledCourses
            .where((c) => c.enrollmentStatus == 'completed')
            .toList();

        emit(MyCoursesLoaded(
          enrolledCourses: activeCourses,
          completedCourses: completedCourses,
        ));
      },
      error: (message) => emit(MyCoursesError(message)),
    );
  }
}
