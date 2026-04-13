import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_constants.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';
import 'package:claudsoft_app/core/network/api_client.dart';
import 'package:claudsoft_app/core/utils/webview_auth_uri.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:claudsoft_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:claudsoft_app/features/auth/presentation/screens/login_screen.dart';
import 'package:claudsoft_app/features/courses/data/models/quiz_model.dart';
import 'package:claudsoft_app/features/courses/presentation/cubit/course_details_cubit.dart';
import 'package:claudsoft_app/features/courses/presentation/cubit/course_details_state.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/video_player_screen.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/web_view_screen.dart';
import 'package:claudsoft_app/features/courses/presentation/screens/quiz_screen.dart';
import 'package:claudsoft_app/features/courses/presentation/utils/enrolled_quiz_launcher.dart';
import 'package:claudsoft_app/features/courses/presentation/widgets/section_widget.dart';
import 'package:claudsoft_app/features/courses/presentation/widgets/quiz_list_widget.dart';
import 'package:claudsoft_app/shared/models/models.dart';
import 'package:claudsoft_app/shared/screens/simple_webview_screen.dart';
import 'package:claudsoft_app/shared/widgets/widgets.dart';

/// Course details screen showing full course information and lessons
class CourseDetailsScreen extends StatelessWidget {
  final String courseId;
  final EnrolledCourseEntity? enrolledCourse;

  const CourseDetailsScreen({
    super.key,
    required this.courseId,
    this.enrolledCourse,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = CourseDetailsCubit(context.read());
        if (enrolledCourse != null) {
          cubit.loadEnrolledCourseDetails(enrolledCourse!);
        } else {
          cubit.loadCourseDetails(courseId);
        }
        return cubit;
      },
      child: BlocBuilder<CourseDetailsCubit, CourseDetailsState>(
        builder: (context, state) {
          if (state is CourseDetailsLoading) {
            return const Scaffold(
              body: LoadingIndicator(message: 'جاري تحميل تفاصيل الدورة...'),
            );
          }

          if (state is CourseDetailsError) {
            return Scaffold(
              appBar: AppBar(),
              body: ErrorState(
                message: state.message,
                onRetry: () {
                  final cubit = context.read<CourseDetailsCubit>();
                  if (enrolledCourse != null) {
                    cubit.loadEnrolledCourseDetails(enrolledCourse!);
                  } else {
                    cubit.loadCourseDetails(courseId);
                  }
                },
              ),
            );
          }

          if (state is CourseDetailsLoaded) {
            final screenSize = MediaQuery.of(context).size;
            final glass = GlassTheme.of(context);
            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: glass.scaffoldGradient,
                  stops: glass.scaffoldGradientStops,
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -screenSize.height * 0.1,
                    right: -screenSize.width * 0.1,
                    child: Container(
                      width: screenSize.width * 0.6,
                      height: screenSize.width * 0.6,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: glass.orbBlue,
                      ),
                    ),
                  ),
                  Positioned(
                    top: screenSize.height * 0.3,
                    left: -screenSize.width * 0.2,
                    child: Container(
                      width: screenSize.width * 0.7,
                      height: screenSize.width * 0.7,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: glass.orbOrange,
                      ),
                    ),
                  ),
                  Positioned.fill(
                    child: BackdropFilter(
                      filter: ui.ImageFilter.blur(sigmaX: 40.0, sigmaY: 40.0),
                      child: Container(color: glass.backdropOverlay),
                    ),
                  ),
                  Scaffold(
                    backgroundColor: Colors.transparent,
                    extendBody: true,
                    body: _CourseDetailsBody(state: state),
                    bottomNavigationBar: _CourseEnrollmentBar(
                      courseId: courseId,
                      enrolledCourse: enrolledCourse,
                      loaded: state,
                    ),
                  ),
                ],
              ),
            );
          }

          return const Scaffold(body: SizedBox.shrink());
        },
      ),
    );
  }
}

class _CourseDetailsBody extends StatelessWidget {
  final CourseDetailsLoaded state;

