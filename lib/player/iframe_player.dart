import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart' as inAppWebView;
import 'package:webview_flutter/webview_flutter.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class IFramePlayerPage extends StatefulWidget {
  final String? url;
  IFramePlayerPage({this.url});

  @override
  _IFramePlayerPageState createState() => _IFramePlayerPageState();
}

class _IFramePlayerPageState extends State<IFramePlayerPage>
    with WidgetsBindingObserver {
  late final WebViewController _webViewController;

  // Built only when the URL is a YouTube link.
  YoutubePlayerController? _youtubeController;
  bool get _isYouTube => _youtubeController != null;

  static String? _convertUrlToId(String url, {bool trimWhitespaces = true}) {
    if (!url.contains("http") && url.length == 11) return url;
    if (trimWhitespaces) url = url.trim();
    for (final exp in [
      RegExp(
          r"^https?:\/\/(?:www\.|m\.)?youtube\.com\/watch\?v=([_\-a-zA-Z0-9]{11}).*$"),
      RegExp(
          r"^https?:\/\/(?:www\.|m\.)?youtube(?:-nocookie)?\.com\/embed\/([_\-a-zA-Z0-9]{11}).*$"),
      RegExp(r"^https?:\/\/youtu\.be\/([_\-a-zA-Z0-9]{11}).*$"),
      RegExp(
          r"^https?:\/\/(?:www\.|m\.)?youtube\.com\/shorts\/([_\-a-zA-Z0-9]{11}).*$"),
    ]) {
      final m = exp.firstMatch(url);
      if (m != null && m.groupCount >= 1) return m.group(1);
    }
    return null;
  }

  @override
  void initState() {
    super.initState();

    final String? ytId =
        widget.url == null ? null : _convertUrlToId(widget.url!);
    print("Youtube Url: ${widget.url}");
    print("Youtube ID: $ytId");
    if (ytId != null) {
      // ===== YouTube branch — mirror YoutubePlayerMovieTrailer =====
      WidgetsBinding.instance.addObserver(this);

      SystemChrome.setPreferredOrientations([
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.leanBack);

      _youtubeController = YoutubePlayerController.fromVideoId(
        videoId: ytId,
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: true,
          origin: 'https://www.youtube-nocookie.com',
        ),
      );
    } else {
      // ===== Non-YouTube branch — UNCHANGED =====
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
        DeviceOrientation.landscapeLeft,
        DeviceOrientation.landscapeRight,
      ]);

      _webViewController = WebViewController()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..addJavaScriptChannel(
          'Toaster',
          onMessageReceived: (JavaScriptMessage message) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(message.message)),
            );
          },
        );
    }
  }

  @override
  void dispose() {
    super.dispose();
    if (_isYouTube) {
      WidgetsBinding.instance.removeObserver(this);
      _youtubeController?.close();
    }
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!_isYouTube) return;
    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      _youtubeController?.pauseVideo();
    }
  }

  // Back handler for the non-YouTube webview branch only (unchanged logic).
  Future<void> _handleNonYoutubeBack() async {
    if (MediaQuery.of(context).orientation == Orientation.landscape) {
      await SystemChrome.setPreferredOrientations([
        DeviceOrientation.portraitUp,
        DeviceOrientation.portraitDown,
      ]);
      await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      await Future.delayed(const Duration(milliseconds: 350));
      if (mounted) setState(() {});
      return;
    }
    await SystemChrome.setPreferredOrientations([
      DeviceOrientation.portraitUp,
      DeviceOrientation.portraitDown,
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    await Future.delayed(const Duration(milliseconds: 300));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final String? videoUrl = widget.url;
    final bool isGoogleDrive =
        videoUrl?.startsWith('https://drive.google.com') ?? false;

    // ===== YouTube: same UI as YoutubePlayerMovieTrailer =====
    if (_isYouTube) {
      final size = MediaQuery.of(context).size;
      return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          children: [
            SizedBox(
              width: size.width,
              height: size.height,
              child: YoutubePlayer(controller: _youtubeController!),
            ),
            Positioned(
              top: 26.0,
              left: 4.0,
              child: IconButton(
                icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      );
    }

    // ===== Non-YouTube: UNCHANGED =====
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleNonYoutubeBack();
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Container(
            width: MediaQuery.of(context).size.width,
            height: MediaQuery.of(context).size.height,
            child: isGoogleDrive
                ? inAppWebView.InAppWebView(
                    initialUrlRequest: inAppWebView.URLRequest(
                      url: inAppWebView.WebUri(videoUrl!),
                    ),
                  )
                : FutureBuilder<void>(
                    future: _loadHtml(videoUrl!),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        return WebViewWidget(controller: _webViewController);
                      } else {
                        return const Center(child: CircularProgressIndicator());
                      }
                    },
                  ),
          ),
        ),
      ),
    );
  }

  Future<void> _loadHtml(String url) async {
    final String htmlContent = '''
      <html>
        <body style="margin:0;padding:0;overflow:hidden;background:black;">
          <iframe width="100%" height="100%"
            src="$url"
            frameborder="0"
            allow="accelerometer; autoplay; encrypted-media; gyroscope;"
            allowfullscreen
            style="border:none;">
          </iframe>
        </body>
      </html>
    ''';

    final String contentBase64 = base64Encode(utf8.encode(htmlContent));
    await _webViewController.loadRequest(
      Uri.parse('data:text/html;base64,$contentBase64'),
    );
  }
}
