#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint social_story_share.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'social_story_share'
  s.version          = '0.3.0'
  s.summary          = 'Share to Instagram and Facebook Stories and Reels, WhatsApp, Telegram, X and SMS from Flutter.'
  s.description      = <<-DESC
Native sharing to Instagram and Facebook Stories (background image or video, sticker, gradient, attribution link), WhatsApp, Telegram, X and SMS. Swift Package Manager ready; this podspec is for projects that still use CocoaPods.
                       DESC
  s.homepage         = 'https://github.com/uemirhanselim/social_story_share'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Emirhan Selim Uzun' => 'uemirhanselim@gmail.com' }
  s.source           = { :path => '.' }
  s.source_files = 'social_story_share/Sources/social_story_share/**/*.swift'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  # Flutter.framework does not contain a i386 slice.
  s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }
  s.swift_version = '5.9'

  s.resource_bundles = {'social_story_share_privacy' => ['social_story_share/Sources/social_story_share/PrivacyInfo.xcprivacy']}
end
