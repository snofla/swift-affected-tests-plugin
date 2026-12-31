// swift-tools-version: 6.2
import PackageDescription

// The `affected-tests` command plugin, with the tool as a prebuilt binary from
// a release of swift-affected-tests, so that its first run downloads the tool
// instead of building it and swift-syntax. The plugin's source is that
// release's, unchanged, which CI checks. Row 30 of swift-affected-tests.
let package = Package(
    name: "swift-affected-tests-plugin",
    products: [
        .plugin(name: "AffectedTestsPlugin", targets: ["AffectedTestsPlugin"]),
    ],
    targets: [
        // The release's artifact bundle: the tool for macOS (arm64 and
        // x86_64) and for Linux (x86_64 and aarch64). The release's notes
        // give this target; a new release changes the URL and the checksum
        // together.
        .binaryTarget(
            name: "AffectedTestsBinary",
            url: "https://github.com/snofla/swift-affected-tests/releases/download/0.5.2/affected-tests-0.5.2.artifactbundle.zip",
            checksum: "2743c3d71d54d7b2bf3d48e01da2e01920820e24040f103e45864bf6640c4b37"
        ),
        .plugin(
            name: "AffectedTestsPlugin",
            capability: .command(
                intent: .custom(
                    verb: "affected-tests",
                    description: "Print a `swift test --filter` for the tests affected by changes since a git base."
                )
            ),
            dependencies: ["AffectedTestsBinary"]
        ),
    ]
)
