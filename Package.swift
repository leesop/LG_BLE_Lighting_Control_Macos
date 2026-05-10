// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "LGLightMac",
    platforms: [
        .macOS(.v11),
    ],
    products: [
        .executable(name: "LGLightMac", targets: ["LGLightMac"]),
    ],
    targets: [
        .executableTarget(
            name: "LGLightMac",
            path: "Sources/LGLightMac",
            resources: [
                .process("Resources"),
            ]
        ),
    ]
)
