// swift-tools-version: 5.9

import PackageDescription

let package = Package(
    name: "swift-zxing",
    products: [
        .library(name: "ZXing", targets: ["ZXing"])
    ],
    targets: [
        .target(
            name: "CZXing",
            path: "Sources/CZXing",
            exclude: [
                "Vendor/zxing-cpp/README.md",
                "Vendor/zxing-cpp/core/src/ZXingC.cpp",
                "Vendor/zxing-cpp/core/src/ZXingCpp.cpp",
                "Vendor/zxing-cpp/core/src/libzint"
            ],
            publicHeadersPath: "include",
            cxxSettings: [
                .headerSearchPath("Vendor/zxing-cpp/core/src"),
                .define("ZXING_INTERNAL")
            ],
            linkerSettings: [
                .linkedLibrary("pthread", .when(platforms: [.linux]))
            ]
        ),
        .target(name: "ZXing", dependencies: ["CZXing"]),
        .testTarget(name: "ZXingTests", dependencies: ["ZXing"])
    ],
    cxxLanguageStandard: .cxx20
)
