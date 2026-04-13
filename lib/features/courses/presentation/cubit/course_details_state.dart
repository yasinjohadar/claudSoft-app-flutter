import 'package:equatable/equatable.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/shared/models/models.dart';
import 'package:claudsoft_app/features/courses/data/models/section_model.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_model.dart';

abstract class CourseDetailsState extends Equatable {
  const CourseDetailsState();

  @override
  List<Object?> get props => [];
}

class CourseDetailsInitial extends CourseDetailsState {}

class CourseDetailsLoading extends CourseDetailsState {}

class CourseDetailsLoaded extends CourseDetailsState {
  final CourseEntity course;
  final List<SectionEntity> sections;
  final List<CourseEntity> relatedCourses;
  final List<QuizEntity> quizzes;
  final CourseProgressApiStats? progressStats;

  const CourseDetailsLoaded({
    required this.course,
    required this.sections,
    required this.relatedCourses,
    this.quizzes = const [],
    this.progressStats,
  });

  CourseDetailsLoaded copyWith({
    CourseEntity? course,
    List<SectionEntity>? sections,
    List<CourseEntity>? relatedCourses,
    List<QuizEntity>? quizzes,
    CourseProgressApiStats? progressStats,
  }) {
    return CourseDetailsLoaded(
      course: course ?? this.course,
      sections: sections ?? this.sections,
      relatedCourses: relatedCourses ?? this.relatedCourses,
      quizzes: quizzes ?? this.quizzes,
      progressStats: progressStats ?? this.progressStats,
    );
  }

  @override
  List<Object?> get props =>
      [course, sections, relatedCourses, quizzes, progressStats];
}

class CourseDetailsError extends CourseDetailsState {
  final String message;
  const CourseDetailsError(this.message);

  @override
  List<Object?> get props => [message];
}

/// Legacy LessonEntity - kept for backwards compatibility
class LessonEntity extends Equatable {
  final String id;
  final String title;
  final String duration;
  final bool isFree;
  final bool isCompleted;

  const LessonEntity({
    required this.id,
    required this.title,
    required this.duration,
    this.isFree = false,
    this.isCompleted = false,
  });

  @override
  List<Object?> get props => [id, title, duration, isFree, isCompleted];
}
