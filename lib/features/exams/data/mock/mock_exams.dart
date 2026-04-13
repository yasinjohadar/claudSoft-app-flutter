import 'package:claudsoft_app/features/courses/data/models/quiz_model.dart';
import 'package:claudsoft_app/features/exams/data/models/exam_models.dart';

/// Mock data for exams and progress tracking
class MockExamsData {
  static final List<ExamResultEntity> examResults = [
    ExamResultEntity(
      id: 'EX-001',
      quizTitle: 'اختبار المقدمة',
      courseTitle: 'أساسيات Flutter للمبتدئين',
      courseId: '1',
      lessonTitle: 'مقدمة في Flutter',
      score: 8,
      total: 10,
      isPassed: true,
      date: DateTime(2026, 4, 5),
      timeTaken: const Duration(minutes: 12, seconds: 30),
      review: [
        const QuestionReviewEntity(
          questionText: 'هل Flutter إطار عمل لتطوير التطبيقات؟',
          type: QuestionType.trueFalse,
          userAnswer: true,
          correctAnswer: true,
          isCorrect: true,
        ),
        const QuestionReviewEntity(
          questionText: 'ما هي اللغة المستخدمة في Flutter؟',
          type: QuestionType.singleChoice,
          userAnswer: 1,
          correctAnswer: 1,
          isCorrect: true,
        ),
        const QuestionReviewEntity(
          questionText: 'أي من التالي هي ميزات Flutter؟',
          type: QuestionType.multipleChoice,
          userAnswer: ['3'],
          correctAnswer: ['3'],
          isCorrect: true,
        ),
        const QuestionReviewEntity(
          questionText: 'رتب الخطوات الأساسية لإنشاء تطبيق Flutter:',
          type: QuestionType.ordering,
          userAnswer: ['0', '1', '2', '3'],
          correctAnswer: ['0', '1', '2', '3'],
          isCorrect: true,
        ),
        const QuestionReviewEntity(
          questionText: 'ما الأمر المستخدم لإنشاء مشروع Flutter جديد؟',
          type: QuestionType.fillBlank,
          userAnswer: 'flutter create',
          correctAnswer: 'flutter create',
          isCorrect: true,
        ),
      ],
    ),
    ExamResultEntity(
      id: 'EX-002',
      quizTitle: 'اختبار الأساسيات',
      courseTitle: 'أساسيات Flutter للمبتدئين',
      courseId: '1',
      lessonTitle: 'فهم Widgets',
      score: 5,
      total: 10,
      isPassed: false,
      date: DateTime(2026, 4, 8),
      timeTaken: const Duration(minutes: 15, seconds: 45),
      review: [
        const QuestionReviewEntity(
          questionText: 'Widget في Flutter هو:',
          type: QuestionType.singleChoice,
          userAnswer: 0,
          correctAnswer: 1,
          isCorrect: false,
        ),
        const QuestionReviewEntity(
          questionText: 'هل يمكن استخدام CSS في Flutter؟',
          type: QuestionType.trueFalse,
          userAnswer: true,
          correctAnswer: false,
          isCorrect: false,
        ),
        const QuestionReviewEntity(
          questionText: 'ما هي اللغة المستخدمة في Flutter؟',
          type: QuestionType.singleChoice,
          userAnswer: 2,
          correctAnswer: 1,
          isCorrect: false,
        ),
      ],
    ),
    ExamResultEntity(
      id: 'EX-003',
      quizTitle: 'اختبار Python',
      courseTitle: 'مقدمة في Python للذكاء الاصطناعي',
      courseId: '3',
      lessonTitle: 'مقدمة في Python',
      score: 9,
      total: 10,
      isPassed: true,
      date: DateTime(2026, 4, 10),
      timeTaken: const Duration(minutes: 10, seconds: 20),
      review: [
        const QuestionReviewEntity(
          questionText: 'هل Python لغة برمجة؟',
          type: QuestionType.trueFalse,
          userAnswer: true,
          correctAnswer: true,
          isCorrect: true,
        ),
        const QuestionReviewEntity(
          questionText: 'ما هو استخدام Pandas؟',
          type: QuestionType.singleChoice,
          userAnswer: 2,
          correctAnswer: 2,
          isCorrect: true,
        ),
      ],
    ),
    ExamResultEntity(
      id: 'EX-004',
      quizTitle: 'اختبار React',
      courseTitle: 'تطوير واجهات الويب بـ React',
      courseId: '2',
      lessonTitle: 'مقدمة في React',
      score: 7,
      total: 10,
      isPassed: true,
      date: DateTime(2026, 4, 11),
      review: [
        const QuestionReviewEntity(
          questionText: 'هل React إطار عمل؟',
          type: QuestionType.trueFalse,
          userAnswer: true,
          correctAnswer: true,
          isCorrect: true,
        ),
      ],
    ),
  ];

