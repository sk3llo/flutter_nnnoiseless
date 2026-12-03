// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "flutter_nnnoiseless",
    platforms: [.iOS("12.0")],
    products: [
        .library(name: "flutter-nnnoiseless", targets: ["flutter_nnnoiseless"])
    ],
    dependencies: [
        .package(name: "FlutterFramework", path: "../FlutterFramework")
    ],
    targets: [
        .target(
            name: "flutter_nnnoiseless",
            dependencies: [
                .product(name: "FlutterFramework", package: "FlutterFramework"),
                "rust_lib_flutter_nnnoiseless"
            ],
            path: "Sources/flutter_nnnoiseless",
            publicHeadersPath: "include"
        ),
        .binaryTarget(
            name: "rust_lib_flutter_nnnoiseless",
            url: "https://github.com/vehiclesinvideo/flutter_nnnoiseless/releases/download/1.4.3/rust_lib_flutter_nnnoiseless.xcframework.zip",
            checksum: "2830a48c3bca099c9dd70368e5b24baa2c9649ea309d5371ac98075b6da7d06e"
        )
    ]
)
