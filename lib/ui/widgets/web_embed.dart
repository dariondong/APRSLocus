import 'package:flutter/foundation.dart'
    show kIsWeb, defaultTargetPlatform, TargetPlatform;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../theme/theme.dart';
import 'common_widgets.dart';

bool get webEmbedSupported =>
    !kIsWeb &&
    (defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS);

class WebEmbed extends StatelessWidget {
  final String url;

  final String? html;
  final double height;

  final double radius;

  final void Function(WebViewController controller)? onCreated;

  const WebEmbed({
    super.key,
    required this.url,
    this.html,
    this.height = 220,
    this.radius = 12,
    this.onCreated,
  });

  @override
  Widget build(BuildContext context) {
    if (!webEmbedSupported) return _FallbackCard(url: url, height: height);
    return _MobileEmbed(
      url: url,
      html: html,
      height: height,
      radius: radius,
      onCreated: onCreated,
    );
  }
}

class _EmbedFrame extends StatelessWidget {
  final Widget child;
  final double height;
  final double radius;
  const _EmbedFrame({
    required this.child,
    required this.height,
    this.radius = 12,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(width: double.infinity, height: height, child: child),
    );
  }
}

class _MobileEmbed extends StatefulWidget {
  final String url;
  final String? html;
  final double height;
  final double radius;
  final void Function(WebViewController controller)? onCreated;
  const _MobileEmbed({
    required this.url,
    this.html,
    required this.height,
    this.radius = 12,
    this.onCreated,
  });

  @override
  State<_MobileEmbed> createState() => _MobileEmbedState();
}

class _MobileEmbedState extends State<_MobileEmbed> {
  late final WebViewController _controller;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(C.bgSoft)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (mounted) setState(() => _loading = true);
          },
          onPageFinished: (_) {
            if (mounted) setState(() => _loading = false);
          },
        ),
      );
    widget.onCreated?.call(_controller);
    final html = widget.html;
    if (html != null) {
      _controller.loadHtmlString(html, baseUrl: 'https://theez.top/');
    } else {
      _controller.loadRequest(Uri.parse(widget.url));
    }
  }

  @override
  Widget build(BuildContext context) {
    return _EmbedFrame(
      height: widget.height,
      radius: widget.radius,
      child: Stack(
        children: [
          WebViewWidget(controller: _controller),
          if (_loading)
            Positioned.fill(
              child: ColoredBox(
                color: C.bgSoft,
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: C.blue,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _FallbackCard extends StatelessWidget {
  final String url;
  final double height;
  const _FallbackCard({required this.url, required this.height});

  Future<void> _open() async {
    try {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: height,
      decoration: BoxDecoration(
        color: C.bgSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: C.border),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.ondemand_video_rounded, size: 34, color: C.grey),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              S.of(context).openInBrowser,
              textAlign: TextAlign.center,
              style: ts(11, c: C.grey),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: C.blue,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
            ),
            onPressed: _open,
            icon: const Icon(Icons.open_in_new_rounded, size: 16),
            label: Text(S.of(context).openInBrowser, style: ts(12, w: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