  static final List<CourseProgressEntity> courseProgress = [
    CourseProgressEntity(
      courseId: '1',
      title: 'أساسيات Flutter للمبتدئين',
      description: 'تعلم بناء تطبيقات الموبايل باستخدام Flutter من الصفر',
      progress: 65.0,
      completedVideos: 2,
      totalVideos: 3,
      completedWeb: 1,
      totalWeb: 2,
      completedQuizzes: 1,
      totalQuizzes: 2,
      lessonProgress: const [
        LessonProgressEntity(
          lessonId: '1',
          title: 'مقدمة في Flutter',
          type: LessonProgressType.video,
          isCompleted: true,
          watchProgress: 100,
        ),
        LessonProgressEntity(
          lessonId: '2',
          title: 'تثبيت بيئة التطوير',
          type: LessonProgressType.web,
          isCompleted: true,
        ),
        LessonProgressEntity(
          lessonId: '3',
          title: 'فهم Widgets',
          type: LessonProgressType.video,
          isCompleted: true,
          watchProgress: 100,
        ),
        LessonProgressEntity(
          lessonId: '4',
          title: 'التنقل بين الصفحات',
          type: LessonProgressType.web,
          isCompleted: false,
          watchProgress: 45,
        ),
        LessonProgressEntity(
          lessonId: '5',
          title: 'إدارة الحالة',
          type: LessonProgressType.video,
          isCompleted: false,
          watchProgress: 0,
        ),
      ],
    ),
    CourseProgressEntity(
      courseId: '3',
      title: 'مقدمة في Python للذكاء الاصطناعي',
      description: 'تعلم أساسيات Python وتطبيقاتها في الذكاء الاصطناعي',
      progress: 40.0,
      completedVideos: 1,
      totalVideos: 2,
      completedWeb: 0,
      totalWeb: 2,
      completedQuizzes: 1,
      totalQuizzes: 2,
      lessonProgress: const [
        LessonProgressEntity(
          lessonId: '1',
          title: 'مقدمة في Python',
          type: LessonProgressType.video,
          isCompleted: true,
          watchProgress: 100,
        ),
        LessonProgressEntity(
          lessonId: '2',
          title: 'المتغيرات والأنواع',
          type: LessonProgressType.web,
          isCompleted: false,
          watchProgress: 0,
        ),
      ],
    ),
    CourseProgressEntity(
      courseId: '2',
      title: 'تطوير واجهات الويب بـ React',
      description: 'بناء واجهات مستخدم تفاعلية باستخدام React.js',
      progress: 100.0,
      completedVideos: 2,
      totalVideos: 2,
      completedWeb: 2,
      totalWeb: 2,
      completedQuizzes: 2,
      totalQuizzes: 2,
      lessonProgress: const [
        LessonProgressEntity(
          lessonId: '1',
          title: 'مقدمة في React',
          type: LessonProgressType.video,
          isCompleted: true,
          watchProgress: 100,
        ),
        LessonProgressEntity(
          lessonId: '2',
          title: 'JSX',
          type: LessonProgressType.web,
          isCompleted: true,
        ),
      ],
    ),
    CourseProgressEntity(
      courseId: '4',
      title: 'أساسيات الأمن السيبراني',
      description: 'تعلم حماية الأنظمة والشبكات من الاختراقات',
      progress: 0.0,
      completedVideos: 0,
      totalVideos: 3,
      completedWeb: 0,
      totalWeb: 2,
      completedQuizzes: 0,
      totalQuizzes: 1,
      lessonProgress: const [],
    ),
    CourseProgressEntity(
      courseId: '5',
      title: 'AWS للمبتدئين',
      description: 'تعلم خدمات Amazon Web Services الأساسية',
      progress: 25.0,
      completedVideos: 1,
      totalVideos: 3,
      completedWeb: 0,
      totalWeb: 2,
      completedQuizzes: 0,
      totalQuizzes: 1,
      lessonProgress: const [
        LessonProgressEntity(
          lessonId: '1',
          title: 'مقدمة في AWS',
          type: LessonProgressType.video,
          isCompleted: true,
          watchProgress: 100,
        ),
      ],
    ),
  ];

  static List<ExamResultEntity> get passedExams =>
      examResults.where((e) => e.isPassed).toList();

  static List<ExamResultEntity> get failedExams =>
      examResults.where((e) => !e.isPassed).toList();

  static ExamResultEntity? getExamById(String id) {
    try {
      return examResults.firstWhere((e) => e.id == id);
    } catch (_) {
      return null;
    }
  }

  static CourseProgressEntity? getProgressByCourseId(String courseId) {
    try {
      return courseProgress.firstWhere((c) => c.courseId == courseId);
    } catch (_) {
      return null;
    }
  }

  static int get totalCompletedCourses =>
      courseProgress.where((c) => c.progress >= 100).length;

  static double get averageProgress {
    if (courseProgress.isEmpty) return 0;
    return courseProgress.map((c) => c.progress).reduce((a, b) => a + b) /
        courseProgress.length;
  }
}
