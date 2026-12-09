<p align="center">
  <img src="https://raw.githubusercontent.com/uemirhanselim/social_story_share/main/doc/banner.svg" alt="social_story_share: Stories, Reels, WhatsApp, Telegram, X and SMS from Flutter" width="100%">
</p>

<p align="center">
  <a href="https://pub.dev/packages/social_story_share"><img alt="pub version" src="https://img.shields.io/pub/v/social_story_share?style=flat-square&color=623EDC"></a>
  <a href="https://pub.dev/packages/social_story_share/score"><img alt="pub points" src="https://img.shields.io/pub/points/social_story_share?style=flat-square&color=623EDC"></a>
  <a href="https://pub.dev/packages/social_story_share/score"><img alt="monthly downloads" src="https://img.shields.io/pub/dm/social_story_share?style=flat-square&color=623EDC"></a>
  <a href="https://github.com/uemirhanselim/social_story_share"><img alt="Star on GitHub" src="https://img.shields.io/badge/%E2%AD%90%20Star%20on-GitHub-623EDC?style=flat-square&logo=github"></a>
  <a href="https://github.com/uemirhanselim/social_story_share/actions/workflows/ci.yml"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/uemirhanselim/social_story_share/ci.yml?branch=main&style=flat-square&label=CI"></a>
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-623EDC?style=flat-square"></a>
</p>

Share to **Instagram and Facebook Stories and Reels**, **WhatsApp**, **Telegram**, **X** and **SMS** from
Flutter, using the native APIs on iOS and Android. Turn any widget into a story image with one call.
One `await`, a typed result, and no CocoaPods on iOS.

