/// A social app that can be targeted for sharing or availability checks.
enum SocialApp {
  instagram,
  facebook,
  whatsapp,
  telegram,
  twitter;

  /// Wire value sent to the native side.
  String get id => name;
}

/// Outcome of a share attempt.
enum ShareResult {
  /// The target app was opened with the content. For the share sheet: the
  /// user picked an app.
  success,

  /// The user closed the share sheet without picking anything. Only returned
  /// by [SocialStoryShare.shareToSystem] and
  /// [SocialStoryShare.shareToSystemWithResult].
  dismissed,

  /// The target app is not installed on the device.
  appNotInstalled,

  /// Nothing to share was provided (e.g. no story asset, or empty text).
  missingContent,

  /// The share failed for another reason (unreadable file, native error, ...).
  error;

  /// Maps the native string result to an enum value.
  static ShareResult fromName(String? value) {
    return ShareResult.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ShareResult.error,
    );
  }
}

/// What happened to a native share sheet.
class ShareSheetResult {
  const ShareSheetResult(this.result, {this.app});

  /// Builds a result from the map the native side sends back.
  factory ShareSheetResult.fromNative(Object? raw) {
    if (raw is Map) {
      return ShareSheetResult(
        ShareResult.fromName(raw['result'] as String?),
        app: raw['app'] as String?,
      );
    }
    return ShareSheetResult(ShareResult.fromName(raw as String?));
  }

  /// [ShareResult.success] when the user picked a target,
  /// [ShareResult.dismissed] when they closed the sheet.
  final ShareResult result;

  /// The target the user picked, as the platform names it:
  ///
  /// * Android: the package name, e.g. `com.whatsapp`.
  /// * iOS: the activity type, e.g. `net.whatsapp.WhatsApp.ShareExtension` or
  ///   `com.apple.UIKit.activity.CopyToPasteboard`.
  ///
  /// `null` when the sheet was dismissed or the platform didn't say.
  final String? app;

  @override
  bool operator ==(Object other) =>
      other is ShareSheetResult && other.result == result && other.app == app;

  @override
  int get hashCode => Object.hash(result, app);

  @override
  String toString() => 'ShareSheetResult(${result.name}, app: $app)';
}
