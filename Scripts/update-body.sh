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
- \`Plugins/AffectedTestsPlugin\` is the release tag's, file for file; \`Scripts/check-plugin-source.sh\` passed.

## Still to come

- **CI:** a pull request that this workflow opens starts no workflow, so the workflow started CI on the branch itself. Its checks show below once they run.
- **The tag:** once this is merged, the Tag workflow tags the merge commit \`$version\` with the deploy key, and CI on the tag checks it again. If the workflow reports that the secret \`TAG_DEPLOY_KEY\` is missing, tag the merge commit by hand.
EOF
