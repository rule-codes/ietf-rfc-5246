// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "ietf-rfc-5246",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "IETF RFC 5246", targets: ["IETF RFC 5246"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ietf-rfc", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9846", branch: "main"),
        .package(url: "https://github.com/rule-codes/binary", branch: "main", traits: ["Serializer"]),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-2104", branch: "main"),
        .package(url: "https://github.com/rule-codes/cpu", branch: "main"),
    ],
    targets: [
        .target(
            name: "IETF RFC 5246",
            dependencies: [
                .product(name: "IETF RFC", package: "ietf-rfc"),
                .product(name: "IETF RFC 9846", package: "ietf-rfc-9846"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "CPU", package: "cpu"),
            ]
        ),
        .testTarget(
            name: "IETF RFC 5246 Tests",
            dependencies: [
                .target(name: "IETF RFC 5246"),
                .product(name: "IETF RFC 9846", package: "ietf-rfc-9846"),
                .product(name: "IETF RFC 2104", package: "ietf-rfc-2104"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Cardinal", package: "cardinal"),
            ],
            exclude: ["Fixtures"]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