  const _CourseDetailsBody({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final course = state.course;

    return CustomScrollView(
      slivers: [
        // Course Image Header
        SliverAppBar(
          expandedHeight: 300,
          pinned: true,
          backgroundColor: GlassTheme.of(context).appBarColor,
          elevation: 0,
          leading: Container(
            margin: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const BackButton(color: Colors.white),
          ),
          actions: [
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.bookmark_border, color: Colors.white),
                onPressed: () {},
              ),
            ),
            Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: IconButton(
                icon: const Icon(Icons.share_outlined, color: Colors.white),
                onPressed: () {},
              ),
            ),
          ],
          flexibleSpace: FlexibleSpaceBar(
            background: Stack(
              fit: StackFit.expand,
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.vertical(bottom: Radius.circular(35)),
                  child: Hero(
                    tag: 'course_image_${course.id}',
                    child: course.imageUrl != null
                        ? Image.network(
                            course.imageUrl!,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _buildPlaceholder(context),
                          )
                        : _buildPlaceholder(context),
                  ),
                ),
                // Gradient overlay
                Container(
                  decoration: const BoxDecoration(
                    borderRadius: BorderRadius.vertical(bottom: Radius.circular(35)),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black45,
                        Colors.transparent,
                        Colors.black54,
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // Course Info
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  course.title,
                  style: theme.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: GlassTheme.of(context).textPrimary,
                  ),
                  textAlign: TextAlign.right,
                ),
                const SizedBox(height: 16),

                // Meta info row
                SizedBox(
                  height: 48,
                  child: Row(
                    children: [
                      if (course.rating != null)
                        Expanded(
                          child: _buildGlassMetaItem(
                            context,
                            Icons.star_rounded,
                            course.rating!.toStringAsFixed(1),
                            Colors.amber.shade700,
                          ),
                        ),
                      if (course.rating != null) const SizedBox(width: 12),
                      if (course.studentsCount != null)
                        Expanded(
                          child: _buildGlassMetaItem(
                            context,
                            Icons.people_outline,
                            _formatNumber(course.studentsCount!),
                            AppColors.primaryBlue,
                          ),
                        ),
                      if (course.studentsCount != null && course.lessonsCount != null)
                        const SizedBox(width: 12),
                      if (course.lessonsCount != null)
                        Expanded(
                          child: _buildGlassMetaItem(
                            context,
                            Icons.play_circle_outline,
                            '${course.lessonsCount} درس',
                            Colors.green.shade700,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Instructor
                if (course.instructorName != null && course.instructorName!.trim().isNotEmpty) ...[
                  Builder(
                    builder: (context) {
                      final glass = GlassTheme.of(context);
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: glass.cardColorStrong,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: glass.borderColor,
                            width: 1.5,
                          ),
                          boxShadow: [
                             BoxShadow(
                                color: glass.shadowColor,
                                blurRadius: 15,
                                offset: const Offset(0, 5),
                             )
                          ]
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 50,
                              height: 50,
                              decoration: BoxDecoration(
                                color: glass.iconCircleBackground,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: glass.shadowColor,
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Icon(
                                Icons.person,
                                color: AppColors.primaryBlueLight,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'المدرب',
                                    style: theme.textTheme.labelMedium?.copyWith(
                                      color: glass.textHint,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  Text(
                                    course.instructorName!,
                                    style: theme.textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w800,
                                      color: glass.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                ],

                // Description
                if (course.description.trim().isNotEmpty) ...[
                  Text(
                    'وصف الدورة',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: GlassTheme.of(context).textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Builder(
                    builder: (context) {
                      final glass = GlassTheme.of(context);
                      return Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: glass.cardColor,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: glass.borderColor, width: 1.5),
                        ),
                        child: Text(
                          course.description,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: glass.textSecondary,
                            height: 1.6,
                          ),
                          textAlign: TextAlign.right,
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                ],

                // Lessons Section Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'محتوى الدورة',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: colorScheme.onSurface,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        '${state.sections.length} قسم',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),

        // Accordion Sections
        SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              final section = state.sections[index];
              return SectionWidget(
                section: section,
                onExpansionChanged: (isExpanded) {
                  context
                      .read<CourseDetailsCubit>()
                      .toggleSection(section.id);
                },
                onLessonTap: (lesson) async {
                  if (lesson.isQuiz && lesson.quizId != null) {
                    await openEnrolledQuizLesson(
                      context,
                      lesson: lesson,
                      courseTitle: course.title,
                      onFlowEnded: course.isEnrolled
                          ? () {
                              if (context.mounted) {
                                context
                                    .read<CourseDetailsCubit>()
                                    .refreshAfterEnrollmentChange(course.id);
                              }
                            }
                          : null,
                    );
                    return;
                  }
                  if (lesson.isVideo) {
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => VideoPlayerScreen(
                          lesson: lesson,
                          courseTitle: course.title,
                          trackModuleProgress: course.isEnrolled,
                        ),
                      ),
                    );
                    if (context.mounted && course.isEnrolled) {
                      context
                          .read<CourseDetailsCubit>()
                          .refreshAfterEnrollmentChange(course.id);
                    }
                  } else {
                    final webUrl = lesson.effectiveWebUrl ?? '';
                    final token = ApiClient.instance.authToken;
                    if (WebViewAuthUri.urlLikelyNeedsAuth(webUrl) &&
                        (token == null || token.isEmpty)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'يجب تسجيل الدخول لفتح هذا المحتوى المحمي',
                          ),
                        ),
                      );
                      return;
                    }
                    await Navigator.push<void>(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => WebViewScreen(
                          lesson: lesson,
                          courseTitle: course.title,
                          authToken: token,
                          trackModuleProgress: course.isEnrolled,
                        ),
                      ),
                    );
                    if (context.mounted && course.isEnrolled) {
                      context
                          .read<CourseDetailsCubit>()
                          .refreshAfterEnrollmentChange(course.id);
                    }
                  }
                },
              );
            },
            childCount: state.sections.length,
          ),
        ),

        // Quizzes Section
        if (state.quizzes.isNotEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: BlocProvider.value(
                value: context.read<CourseDetailsCubit>(),
                child: _QuizzesSection(
                  quizzes: state.quizzes,
                  courseTitle: course.title,
                ),
              ),
            ),
          ),

        // Bottom padding
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      color: colorScheme.primaryContainer.withOpacity(0.3),
      child: Center(
        child: Icon(
          Icons.play_circle_outline,
          size: 64,
          color: colorScheme.primary,
        ),
      ),
    );
  }

  Widget _buildGlassMetaItem(
    BuildContext context,
    IconData icon,
    String text,
    Color iconColor,
  ) {
    final glass = GlassTheme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
      decoration: BoxDecoration(
        color: glass.cardColorStrong,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: glass.borderColor, width: 1.5),
        boxShadow: [
           BoxShadow(
              color: glass.shadowColor,
              blurRadius: 10,
              offset: const Offset(0, 3),
           )
        ]
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 18, color: iconColor),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
               text,
               style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: glass.textPrimary,
                  fontWeight: FontWeight.bold,
               ),
               overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(int number) {
    if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}k';
    }
    return number.toString();
  }
}

