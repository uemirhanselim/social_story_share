## 0.2.3

* X: the composer now opens on `x.com/intent/post` instead of the old twitter.com URL.
* iOS: the privacy manifest (`PrivacyInfo.xcprivacy`) now ships with both the Swift Package
  and the podspec. The plugin collects no data.
* Android: uses the non-deprecated `getPackageInfo` on Android 13+, updates `androidx.core`
  and builds with AGP 9.3 and Kotlin 2.4.
* Example: a button for every feature, moved to `material_ui`, and a widget test that runs.
* CI on GitHub Actions: analyze, test, publish dry run, and example builds for Android and iOS.
* README rewritten, with a quick start and a troubleshooting section.

## 0.2.2

* Documentation: switched the support link to GitHub Sponsors.

## 0.2.1

* Documentation: added a support link to the README.

## 0.2.0

* Added direct text/link sharing: `shareToWhatsApp`, `shareToTelegram`,
  `shareToTwitter` (X) and `shareToSms`.
* Added `shareToSystem` (native OS share sheet with text and/or image).
* Added `copyToClipboard` (text and/or image).
* Generalized availability checks: `isInstalled(SocialApp)` and `installedApps()`.
* Renamed the result enum to `ShareResult` and introduced the `SocialApp` enum.

## 0.1.0

* Initial release.
* Share to Instagram Stories and Facebook Stories on iOS and Android.
* Supports background image, background video, sticker overlay, gradient
  top/bottom colors and an attribution content URL.
* iOS is Swift Package Manager compatible (no CocoaPods required); Android
  bundles its own `FileProvider`.
