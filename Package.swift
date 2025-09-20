// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "WordPulse",
    platforms: [
        .iOS(.v16)
    ],
    dependencies: [
        // Firebase
        .package(url: "https://github.com/firebase/firebase-ios-sdk", from: "10.19.0"),
        // Google Sign In
        .package(url: "https://github.com/google/GoogleSignIn-iOS", from: "7.0.0"),
        // Google Mobile Ads
        .package(url: "https://github.com/googleads/swift-package-manager-google-mobile-ads", from: "10.14.0")
    ],
    targets: [
        .target(
            name: "WordPulse",
            dependencies: [
                .product(name: "FirebaseAuth", package: "firebase-ios-sdk"),
                .product(name: "FirebaseFirestore", package: "firebase-ios-sdk"),
                .product(name: "FirebaseAnalytics", package: "firebase-ios-sdk"),
                .product(name: "FirebaseCrashlytics", package: "firebase-ios-sdk"),
                .product(name: "FirebaseRemoteConfig", package: "firebase-ios-sdk"),
                .product(name: "GoogleSignIn", package: "GoogleSignIn-iOS"),
                .product(name: "GoogleMobileAds", package: "swift-package-manager-google-mobile-ads")
            ]
        ),
        .testTarget(
            name: "WordPulseTests",
            dependencies: ["WordPulse"]
        )
    ]
)
