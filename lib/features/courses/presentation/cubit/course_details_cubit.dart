import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/courses/presentation/cubit/course_details_state.dart';
import 'package:claudsoft_app/features/courses/data/models/section_model.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_model.dart';
import 'package:claudsoft_app/shared/models/models.dart';

class CourseDetailsCubit extends Cubit<CourseDetailsState> {
  final CoursesRepository _coursesRepository;

  CourseDetailsCubit(this._coursesRepository) : super(CourseDetailsInitial());

  Future<void> loadCourseDetails(String courseId) async {
    emit(CourseDetailsLoading());

    final courseResult = await _coursesRepository.getCourseById(courseId);

    courseResult.when(
      success: (course) {
        final sections = _getMockSections(courseId);
        final quizzes = _getMockQuizzes(courseId);

        emit(
          CourseDetailsLoaded(
            course: course,
            sections: sections,
            relatedCourses: [],
            quizzes: quizzes,
          ),
        );
        if (course.isEnrolled) {
          _fetchProgress(course.id);
        }
      },
      error: (message) => emit(CourseDetailsError(message)),
    );
  }

  /// Load course details from enrolled course data (no API call needed)
  void loadEnrolledCourseDetails(EnrolledCourseEntity enrolledCourse) {
    // Convert EnrolledCourseEntity to CourseEntity for compatibility
    final course = CourseEntity(
      id: enrolledCourse.id,
      title: enrolledCourse.title,
      description: enrolledCourse.description ?? '',
      imageUrl: enrolledCourse.imageUrl,
      categoryId: '',
      categoryName: null,
      instructorName: null,
      rating: null,
      studentsCount: null,
      lessonsCount: _countLessons(enrolledCourse),
      price: enrolledCourse.isFree ? 0 : null,
      isFree: enrolledCourse.isFree,
      isEnrolled: true,
    );

    // Convert EnrolledSectionEntity to SectionEntity
    final sections = enrolledCourse.sections.map((enrolledSection) {
      final lessons = enrolledSection.lessons.map((enrolledLesson) {
        final durationStr = enrolledLesson.estimatedDuration != null
            ? '${enrolledLesson.estimatedDuration} دقيقة'
            : '';
        final moduleType = enrolledLesson.moduleType.toLowerCase();
        final qc = enrolledLesson.content;

        // Map content based on module type
        String? webUrl;
        String? htmlContent;

        if (moduleType == 'lesson') {
          // "lesson" type = HTML content in content.content
          htmlContent = qc?.content;
        } else if (moduleType == 'resource') {
          // "resource" type = external URL in content.resourceUrl
          webUrl = qc?.resourceUrl;
        } else if (moduleType == 'video') {
          // Video is handled by videoUrl
        }

        final isQuiz = moduleType == 'quiz';

        return LessonItemEntity(
          id: enrolledLesson.id,
          title: enrolledLesson.title,
          description: enrolledLesson.description,
          duration: durationStr,
          isLocked: false, // All lessons accessible for enrolled courses
          isCompleted: enrolledLesson.isCompleted,
          type: _getLessonType(enrolledLesson.moduleType),
          videoUrl: qc?.videoUrl ?? qc?.videoPath,
          webUrl: webUrl,
          htmlContent: htmlContent,
          quizId: isQuiz ? qc?.quizId : null,
          quizIsAvailable: isQuiz ? qc?.quizIsAvailable ?? true : true,
          quizRequiresPassword: isQuiz ? qc?.quizRequiresPassword ?? false : false,
          quizCanAttempt: isQuiz ? qc?.quizCanAttempt ?? true : true,
          currentQuizAttemptId: isQuiz ? qc?.currentAttemptId : null,
          quizRemainingAttempts: isQuiz ? qc?.remainingAttempts : null,
          quizQuestionCount: isQuiz ? qc?.questionCount : null,
        );
      }).toList();

      return SectionEntity(
        id: enrolledSection.id,
        title: enrolledSection.title,
        lessons: lessons,
      );
    }).toList();

    emit(
      CourseDetailsLoaded(
        course: course,
        sections: sections,
        relatedCourses: [],
        quizzes: [], // Quizzes not included in enrolled course data
      ),
    );
    _fetchProgress(enrolledCourse.id);
  }

  Future<void> _fetchProgress(String courseId) async {
    final r = await _coursesRepository.getCourseProgress(courseId);
    final cur = state;
    if (cur is! CourseDetailsLoaded) return;
    if (cur.course.id != courseId) return;
    r.when(
      success: (stats) {
        if (state is CourseDetailsLoaded &&
            (state as CourseDetailsLoaded).course.id == courseId) {
          emit((state as CourseDetailsLoaded).copyWith(progressStats: stats));
        }
      },
      error: (_) {},
    );
  }

