#!/usr/bin/env bash
# Checks that the README names the release the package is at wherever it
# names a version: in the `from:` that adds the plugin, in the output of
# `--version`, and in the bundle's URL. Scripts/update-to-release.sh sets
# them; this finds one it left behind, or one written by hand. A passage that
# names the release that brought something, listed in `since` below, is left
# alone. CI runs it. Row 75 of swift-affected-tests.
#
#   Scripts/check-readme-version.sh
set -euo pipefail

cd "$(dirname "$0")/.."
version="$(Scripts/package-version.sh)"

# Passages that name a release for what it brought, not as the package's.
since=('From release 0.2.0 on' 'from release 0.3.0 on')

text="$(< README.md)"
for passage in "${since[@]}"; do
    text="${text//"$passage"/}"
done
from="swift-affected-tests-plugin.git\", from: \"$version\")"
if (($(grep -cF "$from" <<< "$text") != 1)); then
    echo "error: the README doesn't add the plugin exactly once with from: \"$version\"" >&2
    exit 1
fi
others="$(grep -noE '[0-9]+\.[0-9]+\.[0-9]+' <<< "$text" | grep -vF ":$version" || true)"
if [[ -n "$others" ]]; then
    echo "error: the README names versions other than $version, the release Package.swift points at:" >&2
    sed -E 's/^([0-9]+):/  line \1: /' <<< "$others" >&2
    echo "Set each to $version, or, if a passage names the release that brought something, add it to since in $0." >&2
    exit 1
fi
echo "the README names release $version only"
