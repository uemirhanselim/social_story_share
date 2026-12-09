<p align="center">
  <img src="https://raw.githubusercontent.com/uemirhanselim/social_story_share/main/doc/banner.svg" alt="social_story_share: Stories, WhatsApp, Telegram, X and SMS from Flutter" width="100%">
</p>

<p align="center">
  <a href="https://pub.dev/packages/social_story_share"><img alt="pub version" src="https://img.shields.io/pub/v/social_story_share?style=flat-square&color=623EDC"></a>
  <a href="https://pub.dev/packages/social_story_share/score"><img alt="pub points" src="https://img.shields.io/pub/points/social_story_share?style=flat-square&color=623EDC"></a>
  <a href="https://pub.dev/packages/social_story_share/score"><img alt="monthly downloads" src="https://img.shields.io/pub/dm/social_story_share?style=flat-square&color=623EDC"></a>
  <a href="https://github.com/uemirhanselim/social_story_share"><img alt="GitHub stars" src="https://img.shields.io/github/stars/uemirhanselim/social_story_share?style=flat-square&logo=github&color=623EDC"></a>
  <a href="https://github.com/uemirhanselim/social_story_share/actions/workflows/ci.yml"><img alt="CI" src="https://img.shields.io/github/actions/workflow/status/uemirhanselim/social_story_share/ci.yml?branch=main&style=flat-square&label=CI"></a>
  <a href="LICENSE"><img alt="MIT license" src="https://img.shields.io/badge/license-MIT-623EDC?style=flat-square"></a>
</p>

Share to **Instagram and Facebook Stories**, **WhatsApp**, **Telegram**, **X** and **SMS** from Flutter,
using the native APIs on iOS and Android. One `await`, a typed result, and no CocoaPods on iOS.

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
- **Straight to an app** with the text already filled in: WhatsApp (optionally to a phone number),
  Telegram, X and SMS.
- **The OS share sheet** with text and/or an image.
- **Clipboard**: copy text or an image.
- **Installed apps**: check one app, or get every supported app that's installed.
- A `ShareResult` for every call, so you know when to fall back.

## Quick start

```sh
flutter pub add social_story_share
```

```dart
import 'package:social_story_share/social_story_share.dart';

final result = await SocialStoryShare.shareToInstagramStory(
  appId: '<YOUR_META_APP_ID>',
  backgroundImagePath: '/path/to/story.png', // 1080x1920 works best
  contentUrl: 'https://example.com/match/42',
);

if (result == ShareResult.appNotInstalled) {
  await SocialStoryShare.shareToSystem(imagePath: '/path/to/story.png');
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

### Straight to an app

```dart
await SocialStoryShare.shareToWhatsApp(text: 'Check this out', phone: '905551112233');
await SocialStoryShare.shareToTelegram(text: 'Check this out', url: 'https://example.com');
await SocialStoryShare.shareToTwitter(text: 'Check this out', url: 'https://example.com', hashtags: ['flutter']);
await SocialStoryShare.shareToSms(text: 'Check this out', recipients: ['905551112233']);
```

`shareToTwitter` opens X's composer. The name stays for backwards compatibility.

### Share sheet, clipboard, installed apps

```dart
await SocialStoryShare.shareToSystem(text: 'Check this out', imagePath: '/path/to/image.png');

await SocialStoryShare.copyToClipboard(text: 'copied', imagePath: '/path/to/image.png');

final hasInstagram = await SocialStoryShare.isInstalled(SocialApp.instagram);
final installed = await SocialStoryShare.installedApps(); // Set<SocialApp>
```

### Results

| `ShareResult` | Meaning |
| :--- | :--- |
| `success` | The target app opened with your content. |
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
  <string>whatsapp</string>
  <string>tg</string>
  <string>twitter</string>
</array>
```

For Stories you also need a Meta App ID. You can create one for free at
[developers.facebook.com](https://developers.facebook.com/apps/). No CocoaPods step is needed.

### Android

Nothing to do. The plugin declares its own `FileProvider` and the `<queries>` it needs.
Files can live anywhere your app can read, for example `path_provider`'s temporary directory.

## Troubleshooting

- **Instagram opens, but the story is empty.** Meta ignores shares without a valid App ID.
  Check that `appId` is your real Meta App ID.
- **`appNotInstalled` on iOS while the app is installed.** The scheme is missing from
  `LSApplicationQueriesSchemes`.
- **Facebook opens and goes back to its home screen.** Facebook Stories need the App ID as well.
  The plugin sends it in both places Facebook reads it from, so check the ID itself.

## How it works

On iOS, assets go on `UIPasteboard` under the `com.instagram.sharedSticker.*` and
`com.facebook.sharedSticker.*` keys, then the `instagram-stories://` or `facebook-stories://` scheme
opens. Other targets use their URL schemes, and the share sheet is a `UIActivityViewController`.
On Android, Stories use the `com.instagram.share.ADD_TO_STORY` and `com.facebook.stories.ADD_TO_STORY`
intents with files exposed through the bundled `FileProvider`. Other targets use `ACTION_SEND`,
`ACTION_SENDTO` and `ACTION_VIEW`.

## How it compares

| | social_story_share | social_share | share_plus |
| :--- | :---: | :---: | :---: |
| Instagram Story, background image | ✅ | ✅ | ❌ |
| Instagram Story, background video | ✅ | ❌ | ❌ |
| Instagram Story, sticker + gradient | ✅ | partial | ❌ |
| Facebook Story | ✅ | ✅ | ❌ |
| WhatsApp / Telegram / X / SMS directly | ✅ | ✅ | ❌ |
| OS share sheet (text + image) | ✅ | ✅ | ✅ |
| Any file type, several files | ❌ | ❌ | ✅ |
| Copy image to clipboard | ✅ | ❌ | ❌ |
| Swift Package Manager | ✅ | ❌ | ✅ |

For general file sharing through the share sheet (several files, any type, desktop and web),
[`share_plus`](https://pub.dev/packages/share_plus) is the better fit. This package covers Stories and
direct-to-app sharing, which `share_plus` doesn't.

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
