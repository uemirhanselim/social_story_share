import 'dart:io';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:social_story_share/social_story_share.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'social_story_share',
      theme: ThemeData(colorSchemeSeed: const Color(0xFF623EDC)),
      home: const DemoPage(),
    );
  }
}

class DemoPage extends StatefulWidget {
  const DemoPage({super.key});

  @override
  State<DemoPage> createState() => _DemoPageState();
}

class _DemoPageState extends State<DemoPage> {
  // Replace with your own Meta/Facebook App ID.
  static const _appId = '000000000000000';
  static const _link = 'https://pub.dev/packages/social_story_share';

  String _status = 'Tap something to share.';
  Set<SocialApp> _installed = {};
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refreshInstalled();
  }

  Future<void> _refreshInstalled() async {
    final installed = await SocialStoryShare.installedApps();
    if (mounted) setState(() => _installed = installed);
  }

  Future<void> _run(String label, Future<ShareResult> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = '$label…';
    });
    try {
      final result = await action();
      if (mounted) setState(() => _status = '$label: ${result.name}');
    } catch (e) {
      if (mounted) setState(() => _status = '$label failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// Draws a 1080x1920 gradient (or a smaller sticker) into a temp PNG, so the
  /// example needs no bundled assets.
  Future<String> _renderPng(String name, Size size, List<Color> colors) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final rect = Offset.zero & size;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(size.shortestSide * .08)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: colors,
        ).createShader(rect),
    );
    final image = await recorder.endRecording().toImage(
      size.width.toInt(),
      size.height.toInt(),
    );
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();

    final file = File('${Directory.systemTemp.path}/$name.png');
    await file.writeAsBytes(data!.buffer.asUint8List());
    return file.path;
  }

  Future<String> _background() => _renderPng(
    'sss_background',
    const Size(1080, 1920),
    const [Color(0xFF623EDC), Color(0xFF2B1876)],
  );

  Future<String> _sticker() => _renderPng(
    'sss_sticker',
    const Size(640, 640),
    const [Color(0xFFFFB347), Color(0xFFFF5E62)],
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('social_story_share')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    if (_busy)
                      const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    else
                      const Icon(Icons.info_outline),
                    const SizedBox(width: 12),
                    Expanded(child: Text(_status)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Installed: ${_installed.isEmpty ? 'none of the supported apps' : _installed.map((a) => a.name).join(', ')}',
              style: theme.textTheme.bodySmall,
            ),
            _Section('Stories', [
              _Action('Instagram Story · background', () async {
                final path = await _background();
                return SocialStoryShare.shareToInstagramStory(
                  appId: _appId,
                  backgroundImagePath: path,
                  contentUrl: _link,
                );
              }, _run),
              _Action('Instagram Story · sticker + gradient', () async {
                final path = await _sticker();
                return SocialStoryShare.shareToInstagramStory(
                  appId: _appId,
                  stickerImagePath: path,
                  backgroundTopColor: const Color(0xFF00C6FB),
                  backgroundBottomColor: const Color(0xFF005BEA),
                );
              }, _run),
              _Action('Facebook Story', () async {
                final path = await _background();
                return SocialStoryShare.shareToFacebookStory(
                  appId: _appId,
                  backgroundImagePath: path,
                );
              }, _run),
            ]),
            _Section('Direct to an app', [
              _Action(
                'WhatsApp',
                () => SocialStoryShare.shareToWhatsApp(
                  text: 'Hello from social_story_share! $_link',
                ),
                _run,
              ),
              _Action(
                'Telegram',
                () => SocialStoryShare.shareToTelegram(
                  text: 'Hello from social_story_share!',
                  url: _link,
                ),
                _run,
              ),
              _Action(
                'X',
                () => SocialStoryShare.shareToTwitter(
                  text: 'Sharing from Flutter',
                  url: _link,
                  hashtags: ['flutter'],
                ),
                _run,
              ),
              _Action(
                'SMS',
                () => SocialStoryShare.shareToSms(
                  text: 'Hello from social_story_share!',
                  url: _link,
                ),
                _run,
              ),
            ]),
            _Section('Everything else', [
              _Action('System share sheet', () async {
                final path = await _background();
                return SocialStoryShare.shareToSystem(
                  text: _link,
                  imagePath: path,
                );
              }, _run),
              _Action('Copy link to clipboard', () async {
                await SocialStoryShare.copyToClipboard(text: _link);
                return ShareResult.success;
              }, _run),
            ]),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.actions);

  final String title;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          ...actions,
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.label, this.action, this.run);

  final String label;
  final Future<ShareResult> Function() action;
  final Future<void> Function(String, Future<ShareResult> Function()) run;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FilledButton.tonal(
        onPressed: () => run(label, action),
        child: Text(label),
      ),
    );
  }
}