> [!TIP]
> **Does this package save you some time?** A [⭐ on GitHub](https://github.com/uemirhanselim/social_story_share)
> and a 👍 on [pub.dev](https://pub.dev/packages/social_story_share) help other Flutter developers find it,
> and they tell me it's worth adding the next feature.

## Why this package

Story sharing on iOS has long meant pulling in a CocoaPods plugin. `social_story_share` is a
**Swift Package**, so it keeps working on Flutter projects that moved to Swift Package Manager.
A podspec is still included for projects that haven't. On Android it brings its own
`FileProvider` and package-visibility queries, so there is nothing to set up.

It runs in production at [Sporsepeti](https://apps.apple.com/tr/app/sporsepeti-tennis-padel/id1628877345),
a tennis and padel app, where players share their match results as stories.

## Features

- **Instagram and Facebook Stories**: a full-screen background image or video, a sticker on top,
  gradient background colors and a link back to your app.
- **Instagram and Facebook Reels**: open the Reels composer with your video and an optional sticker.
- **Story images from widgets**: `captureWidget` draws any widget, on screen or not, into a
  1080x1920 PNG. Build the card in Flutter, share it as a story.
- **Straight to an app** with the text already filled in: WhatsApp (optionally to a phone number),
  Telegram, X and SMS.
- **The OS share sheet** with text and/or an image, and the result: whether the user shared or
  closed it, and which app they picked.
- **Clipboard**: copy text or an image.
- **Installed apps**: check one app, or get every supported app that's installed.
- A `ShareResult` for every call, so you know when to fall back.

## Quick start

```sh
flutter pub add social_story_share
```

```dart
import 'package:social_story_share/social_story_share.dart';

// Any widget becomes a 1080x1920 story image.
final story = await SocialStoryShare.captureWidget(const MatchCard(), context: context);

final result = await SocialStoryShare.shareToInstagramStory(
  appId: '<YOUR_META_APP_ID>',
  backgroundImagePath: story,
  contentUrl: 'https://example.com/match/42',
);

if (result == ShareResult.appNotInstalled) {
  await SocialStoryShare.shareToSystem(imagePath: story);
}
```

On iOS, add the URL schemes you use to `Info.plist` (see [Setup](#setup)). Android needs nothing.

## Usage

### Stories

```dart
// Gradient background with a sticker on top.
await SocialStoryShare.shareToFacebookStory(
  appId: '<YOUR_META_APP_ID>',
  stickerImagePath: '/path/to/sticker.png',
  backgroundTopColor: const Color(0xFF00C6FB),
  backgroundBottomColor: const Color(0xFF005BEA),
);

// A background video works too.
await SocialStoryShare.shareToInstagramStory(
  appId: '<YOUR_META_APP_ID>',
  backgroundVideoPath: '/path/to/story.mp4',
);
```

| Parameter | What it does |
| :--- | :--- |
| `appId` | Your Meta (Facebook) App ID, sent as `source_application`. Required. |
| `backgroundImagePath` | Full-screen background image. 1080x1920 is the recommended size. |
| `backgroundVideoPath` | Full-screen background video, used when there is no background image. |
| `stickerImagePath` | An image placed on top of the story. |
| `backgroundTopColor` / `backgroundBottomColor` | Gradient colors, used when there is no background image or video. |
| `contentUrl` | The link people see when they tap your sticker. |

Pass at least one of `backgroundImagePath`, `backgroundVideoPath` or `stickerImagePath`.

### Reels

```dart
await SocialStoryShare.shareToInstagramReels(
  appId: '<YOUR_META_APP_ID>',
  videoPath: '/path/to/reel.mp4',
  stickerImagePath: '/path/to/sticker.png', // optional
);

await SocialStoryShare.shareToFacebookReels(
  appId: '<YOUR_META_APP_ID>',
  videoPath: '/path/to/reel.mp4',
);
```

Instagram or Facebook opens its Reels editor with the video, and the user posts it from there.
Use a 9:16 MP4 (H.264). Both calls follow Meta's own sample apps for
[Android](https://github.com/fbsamples/share_to_reels_android) and
[iOS](https://github.com/fbsamples/share_to_reels_ios).

### Story images from widgets

```dart
// A widget that isn't on screen: laid out at 360x640 and saved at 3x, so 1080x1920.
final background = await SocialStoryShare.captureWidget(
  const MatchCard(score: '6–4'),
  context: context, // reuses your theme and fonts
);

// A sticker: pass a smaller size.
final sticker = await SocialStoryShare.captureWidget(
  const ScoreBadge(),
  size: const Size(240, 120),
);

// Or save what's already on screen: wrap it in RepaintBoundary(key: cardKey).
final onScreen = await SocialStoryShare.captureBoundary(cardKey);
```

Each call returns a PNG path you can hand to any share method. `captureWidgetAsBytes` gives you the
bytes instead. If the widget shows network or asset images, `precacheImage` them first, or raise `delay`.

### Straight to an app

```dart
await SocialStoryShare.shareToWhatsApp(text: 'Check this out', phone: '905551112233');
await SocialStoryShare.shareToTelegram(text: 'Check this out', url: 'https://example.com');
await SocialStoryShare.shareToTwitter(text: 'Check this out', url: 'https://example.com', hashtags: ['flutter']);
await SocialStoryShare.shareToSms(text: 'Check this out', recipients: ['905551112233']);
```

`shareToTwitter` opens X's composer. The name stays for backwards compatibility.

The share sheet calls complete when the sheet goes away, not when it opens. `outcome.app` is the
package name on Android (`com.whatsapp`) and the activity type on iOS
(`net.whatsapp.WhatsApp.ShareExtension`). On Android the result arrives when the user comes back to
your app.

### Share sheet, clipboard, installed apps

```dart
await SocialStoryShare.shareToSystem(text: 'Check this out', imagePath: '/path/to/image.png');

// Find out what the user did with the sheet.
final outcome = await SocialStoryShare.shareToSystemWithResult(text: 'Check this out');
if (outcome.result == ShareResult.success) {
  analytics.log('shared', target: outcome.app); // e.g. com.whatsapp on Android
}

await SocialStoryShare.copyToClipboard(text: 'copied', imagePath: '/path/to/image.png');

final hasInstagram = await SocialStoryShare.isInstalled(SocialApp.instagram);
final installed = await SocialStoryShare.installedApps(); // Set<SocialApp>
```

### Results

| `ShareResult` | Meaning |
| :--- | :--- |
| `success` | The target app opened with your content. For the share sheet: the user picked an app. |
| `dismissed` | The user closed the share sheet without sharing. |
| `appNotInstalled` | The target app isn't installed (on iOS, also when its scheme is missing from `Info.plist`). |
| `missingContent` | There was nothing to share. |
| `error` | Something else went wrong, for example a file that couldn't be read. |

## Setup

### iOS

List the schemes you use under `LSApplicationQueriesSchemes` in `ios/Runner/Info.plist`:

```xml
<key>LSApplicationQueriesSchemes</key>
<array>
  <string>instagram-stories</string>
  <string>facebook-stories</string>
  <string>instagram-reels</string>
  <string>facebook-reels</string>
  <string>whatsapp</string>
  <string>tg</string>
  <string>twitter</string>
</array>
```

For Stories and Reels you also need a Meta App ID. You can create one for free at
[developers.facebook.com](https://developers.facebook.com/apps/). No CocoaPods step is needed.

### Android

Nothing to do. The plugin declares its own `FileProvider` and the `<queries>` it needs.
Files can live anywhere your app can read, for example `path_provider`'s temporary directory.

## Troubleshooting

- **Instagram opens, but the story is empty.** Meta ignores shares without a valid App ID.
  Check that `appId` is your real Meta App ID.
- **`appNotInstalled` on iOS while the app is installed.** The scheme is missing from
  `LSApplicationQueriesSchemes`.
- **Reels returns `appNotInstalled` on Android while the app is installed.** That version of
  Instagram or Facebook can't receive Reels yet. Ask the user to update it.
- **The captured image has red text with yellow underlines.** That's Flutter's "no Material" style.
  `captureWidget` removes it when it comes from `context`, but if your widget sets it itself, wrap
  the widget in a `Material`.
- **Facebook opens and goes back to its home screen.** Facebook Stories need the App ID as well.
  The plugin sends it in both places Facebook reads it from, so check the ID itself.

## How it works

On iOS, assets go on `UIPasteboard` under the `com.instagram.sharedSticker.*` and
`com.facebook.sharedSticker.*` keys, then the `instagram-stories://`, `facebook-stories://`,
`instagram-reels://` or `facebook-reels://` scheme opens. Other targets use their URL schemes, and the
share sheet is a `UIActivityViewController` whose completion handler reports the result.

On Android, Stories use the `com.instagram.share.ADD_TO_STORY` and `com.facebook.stories.ADD_TO_STORY`
intents and Reels use `com.instagram.share.ADD_TO_REEL` and `com.facebook.reels.SHARE_TO_REEL`, with
files exposed through the bundled `FileProvider`. Other targets use `ACTION_SEND`, `ACTION_SENDTO` and
`ACTION_VIEW`. The share sheet is `Intent.createChooser` with a callback that receives the picked app.

`captureWidget` builds the widget in its own render tree, off screen, and encodes it to PNG. No
platform code is involved.

## How it compares

| | social_story_share | social_share | share_plus |
| :--- | :---: | :---: | :---: |
| Instagram Story, background image | ✅ | ✅ | ❌ |
| Instagram Story, background video | ✅ | ❌ | ❌ |
| Instagram Story, sticker + gradient | ✅ | partial | ❌ |
| Facebook Story | ✅ | ✅ | ❌ |
| Instagram and Facebook Reels | ✅ | ❌ | ❌ |
| Widget to story image | ✅ | ❌ | ❌ |
| WhatsApp / Telegram / X / SMS directly | ✅ | ✅ | ❌ |
| OS share sheet (text + image) | ✅ | ✅ | ✅ |
| Share sheet result and picked app | ✅ | ❌ | ✅ |
| Any file type, several files | ❌ | ❌ | ✅ |
| Copy image to clipboard | ✅ | ❌ | ❌ |
| Swift Package Manager | ✅ | ❌ | ✅ |

For general file sharing through the share sheet (several files, any type, desktop and web),
[`share_plus`](https://pub.dev/packages/share_plus) is the better fit. This package covers Stories and
direct-to-app sharing, which `share_plus` doesn't.

## Planned

These are next. [Star the repo](https://github.com/uemirhanselim/social_story_share) to hear when they
land, or open an issue if you need one sooner:

- Images and videos straight to WhatsApp and Telegram (today they get text and links).
- More targets: Threads, LinkedIn, Messenger and Bluesky.
- Pass images as bytes (`Uint8List`) as well as file paths.
- Web and desktop: web intents for X, WhatsApp and Telegram, and the Web Share API.

## Contributing

Found a bug or missing an app? [Open an issue](https://github.com/uemirhanselim/social_story_share/issues).
Pull requests are welcome too: the [example app](example/lib/main.dart) has a button for every feature,
so it's the quickest way to test a change on a device.

## Support

If `social_story_share` helped you ship something:

- ⭐ [Star it on GitHub](https://github.com/uemirhanselim/social_story_share)
- 👍 [Like it on pub.dev](https://pub.dev/packages/social_story_share)
- 💜 [Sponsor on GitHub](https://github.com/sponsors/uemirhanselim)

## License

MIT © [Emirhan Selim Uzun](https://uemirhanselim.github.io)
