import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';
import 'package:social_story_share/social_story_share.dart';
import 'package:social_story_share/social_story_share_method_channel.dart';
import 'package:social_story_share/social_story_share_platform_interface.dart';

class MockSocialStorySharePlatform
    with MockPlatformInterfaceMixin
    implements SocialStorySharePlatform {
  Map<String, dynamic>? lastCall;
  final Set<String> installed = {};
  ShareSheetResult sheetResult = const ShareSheetResult(ShareResult.success);

  @override
  Future<ShareResult> shareToStory({
    required String platform,
    required String appId,
    String? backgroundImagePath,
    String? backgroundVideoPath,
    String? stickerImagePath,
    String? backgroundTopColorHex,
    String? backgroundBottomColorHex,
    String? contentUrl,
  }) async {
    lastCall = {
      'method': 'shareToStory',
      'platform': platform,
      'appId': appId,
      'backgroundTopColorHex': backgroundTopColorHex,
      'backgroundBottomColorHex': backgroundBottomColorHex,
    };
    return ShareResult.success;
  }

  @override
  Future<ShareResult> shareToReels({
    required String platform,
    required String appId,
    required String videoPath,
    String? stickerImagePath,
  }) async {
    lastCall = {
      'method': 'shareToReels',
      'platform': platform,
      'appId': appId,
      'videoPath': videoPath,
      'stickerImagePath': stickerImagePath,
    };
    return ShareResult.success;
  }

  @override
  Future<ShareResult> shareText({
    required String target,
    required String text,
    String? url,
    String? phone,
    List<String>? hashtags,
    List<String>? recipients,
  }) async {
    lastCall = {
      'method': 'shareText',
      'target': target,
      'text': text,
      'url': url,
      'phone': phone,
      'hashtags': hashtags,
    };
    return ShareResult.success;
  }

  @override
  Future<ShareSheetResult> shareToSystem({
    String? text,
    String? imagePath,
  }) async {
    lastCall = {
      'method': 'shareToSystem',
      'text': text,
      'imagePath': imagePath,
    };
    return sheetResult;
  }

  @override
  Future<void> copyToClipboard({String? text, String? imagePath}) async {
    lastCall = {
      'method': 'copyToClipboard',
      'text': text,
      'imagePath': imagePath,
    };
  }

  @override
  Future<bool> isInstalled(String app) async => installed.contains(app);
}

