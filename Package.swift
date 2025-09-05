// swift-tools-version: 6.0.0
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "DraftManager",
    platforms: [
        .macOS(.v10_13)
    ],
    products: [
        .library(
            name: "DraftManager",
            targets: ["DraftManager"]),
    ],
    targets: [
        .target(
            name: "DraftManager",
            dependencies: [],
            resources: [
                .process("DraftModel.xcdatamodeld")
            ]),
        .testTarget(
            name: "DraftManagerTests",
            dependencies: ["DraftManager"]),
    ]
)
