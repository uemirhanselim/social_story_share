import 'dart:typed_data';

import 'package:flutter/widgets.dart';

import 'social_story_share_platform_interface.dart';
import 'src/capture.dart';
import 'src/models.dart';

export 'src/models.dart';

/// Native sharing to Instagram, Facebook, WhatsApp, Telegram, X/Twitter and SMS:
/// Stories, Reels, direct text/link sharing, the share sheet and the clipboard.
/// Swift Package Manager compatible (no CocoaPods required).
class SocialStoryShare {
  const SocialStoryShare();

  static SocialStorySharePlatform get _platform =>
      SocialStorySharePlatform.instance;

  // ---------------------------------------------------------------------------
  // Stories
  // ---------------------------------------------------------------------------

  /// Shares a story to Instagram.
  ///
  /// [appId] is your Meta/Facebook App ID (`source_application`). The story can
  /// be a full-screen [backgroundImagePath]/[backgroundVideoPath], an optional
  /// [stickerImagePath] overlay, gradient [backgroundTopColor]/
  /// [backgroundBottomColor] (used when no background asset is given) and a
  /// [contentUrl] the sticker links back to.
  static Future<ShareResult> shareToInstagramStory({
    required String appId,
    String? backgroundImagePath,
    String? backgroundVideoPath,
    String? stickerImagePath,
    Color? backgroundTopColor,
    Color? backgroundBottomColor,
    String? contentUrl,
  }) {
    return _platform.shareToStory(
      platform: SocialApp.instagram.id,
      appId: appId,
      backgroundImagePath: backgroundImagePath,
      backgroundVideoPath: backgroundVideoPath,
      stickerImagePath: stickerImagePath,
      backgroundTopColorHex: _toHex(backgroundTopColor),
      backgroundBottomColorHex: _toHex(backgroundBottomColor),
      contentUrl: contentUrl,
    );
  }

  /// Shares a story to Facebook. See [shareToInstagramStory] for the parameters.
  static Future<ShareResult> shareToFacebookStory({
    required String appId,
    String? backgroundImagePath,
    String? backgroundVideoPath,
    String? stickerImagePath,
    Color? backgroundTopColor,
    Color? backgroundBottomColor,
    String? contentUrl,
  }) {
    return _platform.shareToStory(
      platform: SocialApp.facebook.id,
      appId: appId,
      backgroundImagePath: backgroundImagePath,
      backgroundVideoPath: backgroundVideoPath,
      stickerImagePath: stickerImagePath,
      backgroundTopColorHex: _toHex(backgroundTopColor),
      backgroundBottomColorHex: _toHex(backgroundBottomColor),
      contentUrl: contentUrl,
    );
  }

  // ---------------------------------------------------------------------------
  // Reels
  // ---------------------------------------------------------------------------

  /// Opens Instagram's Reels composer with the video at [videoPath] and an
  /// optional [stickerImagePath] on top.
  ///
  /// [appId] is your Meta/Facebook App ID. Use a 9:16 MP4 (H.264); the user
  /// can still trim and edit it in Instagram before posting.
  static Future<ShareResult> shareToInstagramReels({
    required String appId,
    required String videoPath,
    String? stickerImagePath,
  }) {
    return _platform.shareToReels(
      platform: SocialApp.instagram.id,
      appId: appId,
      videoPath: videoPath,
      stickerImagePath: stickerImagePath,
    );
  }

  /// Opens Facebook's Reels composer. See [shareToInstagramReels].
  static Future<ShareResult> shareToFacebookReels({
    required String appId,
    required String videoPath,
    String? stickerImagePath,
  }) {
    return _platform.shareToReels(
      platform: SocialApp.facebook.id,
      appId: appId,
      videoPath: videoPath,
      stickerImagePath: stickerImagePath,
    );
  }

  // ---------------------------------------------------------------------------
  // Direct text / link sharing
  // ---------------------------------------------------------------------------

  /// Opens WhatsApp with [text] prefilled. If [phone] (international format,
  /// digits only) is given, opens the chat with that contact.
  static Future<ShareResult> shareToWhatsApp({
    required String text,
    String? phone,
  }) {
    return _platform.shareText(target: 'whatsapp', text: text, phone: phone);
  }

  /// Opens Telegram with [text] (and optional [url]) prefilled.
  static Future<ShareResult> shareToTelegram({
    required String text,
    String? url,
  }) {
    return _platform.shareText(target: 'telegram', text: text, url: url);
  }

  /// Opens the X/Twitter composer with [text], optional [url] and [hashtags]
  /// (without the leading `#`).
  static Future<ShareResult> shareToTwitter({
    required String text,
    String? url,
    List<String>? hashtags,
  }) {
    return _platform.shareText(
      target: 'twitter',
      text: text,
      url: url,
      hashtags: hashtags,
    );
  }

