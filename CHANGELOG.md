## 0.3.0

New:

* **Reels**: `shareToInstagramReels` and `shareToFacebookReels` open the Reels composer with a
  video and an optional sticker. iOS needs `instagram-reels` / `facebook-reels` in
  `LSApplicationQueriesSchemes`.
* **Story images from widgets**: `captureWidget` renders any widget, on screen or not, to a PNG
  (1080x1920 by default) and returns its path. `captureWidgetAsBytes` returns the bytes and
  `captureBoundary` saves what a `RepaintBoundary` on screen shows.
* **Share sheet result**: `shareToSystemWithResult` tells you whether the user shared or closed the
  sheet, and which app they picked (`ShareSheetResult.app`).

Breaking:

* `shareToSystem` now completes when the sheet closes, not when it opens, and returns
  `ShareResult.dismissed` if the user closed it without sharing.
* `ShareResult` has a new `dismissed` value. A `switch` over it without a default needs a new case.
* `SocialStorySharePlatform.shareToSystem` returns a `ShareSheetResult`, and the platform interface
  has a new `shareToReels` method. This only matters if you implement the platform interface.

Also in this release:

* X: the composer now opens on `x.com/intent/post` instead of the old twitter.com URL.
* iOS: the privacy manifest (`PrivacyInfo.xcprivacy`) now ships with both the Swift Package
  and the podspec. The plugin collects no data.
* Android: uses the non-deprecated `getPackageInfo` on Android 13+ and updates `androidx.core`.
  The build now works in apps on any AGP Flutter supports (9.1.1 and up, including
  `android.newDsl=false`) and with `android.builtInKotlin` on or off.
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
