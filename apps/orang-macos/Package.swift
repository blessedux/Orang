// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Orang",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .executable(name: "Orang", targets: ["Orang"]),
    ],
    targets: [
        .executableTarget(
            name: "Orang",
            path: "Sources/Orang",
            linkerSettings: [
                .linkedFramework("AppKit"),
                .linkedFramework("SpriteKit"),
                .linkedFramework("AVFoundation"),
                .linkedFramework("Speech"),
            ]
        ),
    ]
)
