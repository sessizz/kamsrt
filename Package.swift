// swift-tools-version:5.5
import PackageDescription

let package = Package(
    name: "kamsrt",
    platforms: [
        .iOS(.v15)
    ],
    dependencies: [
        .package(url: "https://github.com/shogo4405/HaishinKit.swift.git", from: "1.4.0")
    ],
    targets: [
        .target(
            name: "kamsrt",
            dependencies: [
                .product(name: "HaishinKit", package: "HaishinKit.swift")
            ]
        )
    ]
)
