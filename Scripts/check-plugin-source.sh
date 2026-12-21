#!/usr/bin/env bash
# Checks that the plugin's source is that of the swift-affected-tests release
# whose bundle Package.swift names, byte for byte: the plugin is written there,
# and only copied here. CI runs it.
#
#   Scripts/check-plugin-source.sh
#
# SOURCE names another place to read the release's plugin from, a directory
# holding Plugins/AffectedTestsPlugin, for testing.
set -euo pipefail

cd "$(dirname "$0")/.."
version="$(sed -nE 's#.*/releases/download/([^/]+)/affected-tests-[^/]+\.artifactbundle\.zip".*#\1#p' Package.swift)"
if [[ -z "$version" ]]; then
    echo "error: Package.swift names no release bundle" >&2
    exit 1
fi
if ! grep -q "affected-tests-$version.artifactbundle.zip" Package.swift; then
    echo "error: the bundle in Package.swift isn't release $version's" >&2
    exit 1
fi

status=0
for file in Plugins/AffectedTestsPlugin/*.swift; do
    if [[ -n "${SOURCE:-}" ]]; then
        released="$(cat "$SOURCE/$file")"
    else
        released="$(curl -fsSL "https://raw.githubusercontent.com/snofla/swift-affected-tests/$version/$file")"
    fi
    if ! diff -u <(printf '%s\n' "$released") <(printf '%s\n' "$(cat "$file")"); then
        echo "error: $file differs from release $version's" >&2
        status=1
    fi
done
((status == 0)) && echo "the plugin's source is release $version's"
exit "$status"
