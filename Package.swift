// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "FocusSession",
    platforms: [.macOS(.v14)],
    targets: [
        .executableTarget(
            name: "FocusSession",
            path: "Sources/FocusSession"
        )
    ]
)
