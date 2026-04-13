import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/exams/data/models/exam_models.dart';
import 'package:claudsoft_app/features/exams/data/mock/mock_exams.dart';
import 'package:claudsoft_app/features/exams/presentation/cubit/exams_state.dart';

class ExamsCubit extends Cubit<ExamsState> {
  final CoursesRepository? repository;

  ExamsCubit({this.repository}) : super(ExamsInitial());

  Future<void> loadExams({bool forceRefresh = false}) async {
    emit(ExamsLoading());

    // If no repository, fall back to mock data
    if (repository == null) {
      _loadFromMock();
      return;
    }

    try {
      final result = await repository!.getMyQuizAttempts(perPage: 100);
      result.when(
        success: (data) {
          final allExams = data.items
              .map((a) => ExamResultEntity.fromAttemptSummary(a))
              .toList();

          final passedExams = allExams.where((e) => e.isPassed).toList();
          final failedExams = allExams.where((e) => !e.isPassed).toList();

          emit(ExamsLoaded(
            allExams: allExams,
            passedExams: passedExams,
            failedExams: failedExams,
          ));
        },
        error: (message) {
          // Fall back to mock on error
          _loadFromMock();
        },
      );
    } catch (e) {
      _loadFromMock();
    }
  }

  void _loadFromMock() {
    try {
      final allExams = MockExamsData.examResults;
      final passedExams = MockExamsData.passedExams;
      final failedExams = MockExamsData.failedExams;

      emit(ExamsLoaded(
        allExams: allExams,
        passedExams: passedExams,
        failedExams: failedExams,
      ));
    } catch (e) {
      emit(const ExamsError('حدث خطأ أثناء تحميل الاختبارات'));
    }
  }

  ExamResultEntity? getExamById(String id) {
    return MockExamsData.getExamById(id);
  }
}

class ProgressCubit extends Cubit<ExamsState> {
  ProgressCubit() : super(ExamsInitial());

  void loadProgress() {
    emit(ProgressLoading());

    try {
      final coursesProgress = MockExamsData.courseProgress;
      final totalCompleted = MockExamsData.totalCompletedCourses;
      final averageProgress = MockExamsData.averageProgress;

      emit(ProgressLoaded(
        coursesProgress: coursesProgress,
        totalCompletedCourses: totalCompleted,
        averageProgress: averageProgress,
      ));
    } catch (e) {
      emit(const ProgressError('حدث خطأ أثناء تحميل التقدم'));
    }
  }

  CourseProgressEntity? getProgressByCourseId(String courseId) {
    return MockExamsData.getProgressByCourseId(courseId);
  }
}