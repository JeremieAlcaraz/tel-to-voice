// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "TelToVoice",
    platforms: [
        .macOS(.v13)
    ],
    products: [
        .executable(
            name: "TelToVoice",
            targets: ["TelToVoice"]
        )
    ],
    targets: [
        .executableTarget(
            name: "TelToVoice",
            path: "Sources"
        )
    ]
)
