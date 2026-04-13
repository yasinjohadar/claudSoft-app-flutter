import 'package:claudsoft_app/core/constants/app_constants.dart';

/// مساعد لإلحاق `?token=` لصفحات الويب المحمية (Sanctum + [AcceptTokenFromQueryParam]).
class WebViewAuthUri {
  WebViewAuthUri._();

  static final RegExp _localeDocsPrefix = RegExp(
    r'^/[a-z]{2}(-[a-z]{2})?/docs(/|$)',
    caseSensitive: false,
  );

  /// مسارات يقبل فيها الخادم مصادقة عبر الاستعلام على نفس المشروع.
  static bool pathNeedsAuthToken(String path) {
    final p = path.startsWith('/') ? path : '/$path';
    if (p.startsWith('/student/learn')) {
      return true;
    }
    if (p.startsWith('/docs')) {
      return true;
    }
    return _localeDocsPrefix.hasMatch(p);
  }

  /// صفحات تسجيل الدخول للواجهة (تعاد توجيه WebView إليها عند فشل الجلسة).
  static bool isWebLoginPath(String path) {
    var p = path.startsWith('/') ? path : '/$path';
    if (p.endsWith('/') && p.length > 1) {
      p = p.substring(0, p.length - 1);
    }
    p = p.toLowerCase();
    return p == '/login' || p == '/simple-login';
  }

  /// تنظيف التوكن المخزّن (إزالة بادئة Bearer إن وُجدت) لاستخدامه في الرأس أو الاستعلام.
  static String? sanitizedBearerToken(String? token) {
    if (token == null || token.isEmpty) return null;
    var t = token.trim();
    final lower = t.toLowerCase();
    if (lower.startsWith('bearer ')) {
      t = t.substring(7).trim();
    }
    if (t.isEmpty) return null;
    return t;
  }

  /// رؤوس الطلب الأول لـ WebView (Sanctum يقرأ Bearer كما في الـ API).
  static Map<String, String> bearerHeaders(String? token) {
    final t = sanitizedBearerToken(token);
    if (t == null) return const {};
    return {'Authorization': 'Bearer $t'};
  }

  /// يُلحق `token` إن وُجد وليس فارغاً ولم يكن موجوداً مسبقاً.
  static Uri appendTokenIfNeeded(Uri uri, String? token) {
    final clean = sanitizedBearerToken(token);
    if (clean == null) return uri;
    final existing = uri.queryParameters['token'];
    if (existing != null && existing.isNotEmpty) return uri;

    final map = Map<String, String>.from(uri.queryParameters);
    map['token'] = clean;
    return uri.replace(queryParameters: map);
  }

  /// يطابق المضيف مع تجاهل اختلاف `www.` (إعادة توجيه شائعة بين النطاق العاري وـ www).
  static bool sameHost(Uri a, Uri b) {
    if (a.host.isEmpty || b.host.isEmpty) return false;
    return _canonicalHost(a.host) == _canonicalHost(b.host);
  }

  static String _canonicalHost(String host) {
    var h = host.toLowerCase();
    if (h.startsWith('www.')) {
      h = h.substring(4);
    }
    return h;
  }

  /// تحويل رابط الدرس إلى URL مطلق (نفس أصل [AppConstants.baseUrl] بدون `/api`).
  static Uri? tryNormalizeForWebView(String? raw) {
    if (raw == null) return null;
    final s = raw.trim();
    if (s.isEmpty) return null;

    final siteOrigin = AppConstants.siteOrigin;
    final siteUri = Uri.parse(siteOrigin);
    final scheme = siteUri.scheme;

    final first = Uri.tryParse(s);
    if (first != null &&
        first.hasScheme &&
        (first.scheme == 'http' || first.scheme == 'https') &&
        first.host.isNotEmpty) {
      return first;
    }

    if (s.startsWith('//')) {
      return Uri.parse('$scheme:$s');
    }

    if (s.startsWith('/')) {
      return Uri.parse('$siteOrigin$s');
    }

    final hostLike = RegExp(
      r'^[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?(\.[a-zA-Z0-9]([a-zA-Z0-9-]*[a-zA-Z0-9])?)+(/|$)',
    );
    if (hostLike.hasMatch(s)) {
      return Uri.parse('$scheme://$s');
    }

    return Uri.parse('$siteOrigin/${s.startsWith('/') ? s.substring(1) : s}');
  }

  /// هل الرابط (نص) يحتاج توكناً لعرضه في WebView؟
  static bool urlLikelyNeedsAuth(String url) {
    final u = tryNormalizeForWebView(url);
    if (u == null) return false;
    return pathNeedsAuthToken(u.path);
  }
}
