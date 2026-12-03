// swift-tools-version:5.9
import PackageDescription

let package = Package(
    name: "nihon-kojin-bango-with-swift",
    platforms: [.macOS(.v10_15), .iOS(.v13), .tvOS(.v13), .watchOS(.v6)],
    products: [
        .library(name: "PublicProjectsNihonKojinBango", targets: ["PublicProjectsNihonKojinBango"]),
    ],
    targets: [
        .target(name: "PublicProjectsNihonKojinBango"),
        .testTarget(name: "PublicProjectsNihonKojinBangoTests", dependencies: ["PublicProjectsNihonKojinBango"]),
    ]
)
