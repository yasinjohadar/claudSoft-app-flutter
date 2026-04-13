import 'package:equatable/equatable.dart';
import 'package:claudsoft_app/features/exams/data/models/exam_models.dart';

abstract class ExamsState extends Equatable {
  const ExamsState();

  @override
  List<Object?> get props => [];
}

class ExamsInitial extends ExamsState {}

class ExamsLoading extends ExamsState {}

class ExamsLoaded extends ExamsState {
  final List<ExamResultEntity> allExams;
  final List<ExamResultEntity> passedExams;
  final List<ExamResultEntity> failedExams;
  final CourseProgressEntity? selectedProgress;

  const ExamsLoaded({
    required this.allExams,
    required this.passedExams,
    required this.failedExams,
    this.selectedProgress,
  });

  @override
  List<Object?> get props => [allExams, passedExams, failedExams, selectedProgress];

  ExamsLoaded copyWith({
    List<ExamResultEntity>? allExams,
    List<ExamResultEntity>? passedExams,
    List<ExamResultEntity>? failedExams,
    CourseProgressEntity? selectedProgress,
  }) {
    return ExamsLoaded(
      allExams: allExams ?? this.allExams,
      passedExams: passedExams ?? this.passedExams,
      failedExams: failedExams ?? this.failedExams,
      selectedProgress: selectedProgress ?? this.selectedProgress,
    );
  }
}

class ExamsError extends ExamsState {
  final String message;
  const ExamsError(this.message);

  @override
  List<Object?> get props => [message];
}

class ProgressLoading extends ExamsState {}

class ProgressLoaded extends ExamsState {
  final List<CourseProgressEntity> coursesProgress;
  final int totalCompletedCourses;
  final double averageProgress;

  const ProgressLoaded({
    required this.coursesProgress,
    required this.totalCompletedCourses,
    required this.averageProgress,
  });

  @override
  List<Object?> get props => [coursesProgress, totalCompletedCourses, averageProgress];
}

class ProgressError extends ExamsState {
  final String message;
  const ProgressError(this.message);

  @override
  List<Object?> get props => [message];
}
