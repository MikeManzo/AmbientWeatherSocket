// swift-tools-version: 6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "AmbientWeatherSocket",
    products: [
        // Products define the executables and libraries a package produces, making them visible to other packages.
        .library(
            name: "AmbientWeatherSocket",
            targets: ["AmbientWeatherSocket"]),
    ],
    targets: [
        // Targets are the basic building blocks of a package, defining a module or a test suite.
        // Targets can depend on other targets in this package and products from dependencies.
        .target(
            name: "AmbientWeatherSocket"),
        .testTarget(
            name: "AmbientWeatherSocketTests",
            dependencies: ["AmbientWeatherSocket"]
        ),
    ]
)
