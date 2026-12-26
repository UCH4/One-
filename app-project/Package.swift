// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LoginSwift",
    defaultLocalization: "es",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "LoginSwift", type: .dynamic, targets: ["LoginSwift"])
    ],
    dependencies: [
        .package(url: "https://github.com/skiptools/skip.git", from: "1.9.2"),
        .package(url: "https://github.com/skiptools/skip-ui.git", from: "1.54.0"),
        .package(url: "https://github.com/skiptools/skip-firebase.git", "0.22.0"..<"2.0.0")
    ],
    targets: [
        .target(name: "LoginSwift", dependencies: [
            .product(name: "SkipUI", package: "skip-ui"),
            .product(name: "SkipFirebaseAuth", package: "skip-firebase"),
            .product(name: "SkipFirebaseAppCheck", package: "skip-firebase"),
            .product(name: "SkipFirebaseFirestore", package: "skip-firebase"),
            .product(name: "SkipFirebaseMessaging", package: "skip-firebase"),
            // Qué se usa de la app (sin datos personales) y los errores, para saber qué arreglar.
            .product(name: "SkipFirebaseAnalytics", package: "skip-firebase"),
            .product(name: "SkipFirebaseCrashlytics", package: "skip-firebase")
        ], resources: [.process("Resources")],
        plugins: [.plugin(name: "skipstone", package: "skip")]),

        .testTarget(name: "LoginSwiftTests", dependencies: [
            "LoginSwift",
            .product(name: "SkipTest", package: "skip")
        ], resources: [.process("Resources")],
        plugins: [.plugin(name: "skipstone", package: "skip")]),
    ]
)
