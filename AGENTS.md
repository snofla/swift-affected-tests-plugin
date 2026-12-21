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
- **After each release of swift-affected-tests, a pull request here** takes
  it, opened by `.github/workflows/update.yml` (row 47 there), not by hand.
  The workflow runs daily, and from the Actions tab with a version to take;
  it does nothing when the package is at the newest release already, or when
  the branch `update/<version>` exists. `Scripts/update-to-release.sh
  <version>` sets the binary target's URL and checksum, taking the checksum
  from the release's `SHA256SUMS` and checking the download against it, and
  replaces `Plugins/AffectedTestsPlugin` with the one at the release's tag;
  the workflow also verifies the bundle's build provenance. A pull request
  that the workflow's token opens starts no workflow, so the workflow starts
  CI on the branch itself (`workflow_dispatch`), which runs the plugin from a
  sample package on macOS and on Linux, x86_64 and aarch64
  (`Scripts/check-plugin.sh`). Once the Maintainer has merged it, the
  Maintainer tags the merge commit with the same version, and CI on the tag
  checks that it names the release `Package.swift` points at. Run the script
  by hand only to repair what the workflow can't.
- **Only the Maintainer merges**, with a merge commit, and only the
  Maintainer tags; rulesets on `main` and on `[0-9]*` tags enforce it.
- **Commits, pull requests and comments** follow swift-affected-tests'
  *Commits*: the session's `Co-Authored-By:` trailer and no `Claude-Session:`
  line, no session link in a pull request, and `-- Claude` at the end of a
  comment.
