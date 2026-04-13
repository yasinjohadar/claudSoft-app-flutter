import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/core/utils/webview_auth_uri.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/courses/data/models/section_model.dart';

/// WebView screen for web content lessons
class WebViewScreen extends StatefulWidget {
  final LessonItemEntity lesson;
  final String courseTitle;
  final String? authToken;
  /// عند `true` يظهر زر لتسجيل إكمال الوحدة عبر API (كورس مسجّل).
  final bool trackModuleProgress;

  const WebViewScreen({
    super.key,
    required this.lesson,
    required this.courseTitle,
    this.authToken,
    this.trackModuleProgress = false,
  });

  @override
  State<WebViewScreen> createState() => _WebViewScreenState();
}

class _WebViewScreenState extends State<WebViewScreen> {
  late final WebViewController _controller;
  bool _isLoading = true;
  double _loadingProgress = 0;
  bool _showControls = true;
  bool _hasContent = false;

  /// مضيف الطلب الأول لمسارات محمية (لإلحاق token على التنقلات اللاحقة)
  String? _authHost;

  /// آخر طلب محمي حُمِّل مع token (لإعادة المحاولة عند إعادة التوجيه لـ /login بدون استعلام)
  Uri? _pendingAuthedUri;
  bool _loginRedirectRetryDone = false;

