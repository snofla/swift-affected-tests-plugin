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
  Maintainer tagging by hand. A tag pushed with the key starts CI, whose Tag
  job checks that it names the release `Package.swift` points at. If the
  secret is missing, the workflow fails and says so; tag the merge commit by
  hand then.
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
