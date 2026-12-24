#!/usr/bin/env bash
# Prints the description of the pull request that the Update workflow opens
# for release VERSION of swift-affected-tests.
#
#   Scripts/update-body.sh VERSION
set -euo pipefail

if (($# != 1)); then
    echo "usage: $0 VERSION" >&2
    exit 2
fi
version="$1"

cat << EOF
Points the package at [release $version](https://github.com/snofla/swift-affected-tests/releases/tag/$version) of swift-affected-tests. The Update workflow opened it.

## Checked by the workflow

- The binary target's checksum is the one the release's \`SHA256SUMS\` lists, and the downloaded bundle matched it.
- \`gh attestation verify\` passed for the bundle against snofla/swift-affected-tests.
- \`Plugins/AffectedTestsPlugin\`, and \`Documentation\` when the release has it, are the release tag's, file for file; \`Scripts/check-plugin-source.sh\` passed.
- The README names $version where it adds the plugin, in the output of \`--version\`, and in the bundle's URL, and no other version; \`Scripts/check-readme-version.sh\` passed.

## Not checked

- **The README's examples** are the output of runs with an earlier release; only their version changed here. If release $version changes what the tool prints, as its [changelog](https://github.com/snofla/swift-affected-tests/blob/$version/CHANGELOG.md) says, run them again, as AGENTS.md says, in a pull request of its own.

## Still to come

- **CI:** GitHub holds this pull request's CI until a maintainer approves it, because a bot opened it. Click **Approve and run** at the bottom of this page; the five required checks then run, and the merge waits for them.
- **The tag:** once this is merged, the Tag workflow tags the merge commit \`$version\` with the deploy key, and CI on the tag checks it again. If the workflow reports that the secret \`TAG_DEPLOY_KEY\` is missing, tag the merge commit by hand.
EOF
