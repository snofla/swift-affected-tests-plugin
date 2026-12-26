# swift-affected-tests-plugin

Run only the tests that your change can affect.

`swift package affected-tests` looks at what changed in git, works out which
of your package's modules that touches, and prints the `swift test` arguments
that run just the tests importing them. It works with Swift Testing and
XCTest, on macOS and Linux, and the tool comes prebuilt, so there's nothing
to compile.

```console
$ swift package affected-tests --explain
--filter
^CoreTests\.(?:addsTwoNumbers)\(|^FeatureTests\.(?:DoubleTests)/
Test declarations selected: 3 of 3
Changed modules: Core
Affected through dependencies: Feature
CoreTests: addsTwoNumbers()
  - Tests/CoreTests/AddTests.swift: imports Core
FeatureTests: DoubleTests
  - Tests/FeatureTests/DoubleTests.swift: imports Feature
```

Here a change to `Core` selects the tests that import `Core`, and the tests
that import `Feature`, which depends on it: in this small package, all three
of its tests.

- [Add it to your package](#add-it-to-your-package)
- [Find the affected tests](#find-the-affected-tests)
- [Run only those tests](#run-only-those-tests)
- [The first run](#the-first-run)
- [Troubleshooting](#troubleshooting)
- [When to use swift-affected-tests instead](#when-to-use-swift-affected-tests-instead)

## Add it to your package

You need Swift 6.2 or later, on macOS (Apple silicon or Intel) or on Linux
(x86_64 or aarch64). Your own package can stay on an older tools version.

Add the plugin to your `Package.swift`'s dependencies; no target needs it:

```swift
dependencies: [
    .package(url: "https://github.com/snofla/swift-affected-tests-plugin.git", from: "0.4.0"),
],
```

Check that it runs:

```console
$ swift package affected-tests --version
0.4.0
```

## Find the affected tests

While you work, compare your uncommitted and untracked changes with `HEAD`:

```sh
swift package affected-tests --explain
```

On a branch or in a pull request, compare everything since it left `main`:

```sh
swift package affected-tests --base origin/main --explain
```

The output is one `swift test` argument per line:

| Output | Meaning |
|---|---|
| `--filter` and a pattern | run the tests it names |
| *(nothing)* | run all tests |
| `--skip` and `.*` | nothing is affected: run no tests |

With `--explain`, the reasons follow the arguments: how many of the
package's test declarations run, which modules changed, which depend on
them, and why each test was chosen. Use it to look; leave it
out when a script reads the output.

When it can't tell what a change affects, the plugin runs everything, as for
a change to `Package.swift`:

```console
$ swift package affected-tests --explain
Run all tests: Package.swift changed.
Test declarations selected: 3 of 3
```

`swift package affected-tests --help` lists every option, and
`--help map`, `--help cases`, `--help model` and `--help ci` print the
topics that [Documentation](#documentation) holds. The selection rules, the
output formats and the tool's limits are explained in
[swift-affected-tests' README](https://github.com/snofla/swift-affected-tests#readme).

## Run only those tests

Save the output first, so that an error stops the script, then read it into
an array, so that the shell neither splits the pattern nor expands `.*`. Save
it outside your repository: a new file in it counts as an untracked change,
which, without `--base` and with `--run-all-on-unowned`, runs every test.

```sh
affected=$(mktemp)
swift package affected-tests --base origin/main > "$affected" || exit 1
mapfile -t args < "$affected"   # bash 4 or later
swift test "${args[@]}"
```

```console
$ swift test "${args[@]}"
…
✔ Test run with 2 tests in 1 suite passed after 0.002 seconds.
```

macOS comes with bash 3.2, which has no `mapfile`. There, and in zsh, read
the lines one by one:

```sh
affected=$(mktemp)
swift package affected-tests --base origin/main > "$affected" || exit 1
args=(); while IFS= read -r line; do args+=("$line"); done < "$affected"
swift test "${args[@]}"
```

In a GitHub Actions job on a pull request, check out the whole history, so
that the comparison with `main` has the history it needs:

```yaml
- uses: actions/checkout@v4
  with:
    fetch-depth: 0
- name: Select the affected tests
  run: swift package affected-tests --base origin/main > "$RUNNER_TEMP/affected.txt"
- name: Run them
  run: |
    args=(); while IFS= read -r line; do args+=("$line"); done < "$RUNNER_TEMP/affected.txt"
    swift test "${args[@]}"
```

`swift package affected-tests --help ci` says the rest, with a whole
workflow: which runs should select, and how to get the reasons into the log
without passing them to `swift test`.

Two shortcuts look fine but aren't:

- **Don't read the output straight from `< <(swift package affected-tests …)`.**
  The shell drops the command's exit status, so an error looks like empty
  output, which means "run all tests".
- **Don't pass `$(swift package affected-tests …)` unquoted.** The shell
  expands `--skip .*` into the names of hidden files, and `swift test` fails.

To read the result from a program instead, use `--format json`. It holds the
arguments as `swiftTestArguments`, and the reasons for each test target.

## The first run

When SwiftPM first resolves your package with this plugin in it, it downloads
the tool, about 53 MB, from the
[swift-affected-tests release](https://github.com/snofla/swift-affected-tests/releases)
that this version names, and checks it against the checksum in this
package's manifest. Nothing is compiled, and swift-syntax isn't fetched.
Later runs use the download, and SwiftPM keeps a copy in its cache, so a
fresh `.build` gets it from there.

Commit `Package.swift` and `Package.resolved` once the plugin is in them.
Until then, a run that compares with `HEAD` sees them changed and runs every
test:

```console
$ swift package affected-tests --explain
Run all tests: Package.resolved changed.
Test declarations selected: 3 of 3
```

On macOS, if your keychain holds a password for github.com, the download can
show a dialog asking to let SwiftPM use it. The download needs no password:

- **Deny** works: SwiftPM prints
  `error: Failed to find credentials for 'https://github.com' in keychain`,
  then downloads the tool anyway.
- To avoid the dialog, pass `--disable-keychain`, a SwiftPM option on macOS:
  `swift package --disable-keychain affected-tests --version`.

## Troubleshooting

**The download failed, or SwiftPM says `ArtifactsArchive info.json not found`.**
Delete the whole `.build` directory and run the command again. Deleting only
`.build/artifacts` leaves SwiftPM expecting the download there, which gives
that error:

```console
$ rm -rf .build/artifacts && swift package affected-tests --version
error: ArtifactsArchive info.json not found at '…/.build/artifacts/swift-affected-tests-plugin/AffectedTestsBinary/affected-tests.artifactbundle'
$ rm -rf .build && swift package affected-tests --version
…
Fetched https://github.com/snofla/swift-affected-tests/releases/download/0.4.0/affected-tests-0.4.0.artifactbundle.zip from cache (2.52s)
0.4.0
```

**Nothing is selected (`--skip .*`), although you changed something.** Run
with `--explain` to see what the plugin made of the change. A file outside
every target, such as a README or a CI configuration, is ignored:

```console
$ swift package affected-tests --explain
--skip
.*
No tests affected.
Test declarations selected: 0 of 3
Ignored (no target): README.md
```

Without `--explain`, the plugin warns on standard error instead, when nothing
is selected and a changed file was ignored:
`warning: no tests selected; 1 changed file belongs to no target and was ignored: README.md`.

Pass `--run-all-on-unowned` to run every test when such a file changes in
your package's folder. A changed file outside that folder, such as data that
your tests read from the top of the repository or a local package beside
yours, is ignored with the option too, so run every test after such a
change:

```console
$ echo 5 > ../data/expected.txt
$ swift package affected-tests --run-all-on-unowned --explain
--skip
.*
No tests affected.
Test declarations selected: 0 of 3
Ignored (no target): ../data/expected.txt
```

Or declare what such a file affects in `.affected-tests.json`, at your
package's root, and a change to it selects those tests:
`swift package affected-tests --help map` says how.

Also check what you compared: without `--base`, only uncommitted and untracked
changes count, so a change you've committed needs `--base origin/main`.

**More is selected than you expected.** `--explain` says why. A change to
`Package.swift` or `Package.resolved` runs every test. A test target's helper
or fixture file, or a test file whose tests can't be named, runs that whole
test target. `swift package affected-tests --help cases` lists the cases,
and how to narrow each, and swift-affected-tests' README lists the rules.

**A test failed that wasn't selected.** Most often the test reads a file that
no target holds, such as expected output or samples, or runs a program of
your package, and no import shows that. Declare what such files affect in
`.affected-tests.json`, and declare the program a dependency of the test
target; `swift package affected-tests --help cases` says how, case by case.

**`error: no affected tests`, and the plugin exits with 1.** That's
`--format regex` saying there is nothing to run: SwiftPM turns every
plugin's failure into exit status 1. Use the default output or
`--format json`. They exit 0 whether they select some tests, all or none, so
1 always means an error.

**`--changed-files -` fails.** SwiftPM gives a plugin no standard input.
Write the list of changed paths to a file, and pass the file.

## Documentation

From release 0.2.0 on, [`Documentation/`](Documentation) holds the documents of
the release this package is at, copied from it with each update:

- What `swift package affected-tests --help <topic>` prints, one file per topic:
  [`map`](Documentation/map.md), the file `.affected-tests.json` that declares
  what a path affects; [`cases`](Documentation/cases.md), the cases where the
  tool runs more tests than it needs, and how to resolve each;
  [`model`](Documentation/model.md), the files `--model` reads; and
  [`ci`](Documentation/ci.md), how to set up a CI job.
- [`overview.html`](Documentation/overview.html), how the tool finds what a
  change affects, with diagrams. GitHub shows an HTML file as its source:
  read it [on swift-affected-tests' site](https://snofla.github.io/swift-affected-tests/Documentation/overview.html),
  which shows its newest version, or open this copy from a clone.

Beside `Documentation/`, also copied from the release:

- [`CHANGELOG.md`](CHANGELOG.md), what each release changes. This package's
  versions are the tool's, so it says what each version of this package
  changes too.
- [`KNOWN-ISSUES.md`](KNOWN-ISSUES.md), from release 0.3.0 on: what costs
  more than it should, with what was measured, such as this package's first
  run.

## When to use swift-affected-tests instead

This package's version is the version of the tool it holds, and its plugin is
[swift-affected-tests](https://github.com/snofla/swift-affected-tests)' own.
Depend on swift-affected-tests itself to build the tool from source, to run
a branch or a local copy of it, or to use its libraries. Its first run then
builds the tool and swift-syntax, which takes about a minute.

The tool here is the one swift-affected-tests' release built, with a build
provenance attestation that this repository verifies before it takes a new
version; [AGENTS.md](AGENTS.md) describes how.

## License

MIT; see [LICENSE](LICENSE).
