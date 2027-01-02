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
        url: "https://github.com/wurdanet/wurda/releases/download/v0.16.0/WurdaFFI.xcframework.zip",
        checksum: "1bb7de06d0af4cb8eec9c644b937690eb6cae72dd35c781d2e818e9e26f5901d"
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
