# Agent instructions

This repository holds only the `affected-tests` plugin of
[swift-affected-tests](https://github.com/snofla/swift-affected-tests), with
the tool as a prebuilt binary from its releases (row 30 there). The work is
done the way swift-affected-tests' AGENTS.md and WORKFLOW.md say, with these
differences:

- **There are no rows here.** Work comes from a row of swift-affected-tests,
  and its commits carry that row's tag (`FEAT-<5-digit number>:`), or
  `TECHNICAL:` for housekeeping.
- **The plugin's source is never edited here.** It is written in
  swift-affected-tests and copied from a release, byte for byte;
  `Scripts/check-plugin-source.sh` compares it with the release that
  `Package.swift` names.
- **After each release of swift-affected-tests, a pull request here** sets the
  binary target's URL and checksum to the ones the release's notes give, and
  copies `Plugins/AffectedTestsPlugin` from the release's tag. CI then runs
  the plugin from a sample package on macOS and on Linux, x86_64 and aarch64
  (`Scripts/check-plugin.sh`). Once the Maintainer has merged it, the
  Maintainer tags the merge commit with the same version.
- **Only the Maintainer merges**, with a merge commit, and only the
  Maintainer tags; rulesets on `main` and on `[0-9]*` tags enforce it.
- **Commits, pull requests and comments** follow swift-affected-tests'
  *Commits*: the session's `Co-Authored-By:` trailer and no `Claude-Session:`
  line, no session link in a pull request, and `-- Claude` at the end of a
  comment.
