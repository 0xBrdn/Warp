// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "Warp",
    platforms: [.macOS(.v13)],
    targets: [
        .executableTarget(
            name: "Warp",
            path: "Sources",
            linkerSettings: [
                .unsafeFlags(["-Xlinker", "-sectcreate", "-Xlinker", "__TEXT", "-Xlinker", "__info_plist", "-Xlinker", "Info.plist"])
            ]
        )
    ]
)
