// swift-tools-version: 6.0
import Foundation
import PackageDescription

let env = ProcessInfo.processInfo.environment
let useLocalXCFramework = env["WURDA_LOCAL_XCFRAMEWORK"] == "1"
let localXCFrameworkPath = env["WURDA_XCFRAMEWORK_PATH"] ?? "LocalXCFramework/WurdaFFI.xcframework"

let ffiTarget: Target = useLocalXCFramework
    ? .binaryTarget(
        name: "WurdaFFI",
        path: localXCFrameworkPath
    )
    : .binaryTarget(
        name: "WurdaFFI",
        url: "https://github.com/andskur/wurda/releases/download/v0.13.0/WurdaFFI.xcframework.zip",
        checksum: "8b1f6868cf4ca33a74e1435b18b5f041fa4c1e5fbf24bcf8f70d63e95d534d91"
    )

let package = Package(
    name: "Wurda",
    platforms: [
        .iOS(.v16),
        .macOS(.v13),
        .watchOS("27.0"),
    ],
    products: [
        .library(
            name: "Wurda",
            targets: ["Wurda"]
        ),
    ],
    targets: [
        ffiTarget,
        .target(
            name: "Wurda",
            dependencies: ["WurdaFFI"],
            path: "Sources/Wurda"
        ),
        .testTarget(
            name: "WurdaTests",
            dependencies: ["Wurda"],
            path: "Tests/WurdaTests"
        ),
    ]
)
