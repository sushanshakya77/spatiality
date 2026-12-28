// swift-tools-version:5.9
// Changed for Spatiality by sushanshakya77, 2026. See NOTICE.
import PackageDescription

let package = Package(
    name: "Spatiality",
    platforms: [.macOS("26.0")],
    targets: [
        // Real-time audio code. Plain C: no allocation, locks or ARC on the audio thread.
        .target(
            name: "SpatialCore",
            cSettings: [.unsafeFlags(["-O3", "-ffast-math", "-fno-finite-math-only"])],
            linkerSettings: [
                .linkedFramework("Accelerate"),
                .linkedFramework("AudioToolbox"),
                .linkedFramework("CoreAudio"),
                .linkedFramework("CoreFoundation"),
            ]
        ),
        .executableTarget(name: "Spatiality", dependencies: ["SpatialCore"]),
        .testTarget(name: "SpatialCoreTests", dependencies: ["SpatialCore", "Spatiality"]),
    ]
)
