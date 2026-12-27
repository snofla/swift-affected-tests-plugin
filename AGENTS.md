# Agent instructions

This repository holds only the `affected-tests` plugin of
[swift-affected-tests](https://github.com/snofla/swift-affected-tests), with
the tool as a prebuilt binary from its releases (row 30 there). The work is
done the way swift-affected-tests' AGENTS.md and WORKFLOW.md say, with these
differences:

- **There are no rows here.** Work comes from a row of swift-affected-tests,
  and its commits carry that row's tag (`FEAT-<5-digit number>:`), or
  `TECHNICAL:` for housekeeping.
- **The README is for the plugin's users** (row 49 there): what the plugin
  does, adding it, running it, the first run and troubleshooting. How this
  repository maintains itself is described here, not there. Its examples are
  output of real runs, through the plugin from GitHub, in a sample package
  with a `Core` target, a `Feature` target that depends on it, and a test
  target for each, run in the `swift:6.2` image; when a release changes what
  the tool prints, run them again and take the new output. The version the
  README names, where it adds the plugin, in the output of `--version` and in
  the bundle's URL, is the one `Package.swift` points at: the update sets it,
  and `Scripts/check-readme-version.sh`, which CI runs, fails on any other
  version, except in a passage that names the release that brought
  something, which the script lists (row 75 there). With the update alone,
  the README said 0.1.2 until 0.2.0. The reference for
  the options and the output stays in swift-affected-tests' README, which
  this one links to.
- **The tool is the release's binary**, built with swift-syntax, so its
  default scanner is `SyntaxScanner`. Measured on Linux, a sample package's
  first run took 8 s this way, against about 64 s building the tool from
  swift-affected-tests' source.
- **The plugin's source is never edited here, nor `Documentation/`,
  `CHANGELOG.md` or `KNOWN-ISSUES.md`.** They are written in
  swift-affected-tests and copied from a release, byte for byte;
  `Scripts/check-plugin-source.sh` compares them with the release that
  `Package.swift` names. `Documentation/` holds the release's help topics and
  its overview, from 0.2.0 on; a release before that has none, and then
  neither has this repository (row 74 there). Every release has the
  changelog, and 0.3.0 is the first with the known issues; the Maintainer
  asked for both on 2026-12-25.
- **After each release of swift-affected-tests, a pull request here** takes
  it, opened by `.github/workflows/update.yml` (row 47 there), not by hand.
  The workflow runs daily, and from the Actions tab with a version to take;
  it does nothing when the package is at the newest release already, or when
  the branch `update/<version>` exists. `Scripts/update-to-release.sh
  <version>` sets the binary target's URL and checksum, taking the checksum
  from the release's `SHA256SUMS` and checking the download against it, sets
  the README's version, and replaces `Plugins/AffectedTestsPlugin`, `Documentation/`,
  `CHANGELOG.md` and `KNOWN-ISSUES.md` with those at the release's tag;
  the workflow also verifies the bundle's build provenance. GitHub starts
  CI on the pull request, but holds it until the Maintainer approves it,
  because a bot opened it: **Approve and run** on the pull request's page.
  CI then runs the plugin from a sample package on macOS and on Linux,
  x86_64 and aarch64 (`Scripts/check-plugin.sh`), and the merge waits for
  its five required checks. With 0.1.2, a CI run that the workflow started
  itself, with `workflow_dispatch`, passed all five, and the pull request
  stayed blocked until the held run was approved, so the workflow no longer
  starts one. Run the script by hand only to repair what the workflow
  can't.
- **The Maintainer merges that pull request, and `.github/workflows/tag.yml`
  tags the merge commit** with the version `Package.swift` points at, after
  every push to main whose version has no tag yet. The Version ruleset lets
  only admins and deploy keys create version tags, so the workflow pushes the
  tag with a deploy key with write access, whose private key is the secret
  `TAG_DEPLOY_KEY`; the Maintainer chose this on 2026-12-21, over the
  Maintainer tagging by hand. The tag names the release `Package.swift`
  points at, since the workflow reads it from there. If the secret is
  missing, the workflow fails and says so; tag the merge commit by hand then.
- **CI runs on pull requests, and by hand from the Actions tab**, not on a
  push to main or on a tag: the pull request's run has tested what the merge
  brings, so a release's merge runs only the Tag workflow. Decided by the
  Maintainer on 2026-12-27, after the merge of #16 started three runs.
- **Setting up the key, once:** `ssh-keygen -t ed25519 -N "" -C tag-workflow
  -f tag-key`; add `tag-key.pub` under Settings, Deploy keys, with *Allow
  write access*; add the contents of `tag-key` as the Actions secret
  `TAG_DEPLOY_KEY`; add *Deploy keys* to the Version ruleset's bypass list;
  then delete both files.
- **Only the Maintainer merges**, with a merge commit, and only the
  Maintainer and the Tag workflow tag; rulesets on `main` and on `[0-9]*`
  tags enforce it.
- **Commits, pull requests and comments** follow swift-affected-tests'
  *Commits*: the session's `Co-Authored-By:` trailer and no `Claude-Session:`
  line, no session link in a pull request, and `-- Claude` at the end of a
  comment.
