// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "social_story_share",
    platforms: [
        .iOS("13.0")
    ],
    products: [
        .library(name: "social-story-share", targets: ["social_story_share"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "social_story_share",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework")
            ],
            resources: [
                // The plugin collects no data and uses no required-reason APIs.
                .process("PrivacyInfo.xcprivacy")
            ]
        )
    ]
)
