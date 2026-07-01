// swift-tools-version: 5.10

import PackageDescription

let package = Package(
    name: "PicUploader",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .library(name: "PicUploaderCore", targets: ["PicUploaderCore"]),
        .executable(name: "PicUploader", targets: ["PicUploader"])
    ],
    targets: [
        .target(
            name: "PicUploaderCore",
            path: "Sources/PicUploaderCore"
        ),
        .executableTarget(
            name: "PicUploader",
            dependencies: ["PicUploaderCore"],
            path: "Sources/PicUploader"
        ),
        .testTarget(
            name: "PicUploaderTests",
            dependencies: ["PicUploaderCore"],
            path: "Tests/PicUploaderTests"
        )
    ]
)
