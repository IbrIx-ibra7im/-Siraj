import 'package:flutter/material.dart';
import 'package:my_app/core/theme/app_theme.dart';
import 'package:my_app/l10n/l10n_extension.dart';
import 'package:webview_flutter/webview_flutter.dart';

/// Embeds and plays a YouTube video directly inside the app via WebViewWidget
/// on supported mobile platforms, with clean offline/desktop fallback.
class InAppYouTubePlayer extends StatefulWidget {
  const InAppYouTubePlayer({
    super.key,
    required this.videoId,
    required this.thumbnailUrl,
    required this.isOnline,
    this.onOpenExternal,
  });

  final String videoId;
  final String thumbnailUrl;
  final bool isOnline;
  final VoidCallback? onOpenExternal;

  @override
  State<InAppYouTubePlayer> createState() => _InAppYouTubePlayerState();
}

class _InAppYouTubePlayerState extends State<InAppYouTubePlayer> {
  WebViewController? _controller;
  bool _loading = true;
  bool _supported = false;

  @override
  void initState() {
    super.initState();
    _initController();
  }

  @override
  void didUpdateWidget(covariant InAppYouTubePlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoId != widget.videoId ||
        oldWidget.isOnline != widget.isOnline) {
      _loadCurrentVideo();
    }
  }

  void _initController() {
    if (WebViewPlatform.instance == null) {
      _supported = false;
      return;
    }
    _supported = true;
    try {
      final controller = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(Colors.black)
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageFinished: (_) {
              if (mounted) setState(() => _loading = false);
            },
            onWebResourceError: (_) {
              if (mounted) setState(() => _loading = false);
            },
          ),
        );
      _controller = controller;
      _loadCurrentVideo();
    } catch (_) {
      _supported = false;
    }
  }

  void _loadCurrentVideo() {
    final controller = _controller;
    if (controller == null || !widget.isOnline) return;
    setState(() => _loading = true);
    final html = '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    html, body { margin: 0; padding: 0; width: 100%; height: 100%; background: #000; overflow: hidden; }
    iframe { width: 100%; height: 100%; border: 0; }
  </style>
</head>
<body>
  <iframe
    src="https://www.youtube.com/embed/${widget.videoId}?playsinline=1&rel=0&modestbranding=1"
    allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
    referrerpolicy="strict-origin-when-cross-origin"
    allowfullscreen>
  </iframe>
</body>
</html>
''';
    controller.loadHtmlString(html, baseUrl: 'https://www.youtube.com');
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: AspectRatio(
        aspectRatio: 16 / 9,
        child: (!widget.isOnline || !_supported || _controller == null)
            ? Stack(
                fit: StackFit.expand,
                children: [
                  Container(
                    color: AppTheme.primaryDark,
                    child: widget.isOnline
                        ? Image.network(
                            widget.thumbnailUrl,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => const Icon(
                              Icons.ondemand_video,
                              size: 64,
                              color: Colors.white54,
                            ),
                          )
                        : const Icon(
                            Icons.wifi_off,
                            size: 56,
                            color: Colors.white54,
                          ),
                  ),
                  Container(
                    color: Colors.black54,
                    padding: const EdgeInsetsDirectional.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (widget.onOpenExternal != null && widget.isOnline)
                          FilledButton.icon(
                            onPressed: widget.onOpenExternal,
                            icon: const Icon(Icons.play_arrow),
                            label: Text(context.l10n.watchVideoBtn),
                          )
                        else
                          Text(
                            context.l10n.videoOfflineNotice,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                      ],
                    ),
                  ),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  WebViewWidget(controller: _controller!),
                  if (_loading)
                    const ColoredBox(
                      color: Colors.black45,
                      child: Center(
                        child: CircularProgressIndicator(color: Colors.white),
                      ),
                    ),
                ],
              ),
      ),
    );
  }
}