void main() {
  final initialPlatform = SocialStorySharePlatform.instance;

  test('$MethodChannelSocialStoryShare is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelSocialStoryShare>());
  });

  test('shareToInstagramStory routes to the instagram platform', () async {
    final fake = MockSocialStorySharePlatform();
    SocialStorySharePlatform.instance = fake;

    final result = await SocialStoryShare.shareToInstagramStory(
      appId: '123',
      backgroundImagePath: '/tmp/story.png',
      backgroundTopColor: const Color(0xFF623EDC),
      backgroundBottomColor: const Color(0xFF2B1876),
    );

    expect(result, ShareResult.success);
    expect(fake.lastCall!['method'], 'shareToStory');
    expect(fake.lastCall!['platform'], 'instagram');
    expect(fake.lastCall!['backgroundTopColorHex'], '#623EDC');
    expect(fake.lastCall!['backgroundBottomColorHex'], '#2B1876');
  });

  test('shareToWhatsApp routes through shareText', () async {
    final fake = MockSocialStorySharePlatform();
    SocialStorySharePlatform.instance = fake;

    await SocialStoryShare.shareToWhatsApp(text: 'hi', phone: '905551112233');

    expect(fake.lastCall!['method'], 'shareText');
    expect(fake.lastCall!['target'], 'whatsapp');
    expect(fake.lastCall!['text'], 'hi');
    expect(fake.lastCall!['phone'], '905551112233');
  });

  test('shareToSystem forwards text and image', () async {
    final fake = MockSocialStorySharePlatform();
    SocialStorySharePlatform.instance = fake;

    await SocialStoryShare.shareToSystem(text: 'hi', imagePath: '/tmp/a.png');

    expect(fake.lastCall!['method'], 'shareToSystem');
    expect(fake.lastCall!['text'], 'hi');
    expect(fake.lastCall!['imagePath'], '/tmp/a.png');
  });

  test(
    'shareToInstagramReels and shareToFacebookReels pick the platform',
    () async {
      final fake = MockSocialStorySharePlatform();
      SocialStorySharePlatform.instance = fake;

      await SocialStoryShare.shareToInstagramReels(
        appId: '123',
        videoPath: '/tmp/reel.mp4',
        stickerImagePath: '/tmp/sticker.png',
      );
      expect(fake.lastCall, {
        'method': 'shareToReels',
        'platform': 'instagram',
        'appId': '123',
        'videoPath': '/tmp/reel.mp4',
        'stickerImagePath': '/tmp/sticker.png',
      });

      await SocialStoryShare.shareToFacebookReels(
        appId: '123',
        videoPath: '/tmp/reel.mp4',
      );
      expect(fake.lastCall!['platform'], 'facebook');
      expect(fake.lastCall!['stickerImagePath'], isNull);
    },
  );

  test('shareToSystem reports a dismissed sheet', () async {
    final fake = MockSocialStorySharePlatform()
      ..sheetResult = const ShareSheetResult(ShareResult.dismissed);
    SocialStorySharePlatform.instance = fake;

    expect(
      await SocialStoryShare.shareToSystem(text: 'hi'),
      ShareResult.dismissed,
    );
  });

  test('shareToSystemWithResult tells which app was picked', () async {
    final fake = MockSocialStorySharePlatform()
      ..sheetResult = const ShareSheetResult(
        ShareResult.success,
        app: 'com.whatsapp',
      );
    SocialStorySharePlatform.instance = fake;

    final outcome = await SocialStoryShare.shareToSystemWithResult(text: 'hi');

    expect(outcome.result, ShareResult.success);
    expect(outcome.app, 'com.whatsapp');
  });

  testWidgets('captureWidget renders an off-screen widget to a PNG', (
    tester,
  ) async {
    final path = await tester.runAsync(
      () => SocialStoryShare.captureWidget(
        const ColoredBox(color: Color(0xFF623EDC)),
        size: const Size(36, 64),
        pixelRatio: 2,
        fileName: 'test_capture',
      ),
    );

    final bytes = File(path!).readAsBytesSync();
    expect(path, endsWith('test_capture.png'));
    expect(bytes.sublist(1, 4), 'PNG'.codeUnits);
    expect(_pngSize(bytes), (72, 128));
  });

  testWidgets('captureWidget disposes the widgets it built', (tester) async {
    var disposed = false;
    await tester.runAsync(
      () => SocialStoryShare.captureWidgetAsBytes(
        _DisposeProbe(onDispose: () => disposed = true),
        size: const Size(10, 10),
        pixelRatio: 1,
        delay: Duration.zero,
      ),
    );
    expect(disposed, isTrue);
  });

  testWidgets('captureWidget drops the no-Material warning text style', (
    tester,
  ) async {
    // What MaterialApp hands to text that has no Material above it.
    const warning = TextStyle(
      decoration: TextDecoration.underline,
      decorationStyle: TextDecorationStyle.double,
      decorationColor: Color(0xFFFFFF00),
    );
    late BuildContext outside;
    await tester.pumpWidget(
      DefaultTextStyle(
        style: warning,
        child: Builder(
          builder: (context) {
            outside = context;
            return const SizedBox();
          },
        ),
      ),
    );

    TextStyle? seen;
    await tester.runAsync(
      () => SocialStoryShare.captureWidgetAsBytes(
        Builder(
          builder: (context) {
            seen = DefaultTextStyle.of(context).style;
            return const SizedBox();
          },
        ),
        size: const Size(10, 10),
        pixelRatio: 1,
        context: outside,
        delay: Duration.zero,
      ),
    );

    expect(seen, isNotNull);
    expect(seen!.decoration, isNull);
  });

  testWidgets('captureBoundary saves what is on screen', (tester) async {
    final key = GlobalKey();
    await tester.pumpWidget(
      Center(
        child: RepaintBoundary(
          key: key,
          child: const SizedBox(
            width: 20,
            height: 30,
            child: ColoredBox(color: Color(0xFF00C6FB)),
          ),
        ),
      ),
    );

    final path = await tester.runAsync(
      () => SocialStoryShare.captureBoundary(key, pixelRatio: 3),
    );

    expect(_pngSize(File(path!).readAsBytesSync()), (60, 90));
  });

  test('ShareSheetResult.fromNative reads maps and plain strings', () {
    expect(
      ShareSheetResult.fromNative({'result': 'success', 'app': 'com.whatsapp'}),
      const ShareSheetResult(ShareResult.success, app: 'com.whatsapp'),
    );
    expect(
      ShareSheetResult.fromNative('dismissed'),
      const ShareSheetResult(ShareResult.dismissed),
    );
    expect(ShareSheetResult.fromNative(null).result, ShareResult.error);
  });

  test('installedApps returns only installed apps', () async {
    final fake = MockSocialStorySharePlatform();
    fake.installed.addAll({'instagram', 'whatsapp'});
    SocialStorySharePlatform.instance = fake;

    final apps = await SocialStoryShare.installedApps();

    expect(apps, {SocialApp.instagram, SocialApp.whatsapp});
  });
}

/// Width and height from a PNG's IHDR chunk.
(int, int) _pngSize(List<int> bytes) {
  int read(int offset) =>
      bytes[offset] << 24 |
      bytes[offset + 1] << 16 |
      bytes[offset + 2] << 8 |
      bytes[offset + 3];
  return (read(16), read(20));
}

class _DisposeProbe extends StatefulWidget {
  const _DisposeProbe({required this.onDispose});

  final VoidCallback onDispose;

  @override
  State<_DisposeProbe> createState() => _DisposeProbeState();
}

class _DisposeProbeState extends State<_DisposeProbe> {
  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}
