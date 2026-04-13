import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/app_text_styles.dart';
import 'package:claudsoft_app/domain/repositories/repositories.dart';
import 'package:claudsoft_app/features/courses/data/models/section_model.dart';

/// Video player screen for lesson playback
/// Supports both direct video URLs and Bunny CDN embed URLs
class VideoPlayerScreen extends StatefulWidget {
  final LessonItemEntity lesson;
  final String courseTitle;
  /// عند `true` يُبلَّغ السيرفر بإكمال الوحدة بعد مشاهدة ~90٪ (مشغّل Chewie فقط).
  final bool trackModuleProgress;

  const VideoPlayerScreen({
    super.key,
    required this.lesson,
    required this.courseTitle,
    this.trackModuleProgress = false,
  });

  @override
  State<VideoPlayerScreen> createState() => _VideoPlayerScreenState();
}

class _VideoPlayerScreenState extends State<VideoPlayerScreen> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _isInitialized = false;
  bool _hasError = false;
  String _errorMessage = '';
  bool _useWebView = false;
  late final WebViewController _webViewController;
  double _webViewLoadingProgress = 0;
  bool _moduleProgressReported = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    _checkVideoSource();
  }

  void _checkVideoSource() {
    final videoUrl = widget.lesson.effectiveVideoUrl;

    if (videoUrl == null || videoUrl.isEmpty) {
      setState(() {
        _hasError = true;
        _errorMessage = 'لا يوجد رابط للفيديو';
      });
      return;
    }

    // Check if it's a Bunny CDN embed URL
    if (videoUrl.contains('iframe.mediadelivery.net') ||
        videoUrl.contains('bunnycdn') && videoUrl.contains('embed')) {
      _useWebView = true;
      _initWebViewPlayer(videoUrl);
    } else {
      _useWebView = false;
      _initializeVideoPlayer(videoUrl);
    }
  }

  Future<void> _initWebViewPlayer(String videoUrl) async {
    try {
      _webViewController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black)
        ..setNavigationDelegate(
          NavigationDelegate(
            onProgress: (int progress) {
              setState(() {
                _webViewLoadingProgress = progress / 100;
              });
            },
            onPageStarted: (String url) {},
            onPageFinished: (String url) {
              setState(() {
                _isInitialized = true;
              });
            },
            onWebResourceError: (WebResourceError error) {
              setState(() {
                _hasError = true;
                _errorMessage = 'فشل تحميل الفيديو: ${error.description}';
              });
            },
          ),
        );

      await _webViewController.loadRequest(Uri.parse(videoUrl));

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'فشل تحميل الفيديو: $e';
        });
      }
    }
  }

  Future<void> _initializeVideoPlayer(String videoUrl) async {
    try {
      _videoController = VideoPlayerController.networkUrl(Uri.parse(videoUrl));

      _videoController!.addListener(_onVideoControllerTick);

      await _videoController!.initialize();

      _chewieController = ChewieController(
        videoPlayerController: _videoController!,
        autoPlay: true,
        looping: false,
        aspectRatio: _videoController!.value.aspectRatio,
        allowFullScreen: true,
        allowMuting: true,
        showControls: true,
        materialProgressColors: ChewieProgressColors(
          playedColor: AppColors.primaryBlue,
          handleColor: AppColors.primaryBlue,
          backgroundColor: Colors.white.withValues(alpha: 0.3),
          bufferedColor: Colors.white.withValues(alpha: 0.5),
        ),
        placeholder: Container(
          color: Colors.black,
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(
                  color: AppColors.primaryBlue,
                ),
                const SizedBox(height: 16),
                Text(
                  widget.lesson.title,
                  style: AppTextStyles.heading3.copyWith(
                    color: AppColors.textWhite,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
        errorBuilder: (context, errorMessage) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 48,
                ),
                const SizedBox(height: 16),
                Text(
                  'فشل تحميل الفيديو',
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: AppColors.textWhite,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  errorMessage,
                  style: AppTextStyles.bodySmall.copyWith(
                    color: Colors.red.shade300,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        },
      );

      if (mounted) {
        setState(() {
          _isInitialized = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = 'فشل تحميل الفيديو: $e';
        });
      }
    }
  }

  void _onVideoControllerTick() {
    final c = _videoController;
    if (c == null) return;

    if (c.value.hasError && !_hasError) {
      setState(() {
        _hasError = true;
        _errorMessage =
            c.value.errorDescription ?? 'خطأ في تحميل الفيديو';
      });
      return;
    }

    if (_moduleProgressReported ||
        !widget.trackModuleProgress ||
        _useWebView) {
      return;
    }

    final v = c.value;
    if (!v.isInitialized || v.duration == Duration.zero) return;
    final pos = v.position.inMilliseconds;
    final dur = v.duration.inMilliseconds;
    if (dur <= 0) return;
    if (pos / dur >= 0.9) {
      _moduleProgressReported = true;
      _reportModuleWatchedProgress();
    }
  }

  Future<void> _reportModuleWatchedProgress() async {
    if (!mounted) return;
    final repo = context.read<CoursesRepository>();
    final r = await repo.markModuleComplete(widget.lesson.id);
    if (!mounted) return;
    r.when(
      success: (_) {},
      error: (_) {},
    );
  }

  @override
  void dispose() {
    _videoController?.removeListener(_onVideoControllerTick);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _chewieController?.dispose();
    _videoController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.8),
                    Colors.transparent,
                  ],
                ),
              ),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_forward,
                      color: AppColors.textWhite,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryBlue.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(5),
                    ),
                    child: Text(
                      'درس فيديو',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textWhite,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Video player
            Expanded(
              child: _buildVideoPlayer(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoPlayer() {
    if (_hasError) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 64,
              ),
              const SizedBox(height: 16),
              Text(
                _errorMessage,
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textWhite,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'فتح الرابط في المتصفح...',
                style: AppTextStyles.bodySmall.copyWith(
                  color: Colors.blue.shade300,
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _hasError = false;
                    _isInitialized = false;
                  });
                  _checkVideoSource();
                },
                child: const Text('إعادة المحاولة'),
              ),
            ],
          ),
        ),
      );
    }

    if (!_isInitialized) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(
              color: AppColors.primaryBlue,
            ),
            const SizedBox(height: 16),
            Text(
              'جاري تحميل الفيديو...',
              style: AppTextStyles.bodyMedium.copyWith(
                color: AppColors.textWhite,
              ),
            ),
            if (_webViewLoadingProgress > 0) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 48),
                child: LinearProgressIndicator(
                  value: _webViewLoadingProgress,
                  backgroundColor: Colors.white.withValues(alpha: 0.2),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primaryBlue,
                  ),
                ),
              ),
            ],
          ],
        ),
      );
    }

    if (_useWebView) {
      return WebViewWidget(controller: _webViewController);
    }

    return Chewie(controller: _chewieController!);
  }
}
