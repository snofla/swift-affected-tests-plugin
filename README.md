# swift-affected-tests-plugin

The `affected-tests` SwiftPM command plugin of
[swift-affected-tests](https://github.com/snofla/swift-affected-tests), with
the tool prebuilt. Its first run downloads the tool from a release instead of
building it, and swift-syntax with it: measured on Linux, 8 s against about
64 s from source. Everything else, the options, the output and how the tests
are selected, is in [swift-affected-tests' README](https://github.com/snofla/swift-affected-tests#readme).

## Use

It needs Swift 6.2 or later, on macOS (arm64 or x86_64) or Linux (x86_64 or
aarch64).

```swift
dependencies: [
    .package(url: "https://github.com/snofla/swift-affected-tests-plugin.git", from: "0.1.1"),
],
```

Then:

```sh
# Local loop: uncommitted and untracked changes against HEAD
swift package affected-tests --explain

# CI or a pull request: everything since the merge base with main
swift package affected-tests --base origin/main --explain
```

## How it relates to swift-affected-tests

- **Same version, same plugin.** Each tag here is a release of
  swift-affected-tests, and names that release's artifact bundle in
  `Package.swift`, by URL and checksum. The plugin's source is that release's,
  byte for byte; CI checks it.
- **A new release arrives here by itself.** A daily workflow finds it and
  opens the pull request that takes it, with the checksum from the release's
  `SHA256SUMS`, the bundle's build provenance verified, and the plugin's
  source from the release's tag. Once that pull request is merged, a workflow
  tags the merge commit with the same version.
- **The tool is the release's binary**, built with swift-syntax, so its
  default scanner is `SyntaxScanner`.
- **To build the tool from source instead**, or to use its libraries, depend
  on swift-affected-tests itself.

## License

MIT; see [LICENSE](LICENSE).
