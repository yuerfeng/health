// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "HealthReminder",
    platforms: [
        .macOS(.v12)
    ],
    targets: [
        .executableTarget(
            name: "HealthReminder",
            path: "HealthReminder"
        )
    ]
)