  Future<void> refreshAfterEnrollmentChange(String courseId) async {
    final enrolled = await _coursesRepository.getEnrolledCourses();
    enrolled.when(
      success: (list) {
        try {
          final match = list.firstWhere((c) => c.id == courseId);
          loadEnrolledCourseDetails(match);
        } catch (_) {
          loadCourseDetails(courseId);
        }
      },
      error: (_) => loadCourseDetails(courseId),
    );
  }

  int _countLessons(EnrolledCourseEntity course) {
    int count = 0;
    for (final section in course.sections) {
      count += section.lessons.length;
    }
    return count;
  }

  LessonType _getLessonType(String moduleType) {
    switch (moduleType.toLowerCase()) {
      case 'video':
        return LessonType.video;
      case 'lesson':      // HTML content
      case 'web':
      case 'article':
      case 'resource':
        return LessonType.web;
      case 'quiz':
        return LessonType.quiz;
      default:
        return LessonType.video;
    }
  }

  void toggleSection(String sectionId) {
    final currentState = state;
    if (currentState is CourseDetailsLoaded) {
      final updatedSections = currentState.sections.map((section) {
        if (section.id == sectionId) {
          return section.copyWith(isExpanded: !section.isExpanded);
        }
        return section;
      }).toList();

      emit(CourseDetailsLoaded(
        course: currentState.course,
        sections: updatedSections,
        relatedCourses: currentState.relatedCourses,
        quizzes: currentState.quizzes,
        progressStats: currentState.progressStats,
      ));
    }
  }

  List<SectionEntity> _getMockSections(String courseId) {
    final sectionsData = {
      '1': [
        SectionEntity(
          id: 'section_1_1',
          title: 'المقدمة',
          lessons: [
            const LessonItemEntity(
              id: '1',
              title: 'مقدمة في Flutter',
              duration: '10:00',
              isLocked: false,
              type: LessonType.video,
              videoUrl: 'https://flutter.dev',
            ),
            const LessonItemEntity(
              id: '2',
              title: 'تثبيت بيئة التطوير',
              duration: '15:30',
              isLocked: false,
              type: LessonType.web,
              webUrl: 'https://docs.flutter.dev',
            ),
          ],
        ),
        SectionEntity(
          id: 'section_1_2',
          title: 'الأساسيات',
          lessons: [
            const LessonItemEntity(
              id: '3',
              title: 'فهم Widgets',
              duration: '25:00',
              isLocked: true,
              type: LessonType.video,
              videoUrl: 'https://flutter.dev',
            ),
            const LessonItemEntity(
              id: '4',
              title: 'التنقل بين الصفحات',
              duration: '18:00',
              isLocked: false,
              type: LessonType.web,
              webUrl: 'https://flutter.dev',
            ),
            const LessonItemEntity(
              id: '5',
              title: 'إدارة الحالة',
              duration: '30:00',
              isLocked: true,
              type: LessonType.video,
              videoUrl: 'https://flutter.dev',
            ),
          ],
        ),
      ],
      '3': [
        SectionEntity(
          id: 'section_3_1',
          title: 'البداية',
          lessons: [
            const LessonItemEntity(
              id: '1',
              title: 'مقدمة في Python',
              duration: '12:00',
              isLocked: false,
              type: LessonType.video,
              videoUrl: 'https://python.org',
            ),
            const LessonItemEntity(
              id: '2',
              title: 'المتغيرات والأنواع',
              duration: '18:00',
              isLocked: false,
              type: LessonType.web,
              webUrl: 'https://python.org',
            ),
          ],
        ),
      ],
    };

    return sectionsData[courseId] ?? _getDefaultSections();
  }

  List<SectionEntity> _getDefaultSections() {
    return [
      SectionEntity(
        id: 'section_default_1',
        title: 'المقدمة',
        lessons: [
          const LessonItemEntity(
            id: '1',
            title: 'مقدمة في الدورة',
            duration: '10:00',
            isLocked: false,
            type: LessonType.video,
            videoUrl: 'https://flutter.dev',
          ),
        ],
      ),
    ];
  }

  List<QuizEntity> _getMockQuizzes(String courseId) {
    return [
      QuizEntity(
        id: 'quiz_1',
        title: 'اختبار المعرفة',
        questions: [
          const QuestionEntity(
            id: 'q1',
            questionText: 'هل فهمت المحتوى؟',
            type: QuestionType.trueFalse,
            options: [],
            correctAnswer: true,
          ),
        ],
      ),
    ];
  }
}
