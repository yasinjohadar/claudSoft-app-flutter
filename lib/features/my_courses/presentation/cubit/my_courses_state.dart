import 'package:equatable/equatable.dart';
import 'package:claudsoft_app/shared/models/models.dart';

abstract class MyCoursesState extends Equatable {
  const MyCoursesState();

  @override
  List<Object?> get props => [];
}

class MyCoursesInitial extends MyCoursesState {}

class MyCoursesLoading extends MyCoursesState {}

class MyCoursesLoaded extends MyCoursesState {
  final List<EnrolledCourseEntity> enrolledCourses;
  final List<EnrolledCourseEntity> completedCourses;

  const MyCoursesLoaded({
    required this.enrolledCourses,
    required this.completedCourses,
  });

  @override
  List<Object?> get props => [enrolledCourses, completedCourses];
}

class MyCoursesError extends MyCoursesState {
  final String message;
  const MyCoursesError(this.message);

  @override
  List<Object?> get props => [message];
}
