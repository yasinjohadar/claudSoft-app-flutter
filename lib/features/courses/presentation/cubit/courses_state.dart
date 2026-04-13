import 'package:equatable/equatable.dart';
import 'package:claudsoft_app/shared/models/models.dart';

abstract class CoursesState extends Equatable {
  const CoursesState();

  @override
  List<Object?> get props => [];
}

class CoursesInitial extends CoursesState {}

class CoursesLoading extends CoursesState {}

class CoursesLoaded extends CoursesState {
  final List<CourseEntity> courses;

  const CoursesLoaded(this.courses);

  @override
  List<Object?> get props => [courses];
}

class CoursesError extends CoursesState {
  final String message;
  const CoursesError(this.message);

  @override
  List<Object?> get props => [message];
}