class _QuizzesSection extends StatefulWidget {
  final List<QuizEntity> quizzes;
  final String courseTitle;

  const _QuizzesSection({
    required this.quizzes,
    required this.courseTitle,
  });

  @override
  State<_QuizzesSection> createState() => _QuizzesSectionState();
}

class _QuizzesSectionState extends State<_QuizzesSection> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final glass = GlassTheme.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: glass.cardColorSubtle,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: _isExpanded
              ? AppColors.accentOrange.withOpacity(0.5)
              : glass.borderColor,
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: glass.shadowColor,
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Theme(
          data: Theme.of(context).copyWith(
            dividerColor: Colors.transparent,
          ),
          child: ExpansionTile(
            key: const PageStorageKey('quizzes_section'),
            initiallyExpanded: _isExpanded,
            onExpansionChanged: (expanded) {
              setState(() => _isExpanded = expanded);
            },
            tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            childrenPadding: EdgeInsets.zero,
            trailing: AnimatedRotation(
              turns: _isExpanded ? 0.5 : 0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                decoration: BoxDecoration(color: glass.cardColorSubtle, shape: BoxShape.circle),
                padding: const EdgeInsets.all(4),
                child: const Icon(
                  Icons.keyboard_arrow_down,
                  color: AppColors.accentOrange,
                ),
              ),
            ),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    'الاختبارات',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      color: glass.textPrimary,
                    ),
                    textAlign: TextAlign.right,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: AppColors.accentOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.accentOrange.withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.quiz_outlined,
                        size: 16,
                        color: AppColors.accentOrange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${widget.quizzes.length} اختبار',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.accentOrange,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            children: [
              Container(
                decoration: BoxDecoration(
                  color: glass.cardColor,
                  borderRadius: const BorderRadius.only(
                    bottomLeft: Radius.circular(15),
                    bottomRight: Radius.circular(15),
                  ),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < widget.quizzes.length; i++) ...[
                      QuizListItemWidget(
                        quiz: widget.quizzes[i],
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => QuizScreen(
                                quiz: widget.quizzes[i],
                                courseTitle: widget.courseTitle,
                              ),
                            ),
                          );
                        },
                        isLast: i == widget.quizzes.length - 1,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CourseEnrollmentBar extends StatelessWidget {
  final String courseId;
  final EnrolledCourseEntity? enrolledCourse;
  final CourseDetailsLoaded loaded;

  const _CourseEnrollmentBar({
    required this.courseId,
    required this.enrolledCourse,
    required this.loaded,
  });

  @override
  Widget build(BuildContext context) {
    final isEnrolled = enrolledCourse != null || loaded.course.isEnrolled;
    final token = ApiClient.instance.authToken;

    if (!isEnrolled) {
      return BlocBuilder<AuthCubit, AuthState>(
        builder: (context, authState) {
          final loggedIn = authState is AuthAuthenticated;
          return Container(
            decoration: BoxDecoration(
              color: GlassTheme.of(context).bottomBarColor,
              border: Border(top: BorderSide(color: GlassTheme.of(context).borderColor, width: 1.5)),
            ),
            child: ClipRRect(
              child: BackdropFilter(
                filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                    child: loggedIn
                        ? GlassPrimaryButton(
                            onPressed: () async {
                              final repo = context.read<CoursesRepository>();
                              final r = await repo.enrollInCourse(courseId);
                              r.when(
                                success: (_) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(content: Text('تم التسجيل في الدورة بنجاح 🎉')),
                                  );
                                  context
                                      .read<CourseDetailsCubit>()
                                      .refreshAfterEnrollmentChange(courseId);
                                },
                                error: (e) {
                                  if (!context.mounted) return;
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e)),
                                  );
                                },
                              );
                            },
                            icon: Icons.how_to_reg_rounded,
                            text: 'التسجيل في الدورة',
                            gradient: const [AppColors.accentOrange, Color(0xFFF7A25D)],
                            borderRadius: 25,
                          )
                        : GlassPrimaryButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const LoginScreen(),
                                ),
                              );
                            },
                            text: 'سجّل الدخول للتسجيل في الدورة',
                            borderRadius: 25,
                          ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    }

    final stats = loaded.progressStats;
    return Container(
      decoration: BoxDecoration(
        color: GlassTheme.of(context).bottomBarColor,
        border: Border(top: BorderSide(color: GlassTheme.of(context).borderColor, width: 1.5)),
      ),
      child: ClipRRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (stats != null) ...[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          '${stats.completionPercentage.toStringAsFixed(0)}% إكمال',
                          style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primaryBlue),
                        ),
                        Text(
                          '${stats.completedModules}/${stats.totalModules} وحدات',
                          style: const TextStyle(color: AppColors.textHint, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 8,
                      decoration: BoxDecoration(
                         color: GlassTheme.of(context).cardColorSubtle,
                         borderRadius: BorderRadius.circular(4),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: stats.totalModules > 0
                              ? (stats.completionPercentage / 100).clamp(0.0, 1.0)
                              : null,
                          backgroundColor: Colors.transparent,
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.accentOrange),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (stats?.canGetCertificate == true &&
                          token != null &&
                          token.isNotEmpty)
                        _buildActionPill(
                          context,
                          onPressed: () {
                            final url = AppConstants.courseCertificateUrl(courseId, token);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => SimpleWebViewScreen(title: 'الشهادة', url: url)));
                          },
                          icon: Icons.workspace_premium_outlined,
                          label: 'الشهادة',
                          color: Colors.amber.shade700,
                        ),
                      if (token != null && token.isNotEmpty)
                        _buildActionPill(
                          context,
                          onPressed: () {
                            final url = AppConstants.courseProgressReportUrl(courseId, token);
                            Navigator.push(context, MaterialPageRoute(builder: (_) => SimpleWebViewScreen(title: 'تقرير التقدم', url: url)));
                          },
                          icon: Icons.picture_as_pdf_outlined,
                          label: 'تقرير التقدم',
                          color: AppColors.primaryBlue,
                        ),
                      _buildActionPill(
                        context,
                        onPressed: () async {
                          final ok = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('إلغاء التسجيل'),
                              content: const Text('هل أنت متأكد من إلغاء التسجيل من هذه الدورة؟'),
                              actions: [
                                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('لا')),
                                TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('نعم', style: TextStyle(color: Colors.red))),
                              ],
                            ),
                          );
                          if (ok != true || !context.mounted) return;
                          final repo = context.read<CoursesRepository>();
                          final r = await repo.unenrollFromCourse(courseId);
                          r.when(
                            success: (_) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تم إلغاء التسجيل')));
                              Navigator.pop(context);
                            },
                            error: (e) {
                              if (!context.mounted) return;
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e)));
                            },
                          );
                        },
                        icon: Icons.logout,
                        label: 'إلغاء التسجيل',
                        color: Colors.red,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildActionPill(BuildContext context, {required VoidCallback onPressed, required IconData icon, required String label, required Color color}) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: GlassTheme.of(context).badgeBackground,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.3), width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