  /// Opens the SMS composer with [text] (and optional [url]) prefilled,
  /// optionally addressed to [recipients].
  static Future<ShareResult> shareToSms({
    required String text,
    String? url,
    List<String>? recipients,
  }) {
    return _platform.shareText(
      target: 'sms',
      text: text,
      url: url,
      recipients: recipients,
    );
  }

  /// Opens the native OS share sheet with [text] and/or the image at
  /// [imagePath], letting the user pick any target app.
  ///
  /// Completes when the sheet goes away: [ShareResult.success] if the user
  /// picked a target, [ShareResult.dismissed] if they closed it. Use
  /// [shareToSystemWithResult] to also learn which app they picked.
  static Future<ShareResult> shareToSystem({
    String? text,
    String? imagePath,
  }) async {
    final outcome = await _platform.shareToSystem(
      text: text,
      imagePath: imagePath,
    );
    return outcome.result;
  }

  /// Like [shareToSystem], but also tells you where the content went, e.g.
  /// `com.whatsapp` on Android or `net.whatsapp.WhatsApp.ShareExtension` on
  /// iOS. Handy for analytics.
  ///
  /// On Android the future completes when the user comes back to your app.
  static Future<ShareSheetResult> shareToSystemWithResult({
    String? text,
    String? imagePath,
  }) {
    return _platform.shareToSystem(text: text, imagePath: imagePath);
  }

  // ---------------------------------------------------------------------------
  // Clipboard & availability
  // ---------------------------------------------------------------------------

  /// Copies [text] and/or the image at [imagePath] to the system clipboard.
  static Future<void> copyToClipboard({String? text, String? imagePath}) {
    return _platform.copyToClipboard(text: text, imagePath: imagePath);
  }

  /// Whether the given [app] is installed.
  static Future<bool> isInstalled(SocialApp app) =>
      _platform.isInstalled(app.id);

  /// The subset of [SocialApp]s currently installed on the device.
  static Future<Set<SocialApp>> installedApps() async {
    final checks = await Future.wait(
      SocialApp.values.map((app) async => (app, await isInstalled(app))),
    );
    return {
      for (final (app, installed) in checks)
        if (installed) app,
    };
  }

  // ---------------------------------------------------------------------------
  // Story images from widgets
  // ---------------------------------------------------------------------------

  /// Draws [widget] into a PNG file and returns its path, ready for
  /// `backgroundImagePath`, `stickerImagePath` or `imagePath`.
  ///
  /// The widget doesn't have to be on screen. It is laid out at [size] logical
  /// pixels and rendered at [pixelRatio], so the defaults give a 1080x1920
  /// story background. For a sticker, pass a smaller size such as
  /// `Size(300, 300)`.
  ///
  /// Pass a [context] to reuse your app's theme, fonts and text direction.
  /// If the widget shows network or asset images, precache them first
  /// (`precacheImage`) or raise [delay] so they have time to load.
  static Future<String> captureWidget(
    Widget widget, {
    Size size = const Size(360, 640),
    double pixelRatio = 3,
    BuildContext? context,
    Duration delay = const Duration(milliseconds: 100),
    String? fileName,
  }) async {
    final bytes = await captureWidgetAsBytes(
      widget,
      size: size,
      pixelRatio: pixelRatio,
      context: context,
      delay: delay,
    );
    return writeTempPng(bytes, fileName: fileName);
  }

  /// Same as [captureWidget], but returns the PNG bytes instead of a file.
  static Future<Uint8List> captureWidgetAsBytes(
    Widget widget, {
    Size size = const Size(360, 640),
    double pixelRatio = 3,
    BuildContext? context,
    Duration delay = const Duration(milliseconds: 100),
  }) {
    return renderWidgetToPng(
      widget,
      size: size,
      pixelRatio: pixelRatio,
      context: context,
      delay: delay,
    );
  }

  /// Saves what a [RepaintBoundary] on screen currently shows to a PNG and
  /// returns its path. Give the boundary a [GlobalKey] and pass it here.
  ///
  /// [pixelRatio] defaults to the device's, so the image is as sharp as the
  /// screen.
  static Future<String> captureBoundary(
    GlobalKey boundaryKey, {
    double? pixelRatio,
    String? fileName,
  }) async {
    final bytes = await renderBoundaryToPng(
      boundaryKey,
      pixelRatio: pixelRatio,
    );
    return writeTempPng(bytes, fileName: fileName);
  }

  /// Converts a [Color] to a 6-digit `#RRGGBB` hex string (alpha is dropped, as
  /// the Stories APIs treat background colors as opaque).
  static String? _toHex(Color? color) {
    if (color == null) return null;
    int channel(double v) => (v * 255.0).round().clamp(0, 255);
    final r = channel(color.r).toRadixString(16).padLeft(2, '0');
    final g = channel(color.g).toRadixString(16).padLeft(2, '0');
    final b = channel(color.b).toRadixString(16).padLeft(2, '0');
    return '#$r$g$b'.toUpperCase();
  }
}
