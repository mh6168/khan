import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../khan_colors.dart';

class YakoutWebView extends StatefulWidget {
  const YakoutWebView({super.key});

  @override
  State<YakoutWebView> createState() => _YakoutWebViewState();
}

class _YakoutWebViewState extends State<YakoutWebView> {
  WebViewController? _controller;
  bool _isLoading = true;
  String? _errorMessage;
  bool _hasConfiguredPlatform = false;

  bool get _isSupportedPlatform =>
      !kIsWeb &&
      (Theme.of(context).platform == TargetPlatform.android ||
          Theme.of(context).platform == TargetPlatform.iOS);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_hasConfiguredPlatform) return;
    _hasConfiguredPlatform = true;
    if (_isSupportedPlatform) _configureWebView();
  }

  Future<void> _configureWebView() async {
    try {
      final controller = WebViewController();
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(khanBackground);
      await controller.addJavaScriptChannel(
        'YakoutBridge',
        onMessageReceived: _handleJavaScriptMessage,
      );
      await controller.setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _isLoading = true;
              _errorMessage = null;
            });
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame == false) return;
            _showError(error.description);
          },
        ),
      );
      await controller.loadHtmlString(
        _botpressEmbedHtml,
        baseUrl: 'https://vdk-viber-runtime-prod.bot.botpress.host',
      );
      if (!mounted) return;
      setState(() => _controller = controller);
    } catch (error) {
      debugPrint('Yakout WebView setup failed: $error');
      _showError();
    }
  }

  void _handleJavaScriptMessage(JavaScriptMessage message) {
    if (!mounted) return;
    setState(() {
      if (message.message == 'ready') {
        _isLoading = false;
        _errorMessage = null;
      } else {
        _errorMessage = 'Yakout could not connect. Check your internet connection and try again.';
        _isLoading = false;
      }
    });
  }

  void _showError([Object? error]) {
    if (!mounted) return;
    if (error != null) debugPrint('Yakout WebView error: $error');
    setState(() {
      _errorMessage = 'Yakout could not load. Check your internet connection and try again.';
      _isLoading = false;
    });
  }

  Future<void> _retry() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final controller = _controller;
    if (controller == null) {
      await _configureWebView();
      return;
    }
    try {
      await controller.reload();
    } catch (error) {
      _showError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isSupportedPlatform) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'Yakout chat is available on Android and iOS.',
            textAlign: TextAlign.center,
            style: TextStyle(color: khanSecondaryDark),
          ),
        ),
      );
    }

    final controller = _controller;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (controller != null) WebViewWidget(controller: controller),
        if (_isLoading && _errorMessage == null)
          const ColoredBox(
            color: khanBackground,
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: khanGold),
                  SizedBox(height: 14),
                  Text('Connecting to Yakout...'),
                ],
              ),
            ),
          ),
        if (_errorMessage case final message?)
          ColoredBox(
            color: khanBackground,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.cloud_off_outlined,
                      color: khanGold,
                      size: 42,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      message,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: khanSecondaryDark),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _retry,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Try again'),
                      style: FilledButton.styleFrom(
                        backgroundColor: khanDark,
                        foregroundColor: khanGold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}

const _botpressEmbedHtml = r'''
<!DOCTYPE html>
<html>
  <head>
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <link rel="stylesheet" href="https://vdk-viber-runtime-prod.bot.botpress.host/edge/webchat.css" />
    <script src="https://vdk-viber-runtime-prod.bot.botpress.host/edge/webchat.js"></script>
    <style>
      html, body {
        width: 100%;
        height: 100%;
        margin: 0;
        overflow: hidden;
        background: #FFFCF2;
      }
    </style>
  </head>
  <body>
    <script>
      fetch("https://vdk-viber-runtime-prod.bot.botpress.host/edge/bots/d167bc1b-6f6d-4338-8a5c-eba5154d076e/config")
        .then((response) => {
          if (!response.ok) throw new Error("Yakout configuration request failed");
          return response.json();
        })
        .then(async ({ webchat }) => {
          await VdkEdgeWebchat.mount(
            {
              ...webchat,
              botName: "Yakout",
              mode: "bubble",
              baseUrl: "https://vdk-viber-runtime-prod.bot.botpress.host",
              botId: "d167bc1b-6f6d-4338-8a5c-eba5154d076e"
            },
            ({ setPresentationMode }) => setPresentationMode("bubble")
          );
          YakoutBridge.postMessage("ready");
        })
        .catch((error) => {
          console.error("Yakout Webchat failed to initialize.", error);
          YakoutBridge.postMessage("error");
        });
    </script>
  </body>
</html>
''';