  /// بعد منع التنقل لصفحة الدخول نهائياً — عرض رسالة بدل شاشة WebView البيضاء
  bool _authContentBlocked = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _initController();
  }

  NavigationDecision _onNavigationRequest(NavigationRequest request) {
    final token = widget.authToken;
    if (token == null || token.isEmpty) {
      return NavigationDecision.navigate;
    }
    if (!request.isMainFrame) {
      return NavigationDecision.navigate;
    }

    late final Uri uri;
    try {
      uri = Uri.parse(request.url);
    } catch (_) {
      return NavigationDecision.navigate;
    }

    if (_authHost == null || _authHost!.isEmpty) {
      return NavigationDecision.navigate;
    }
    if (!WebViewAuthUri.sameHost(uri, Uri(host: _authHost!))) {
      return NavigationDecision.navigate;
    }

    if (WebViewAuthUri.isWebLoginPath(uri.path)) {
      if (_pendingAuthedUri != null && !_loginRedirectRetryDone) {
        _loginRedirectRetryDone = true;
        final retry = WebViewAuthUri.appendTokenIfNeeded(
          _pendingAuthedUri!,
          token,
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          _loadUriInWebView(retry, token);
        });
        return NavigationDecision.prevent;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() {
          _authContentBlocked = true;
          _isLoading = false;
        });
        _showError(
          'تعذّر فتح المحتوى المحمي. جرّب تسجيل الخروج ثم الدخول مرة أخرى.',
        );
      });
      return NavigationDecision.prevent;
    }

    if (!WebViewAuthUri.pathNeedsAuthToken(uri.path)) {
      return NavigationDecision.navigate;
    }

    // لا تعتمد على مقارنة النص الكامل: WebView قد يمرّر query مرمّزاً (مثل | → %7C) فيُسبب حلقة prevent/load فارغة.
    final existingTok = uri.queryParameters['token'];
    if (existingTok != null && existingTok.isNotEmpty) {
      return NavigationDecision.navigate;
    }

    final augmented = WebViewAuthUri.appendTokenIfNeeded(uri, token);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadUriInWebView(augmented, token);
    });
    return NavigationDecision.prevent;
  }

  void _initController() {
    final isLessonType = widget.lesson.type == LessonType.web;
    final webUrl = widget.lesson.effectiveWebUrl;

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.white)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: _onNavigationRequest,
          onProgress: (int progress) {
            setState(() {
              _loadingProgress = progress / 100;
            });
          },
          onPageStarted: (String url) {
            setState(() {
              _isLoading = true;
            });
          },
          onPageFinished: (String url) {
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (WebResourceError error) {
            if (mounted) {
              setState(() {
                _isLoading = false;
              });
              _showError('فشل تحميل الصفحة');
            }
          },
        ),
      );

    if (isLessonType &&
        widget.lesson.htmlContent != null &&
        widget.lesson.htmlContent!.isNotEmpty) {
      _loadHtmlContent();
    } else if (webUrl != null && webUrl.isNotEmpty) {
      _loadWebUrl(webUrl);
    } else {
      _hasContent = false;
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadHtmlContent() async {
    final htmlContent = widget.lesson.htmlContent;
    debugPrint('Loading HTML content: ${htmlContent?.length} chars');
    if (htmlContent != null && htmlContent.isNotEmpty) {
      _hasContent = true;
      await _controller.loadHtmlString(htmlContent);
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } else {
      _hasContent = false;
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _loadWebUrl(String webUrl) {
    final token = widget.authToken;

    if (WebViewAuthUri.urlLikelyNeedsAuth(webUrl) &&
        (token == null || token.isEmpty)) {
      _hasContent = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _showError(
          'يجب تسجيل الدخول لفتح هذا المحتوى المحمي',
        );
        setState(() => _isLoading = false);
      });
      return;
    }

    final normalized = WebViewAuthUri.tryNormalizeForWebView(webUrl);
    if (normalized == null) {
      _hasContent = false;
      setState(() => _isLoading = false);
      _showError('رابط غير صالح');
      return;
    }

    _authHost = normalized.host.isEmpty ? null : normalized.host;
    _hasContent = true;
    _authContentBlocked = false;

    final finalUri = WebViewAuthUri.appendTokenIfNeeded(normalized, token);
    if (WebViewAuthUri.pathNeedsAuthToken(normalized.path) &&
        token != null &&
        token.isNotEmpty) {
      _pendingAuthedUri = finalUri;
      _loginRedirectRetryDone = false;
    } else {
      _pendingAuthedUri = null;
    }

    _loadUriInWebView(finalUri, token);
  }

  void _loadUriInWebView(Uri uri, String? token) {
    final headers = WebViewAuthUri.bearerHeaders(token);
    if (headers.isEmpty) {
      _controller.loadRequest(uri);
    } else {
      _controller.loadRequest(uri, headers: headers);
    }
  }

  @override
  void dispose() {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  }

  Future<void> _markLessonComplete() async {
    final repo = context.read<CoursesRepository>();
    final r = await repo.markModuleComplete(widget.lesson.id);
    if (!mounted) return;
    r.when(
      success: (res) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'تم تسجيل إكمال الدرس — تقدم الكورس ${res.completionPercentage.toStringAsFixed(0)}٪',
            ),
          ),
        );
      },
      error: (m) => _showError(m),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            AnimatedOpacity(
              opacity: _showControls ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 200),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 4,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.lesson.title,
                            style: AppTextStyles.labelLarge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            widget.courseTitle,
                            style: AppTextStyles.caption,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (widget.trackModuleProgress)
                      IconButton(
                        tooltip: 'تم إكمال الدرس',
                        icon: const Icon(Icons.check_circle_outline),
                        color: Colors.green.shade700,
                        onPressed: _markLessonComplete,
                      ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            widget.lesson.hasHtmlContent
                                ? Icons.article
                                : Icons.public,
                            size: 16,
                            color: Colors.orange,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            widget.lesson.hasHtmlContent ? 'مقال' : 'ويب',
                            style: AppTextStyles.labelMedium.copyWith(
                              color: Colors.orange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      icon: const Icon(Icons.more_vert),
                      onSelected: (value) {
                        if (value == 'refresh') {
                          _controller.reload();
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'refresh',
                          child: Row(
                            children: [
                              Icon(Icons.refresh, size: 20),
                              SizedBox(width: 8),
                              Text('إعادة تحميل'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_isLoading)
              LinearProgressIndicator(
                value: _loadingProgress > 0 ? _loadingProgress : null,
                backgroundColor: AppColors.accentBlue,
                valueColor: const AlwaysStoppedAnimation<Color>(
                  AppColors.primaryBlue,
                ),
              ),
            Expanded(
              child: _authContentBlocked
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.lock_outline,
                              size: 64,
                              color: AppColors.textHint.withValues(alpha: 0.6),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'تعذّر فتح هذا المحتوى من التطبيق.',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.heading3.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'جرّب تسجيل الخروج ثم الدخول مرة أخرى، أو افتح الرابط من المتصفح بعد تسجيل الدخول في الموقع.',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.bodyMedium.copyWith(
                                color: AppColors.textHint,
                              ),
                            ),
                            const SizedBox(height: 24),
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('رجوع'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _hasContent
                      ? GestureDetector(
                          onTap: () =>
                              setState(() => _showControls = !_showControls),
                          child: WebViewWidget(controller: _controller),
                        )
                      : Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.article_outlined,
                                size: 64,
                                color: AppColors.textHint.withValues(alpha: 0.5),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'لا يوجد محتوى متاح',
                                style: AppTextStyles.bodyMedium.copyWith(
                                  color: AppColors.textHint,
                                ),
                              ),
                            ],
                          ),
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
