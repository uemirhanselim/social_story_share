import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:social_story_share/social_story_share.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF623EDC);
    return MaterialApp(
      title: 'social_story_share',
      theme: ThemeData(colorSchemeSeed: seed),
      darkTheme: ThemeData(colorSchemeSeed: seed, brightness: Brightness.dark),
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
  // Your Meta/Facebook App ID. Run with:
  //   flutter run --dart-define=META_APP_ID=1234567890
  static const _appId = String.fromEnvironment(
    'META_APP_ID',
    defaultValue: '000000000000000',
  );
  static const _hasAppId = _appId != '000000000000000';
  static const _link = 'https://pub.dev/packages/social_story_share';

  String _status = 'Tap something to share.';
  Set<SocialApp> _installed = {};
  bool _busy = false;
  String? _videoPath;

  @override
  void initState() {
    super.initState();
    _refreshInstalled();
  }

  Future<void> _refreshInstalled() async {
    final installed = await SocialStoryShare.installedApps();
    if (mounted) setState(() => _installed = installed);
  }

  /// Runs one share action at a time and shows what it returned.
  Future<void> _run(String label, Future<String> Function() action) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _status = '$label…';
    });
    try {
      final outcome = await action();
      if (mounted) setState(() => _status = '$label: $outcome');
    } catch (e) {
      if (mounted) setState(() => _status = '$label failed: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The story card below, rendered to a 1080x1920 PNG.
  Future<String> _storyImage() => SocialStoryShare.captureWidget(
    const _StoryCard(),
    context: context,
    fileName: 'story_card',
  );

  /// A small sticker, rendered from a widget as well.
  Future<String> _stickerImage() => SocialStoryShare.captureWidget(
    const _ScoreSticker(),
    size: const Size(240, 120),
    context: context,
    fileName: 'score_sticker',
  );

  /// Copies the bundled sample video out of the assets once.
  Future<String> _sampleVideo() async {
    if (_videoPath case final path?) return path;
    final data = await rootBundle.load('assets/sample_reel.mp4');
    final file = File('${Directory.systemTemp.path}/sample_reel.mp4');
    await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
    return _videoPath = file.path;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final installed = _installed.isEmpty
        ? 'none of the supported apps'
        : _installed.map((a) => a.name).join(', ');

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
            Text('Installed: $installed', style: theme.textTheme.bodySmall),
            if (!_hasAppId) ...[
              const SizedBox(height: 4),
              Text(
                'No Meta App ID set, so Instagram and Facebook will refuse '
                'Stories and Reels. Run with --dart-define=META_APP_ID=<id>.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
            _Section(
              'Story image from a widget',
              subtitle:
                  'This card is a normal widget. captureWidget turns it into '
                  'the 1080x1920 PNG the buttons below share.',
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: const SizedBox(
                      height: 260,
                      child: AspectRatio(
                        aspectRatio: 9 / 16,
                        child: FittedBox(
                          child: SizedBox(
                            width: 360,
                            height: 640,
                            child: _StoryCard(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            _Section(
              'Stories',
              children: [
                _Action(
                  'Instagram Story',
                  () async => (await SocialStoryShare.shareToInstagramStory(
                    appId: _appId,
                    backgroundImagePath: await _storyImage(),
                    contentUrl: _link,
                  )).name,
                  _run,
                ),
                _Action(
                  'Instagram Story · sticker on a gradient',
                  () async => (await SocialStoryShare.shareToInstagramStory(
                    appId: _appId,
                    stickerImagePath: await _stickerImage(),
                    backgroundTopColor: const Color(0xFF623EDC),
                    backgroundBottomColor: const Color(0xFFFF7A59),
                  )).name,
                  _run,
                ),
                _Action(
                  'Facebook Story',
                  () async => (await SocialStoryShare.shareToFacebookStory(
                    appId: _appId,
                    backgroundImagePath: await _storyImage(),
                  )).name,
                  _run,
                ),
              ],
            ),
            _Section(
              'Reels',
              subtitle: 'Shares a 6 second sample video bundled with the app.',
              children: [
                _Action(
                  'Instagram Reels',
                  () async => (await SocialStoryShare.shareToInstagramReels(
                    appId: _appId,
                    videoPath: await _sampleVideo(),
                  )).name,
                  _run,
                ),
                _Action(
                  'Instagram Reels · with sticker',
                  () async => (await SocialStoryShare.shareToInstagramReels(
                    appId: _appId,
                    videoPath: await _sampleVideo(),
                    stickerImagePath: await _stickerImage(),
                  )).name,
                  _run,
                ),
                _Action(
                  'Facebook Reels',
                  () async => (await SocialStoryShare.shareToFacebookReels(
                    appId: _appId,
                    videoPath: await _sampleVideo(),
                  )).name,
                  _run,
                ),
              ],
            ),
            _Section(
              'Direct to an app',
              children: [
                _Action(
                  'WhatsApp',
                  () async => (await SocialStoryShare.shareToWhatsApp(
                    text: 'Hello from social_story_share! $_link',
                  )).name,
                  _run,
                ),
                _Action(
                  'Telegram',
                  () async => (await SocialStoryShare.shareToTelegram(
                    text: 'Hello from social_story_share!',
                    url: _link,
                  )).name,
                  _run,
                ),
                _Action(
                  'X',
                  () async => (await SocialStoryShare.shareToTwitter(
                    text: 'Sharing from Flutter',
                    url: _link,
                    hashtags: ['flutter'],
                  )).name,
                  _run,
                ),
                _Action(
                  'SMS',
                  () async => (await SocialStoryShare.shareToSms(
                    text: 'Hello from social_story_share!',
                    url: _link,
                  )).name,
                  _run,
                ),
              ],
            ),
            _Section(
              'Everything else',
              children: [
                _Action('Share sheet · tells you the app', () async {
                  final outcome =
                      await SocialStoryShare.shareToSystemWithResult(
                        text: _link,
                        imagePath: await _storyImage(),
                      );
                  final app = outcome.app;
                  return app == null
                      ? outcome.result.name
                      : '${outcome.result.name} → $app';
                }, _run),
                _Action('Copy link to clipboard', () async {
                  await SocialStoryShare.copyToClipboard(text: _link);
                  return 'copied';
                }, _run),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// A story-sized card (360x640 logical pixels, 1080x1920 when captured).
class _StoryCard extends StatelessWidget {
  const _StoryCard();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF623EDC), Color(0xFF2B1876)],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'SUNDAY LEAGUE',
              style: TextStyle(
                color: Color(0xB3FFFFFF),
                fontSize: 14,
                letterSpacing: 3,
              ),
            ),
            SizedBox(height: 16),
            Text(
              '6–4',
              style: TextStyle(
                color: Colors.white,
                fontSize: 96,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              'Match won',
              style: TextStyle(
                color: Colors.white,
                fontSize: 28,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(height: 28),
            DecoratedBox(
              decoration: BoxDecoration(
                color: Color(0x2EFFFFFF),
                borderRadius: BorderRadius.all(Radius.circular(999)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: Text(
                  'Shared with social_story_share',
                  style: TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A small sticker that sits on top of a story or a reel.
class _ScoreSticker extends StatelessWidget {
  const _ScoreSticker();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: Center(
        child: Text(
          '6–4 · Match won',
          style: TextStyle(
            color: Color(0xFF2B1876),
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, {this.subtitle, required this.children});

  final String title;
  final String? subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: theme.textTheme.titleMedium),
          if (subtitle case final text?) ...[
            const SizedBox(height: 2),
            Text(text, style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action(this.label, this.action, this.run);

  final String label;
  final Future<String> Function() action;
  final Future<void> Function(String, Future<String> Function()) run;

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
