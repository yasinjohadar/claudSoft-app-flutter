import 'package:equatable/equatable.dart';
import 'package:claudsoft_app/shared/models/models.dart';

abstract class SearchState extends Equatable {
  const SearchState();

  @override
  List<Object?> get props => [];
}

class SearchInitial extends SearchState {}

class SearchLoading extends SearchState {}

class SearchResults extends SearchState {
  final List<CourseEntity> courses;
  final List<CategoryEntity> categories;
  final String query;

  const SearchResults({
    required this.courses,
    required this.categories,
    required this.query,
  });

  @override
  List<Object?> get props => [courses, categories, query];
}

class SearchError extends SearchState {
  final String message;
  const SearchError(this.message);

  @override
  List<Object?> get props => [message];
}
