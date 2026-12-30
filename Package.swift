// swift-tools-version:6.0

import PackageDescription

let package = Package(
    name: "DepictionKit",
    platforms: [
        .iOS(.v13)
    ],
    products: [
        .library(name: "DepictionKit",
                 targets: ["DepictionKit"])
    ],
    dependencies: [
        .package(url: "https://github.com/johnxnguyen/Down.git",
                 from: "0.11.0")
    ],
    targets: [
        .target(name: "DepictionKit",
                dependencies: ["Down"],
                path: "DepictionKit",
                exclude: ["Info.plist"]),
        .testTarget(name: "DepictionKitTests",
                    dependencies: ["DepictionKit"],
                    path: "DepictionKitTests",
                    resources: [.copy("Fixtures")])
    ]
)
