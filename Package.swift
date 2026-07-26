// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "MLXVLMWorkbench",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .executable(name: "MLXVLMWorkbench", targets: ["MLXVLMWorkbench"])
    ],
    targets: [
        .executableTarget(
            name: "MLXVLMWorkbench",
            path: "Sources/MLXVLMWorkbench"
        ),
        .testTarget(
            name: "MLXVLMWorkbenchTests",
            dependencies: ["MLXVLMWorkbench"]
        )
    ]
)
