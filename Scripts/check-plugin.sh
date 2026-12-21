#!/usr/bin/env bash
# Runs the plugin from this package in a sample package that depends on it,
# as a user's package would, and checks that SwiftPM downloads the tool
# instead of building it: the tool prints the release's version, finds the
# tests a change affects, and swift-syntax is neither fetched nor built. CI
# runs it on macOS and on Linux, x86_64 and aarch64.
#
#   Scripts/check-plugin.sh
set -euo pipefail

here="$(cd "$(dirname "$0")/.." && pwd)"
version="$(sed -nE 's#.*/releases/download/([^/]+)/affected-tests-[^/]+\.artifactbundle\.zip".*#\1#p' "$here/Package.swift")"

work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
cd "$work"
mkdir -p Sources/Core Tests/CoreTests
cat > Package.swift <<MANIFEST
// swift-tools-version: 6.2
import PackageDescription

let package = Package(
    name: "Sample",
    dependencies: [.package(path: "$here")],
    targets: [
        .target(name: "Core"),
        .testTarget(name: "CoreTests", dependencies: ["Core"]),
    ]
)
MANIFEST
echo 'public func add(_ a: Int, _ b: Int) -> Int { a + b }' > Sources/Core/Core.swift
cat > Tests/CoreTests/AddTests.swift <<'TESTS'
import Core
import Testing

@Test func addsTwoNumbers() {
    #expect(add(1, 2) == 3)
}
TESTS
git init -q
git add .
git -c user.name=check -c user.email=check@example.com commit -q -m sample
echo 'public func subtract(_ a: Int, _ b: Int) -> Int { a - b }' >> Sources/Core/Core.swift

started=$SECONDS
printed="$(swift package affected-tests --version 2>&1)"
echo "$printed"
echo "first run: $((SECONDS - started)) s"
if [[ "$(tail -1 <<< "$printed")" != "$version" ]]; then
    echo "error: the plugin's tool doesn't print $version" >&2
    exit 1
fi

result="$(swift package affected-tests --format json 2>&1)"
echo "$result"
if ! grep -q 'addsTwoNumbers\|AddTests\|CoreTests' <<< "$result"; then
    echo "error: the change to Core selects nothing from CoreTests" >&2
    exit 1
fi

if [[ -e .build/checkouts/swift-syntax ]] || compgen -G '.build/repositories/swift-syntax-*' > /dev/null; then
    echo "error: SwiftPM fetched swift-syntax" >&2
    exit 1
fi
echo "the plugin runs release $version's tool, with no swift-syntax"
