// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "AmbientWeather",
    platforms: [
        .iOS(.v16),
        .macOS(.v15)
    ],
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "AmbientWeather",
            targets: ["AmbientWeather"]),
    ],
    dependencies: [
        .package(url: "https://github.com/daltoniam/Starscream.git", from: "4.0.8")
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "AmbientWeather",
            dependencies: ["Starscream"],
            path: "Sources"),
        .testTarget(
            name: "AmbientWeatherTests",
            dependencies: ["AmbientWeather"]
        ),
    ],
    swiftLanguageModes: [.v5]
)
