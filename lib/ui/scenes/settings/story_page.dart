import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../widgets/app_surface.dart';
import '../../theme/theme.dart';
import '../../widgets/web_embed.dart';
import '../../widgets/common_widgets.dart';

const String kStoryUrl = 'https://aprslocus.theez.top/hero.html';

const String kStoryAsset = 'assets/web/hero.html';

Future<bool> storyBundled() async {
  try {
    await rootBundle.load(kStoryAsset);
    return true;
  } catch (_) {
    return false;
  }
}

Future<void> openStoryInBrowser() async {
  try {
    await launchUrl(Uri.parse(kStoryUrl), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

Future<void> openStory(BuildContext context) async {
  if (!webEmbedSupported) {
    await openStoryInBrowser();
    return;
  }
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const StoryPage()),
  );
}

class StoryPage extends StatefulWidget {
  const StoryPage({super.key});

  @override
  State<StoryPage> createState() => _StoryPageState();
}

class _StoryPageState extends State<StoryPage> with WidgetsBindingObserver {
  String? _html;

  bool _ready = false;

  WebViewController? _controller;

  bool _leaving = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _load();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _silence();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _silence();
  }

  Future<void> _load() async {
    String? html;
    if (await storyBundled()) {
      try {
        html = await rootBundle.loadString(kStoryAsset);
      } catch (_) {
        html = null;
      }
    }
    if (!mounted) return;
    setState(() {
      _html = html;
      _ready = true;
    });
  }

  void _exit() {
    if (_leaving) return;
    _leaving = true;
    _silence();
    Navigator.of(context).pop();
    Future<void>.delayed(const Duration(milliseconds: 250), _unload);
  }

  Future<void> _silence() async {
    final c = _controller;
    if (c == null) return;
    try {
      await c
          .runJavaScript(
            'document.querySelectorAll("audio, video").forEach(function (m) {'
            ' try { m.pause(); m.currentTime = 0;'
            ' m.removeAttribute("src"); m.load(); } catch (e) {} });',
          )
          .timeout(const Duration(milliseconds: 500));
    } catch (_) {}
  }

  Future<void> _unload() async {
    final c = _controller;
    if (c == null) return;
    try {
      await c
          .loadRequest(Uri.parse('about:blank'))
          .timeout(const Duration(milliseconds: 500));
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _exit();
      },
      child: Scaffold(
        backgroundColor: C.bg,
        appBar: MaterialAppBar(
          AppBar(
            backgroundColor: C.surfaceFillStrong,
            elevation: 0,
            leading: IconButton(
              icon: Icon(Icons.arrow_back_rounded, color: C.ink, size: 20),
              onPressed: _exit,
            ),
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.auto_awesome_rounded, size: 16, color: C.blue),
                const SizedBox(width: 6),
                Text('APRSlocus', style: ts(16, c: C.ink, w: FontWeight.w700)),
              ],
            ),
            centerTitle: true,
            actions: [
              IconButton(
                tooltip: s.openInBrowser,
                icon: Icon(Icons.open_in_new_rounded, color: C.ink, size: 18),
                onPressed: openStoryInBrowser,
              ),
            ],
          ),
        ),
        body: _ready
            ? WebEmbed(
                url: kStoryUrl,
                html: _html,
                height: double.infinity,
                radius: 0,
                onCreated: (c) => _controller = c,
              )
            : Center(
                child: SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(strokeWidth: 2.2, color: C.blue),
                ),
              ),
      ),
    );
  }
}
