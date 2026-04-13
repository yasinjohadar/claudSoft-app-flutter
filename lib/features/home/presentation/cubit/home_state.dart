import 'package:equatable/equatable.dart';
import 'package:claudsoft_app/shared/models/models.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<CategoryEntity> categories;
  final List<CourseEntity> featuredCourses;

  const HomeLoaded({required this.categories, required this.featuredCourses});

  @override
  List<Object?> get props => [categories, featuredCourses];
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
