/// App-wide constants for Cloud Soft Academy
class AppConstants {
  AppConstants._();

  // App Info
  static const String appName = 'Cloud Soft Academy';
  static const String appVersion = '1.0.0';

  // API Endpoints (Laravel Sanctum)
  // For Android emulator use 10.0.2.2 instead of localhost
  // For iOS simulator use http://localhost
  static const String baseUrl = 'https://claudsoft.com/api';
  static const String apiVersion = '';

  // Student Auth Endpoints
  static const String loginEndpoint = '/student/login';
  static const String logoutEndpoint = '/student/logout';
  static const String meEndpoint = '/student/me';

  // Student Profile Endpoints
  static const String profileEndpoint = '/student/profile';

  // Student Courses Endpoints
  static const String coursesEndpoint = '/student/courses';
  static const String catalogEndpoint = '/student/catalog';

  /// إكمال / إلغاء إكمال وحدة كورس (معرّف الوحدة = `lesson.id` من الكورس المسجّل)
  static String moduleMarkComplete(String moduleId) =>
      '/student/modules/$moduleId/mark-complete';
  static String moduleMarkIncomplete(String moduleId) =>
      '/student/modules/$moduleId/mark-incomplete';

  /// اختبارات الكورس (Sanctum — طالب)
  static String quizPreview(String quizId) => '/student/quizzes/$quizId/preview';
  static String quizStart(String quizId) => '/student/quizzes/$quizId/start';
  static String quizAttempt(String attemptId) =>
      '/student/quizzes/attempts/$attemptId';
  static String quizAttemptAnswer(String attemptId) =>
      '/student/quizzes/attempts/$attemptId/answer';
  static String quizAttemptSubmit(String attemptId) =>
      '/student/quizzes/attempts/$attemptId/submit';
  static const String quizAttemptsList = '/student/quizzes/attempts';

  // Notifications Endpoints (Gamification — يتطلب طالباً مسجلاً)
  static const String notificationsEndpoint = '/student/notifications';
  static const String notificationsUnreadCountEndpoint =
      '/student/notifications/unread-count';
  static const String notificationsMarkAllReadEndpoint =
      '/student/notifications/mark-all-read';

  // Invoices & Payments Endpoints
  static const String invoicesEndpoint = '/student/invoices';
  static const String paymentsEndpoint = '/student/payments';

  static const String externalResourcesEndpoint = '/student/external-resources';

  /// أصل الموقع بدون `/api` (لروابط WebView مع ?token=)
  static String get siteOrigin {
    final uri = Uri.parse(baseUrl);
    final port = uri.hasPort ? uri.port : null;
    if (port != null && port != 80 && port != 443) {
      return '${uri.scheme}://${uri.host}:$port';
    }
    return '${uri.scheme}://${uri.host}';
  }

  static String invoicePrintUrl(String invoiceId, String token) {
    final root = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return '$root/student/invoices/$invoiceId/print?token=${Uri.encodeQueryComponent(token)}';
  }

  static String paymentPrintUrl(String paymentId, String token) {
    final root = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return '$root/student/payments/$paymentId/print?token=${Uri.encodeQueryComponent(token)}';
  }

  static String courseCertificateUrl(String courseId, String token) {
    final root = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return '$root/student/courses/$courseId/certificate?token=${Uri.encodeQueryComponent(token)}';
  }

  static String courseProgressReportUrl(String courseId, String token) {
    final root = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    return '$root/student/courses/$courseId/progress-report?token=${Uri.encodeQueryComponent(token)}';
  }

  /// إضافة `token` لاستعلام مسارات API التي تستخدم `auth.query_token`
  static String urlWithQueryToken(String absoluteOrRelativeUrl, String token) {
    final root = baseUrl.endsWith('/')
        ? baseUrl.substring(0, baseUrl.length - 1)
        : baseUrl;
    final full = absoluteOrRelativeUrl.startsWith('http')
        ? absoluteOrRelativeUrl
        : '$root${absoluteOrRelativeUrl.startsWith('/') ? '' : '/'}$absoluteOrRelativeUrl';
    final u = Uri.parse(full);
    final q = Map<String, String>.from(u.queryParameters);
    q['token'] = token;
    return u.replace(queryParameters: q).toString();
  }

  // Shared Preferences Keys
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyUserToken = 'user_token';
  static const String keyUserId = 'user_id';

  // Asset Paths
  static const String logoPath = 'assets/images/logo.png';
  static const String defaultAvatarPath = 'assets/images/default_avatar.png';

  // Timeouts
  static const int connectionTimeout = 30;
  static const int receiveTimeout = 30;
}
