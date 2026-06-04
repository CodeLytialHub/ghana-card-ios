// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "GhanaCardSDK",
    platforms: [.iOS(.v15)],
    products: [
        .library(
            name: "GhanaCardSDK",
            targets: ["GhanaCardSDK"]
        )
    ],
    targets: [
        .binaryTarget(
            name: "GhanaCardSDK",
            url: "https://github.com/CodeLytialHub/ghana-card-ios/releases/download/1.0.0/GhanaCardSDK.xcframework.zip",
            checksum: "8d39016b888a021f2fc34bc1f129ddf2cc5bf6569fb7142d8356e710be2a0f7f"
        )
    ]
)