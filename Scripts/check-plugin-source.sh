#!/usr/bin/env bash
# Checks that the plugin's source is that of the swift-affected-tests release
# whose bundle Package.swift names, byte for byte and file for file: the
# plugin is written there, and only copied here. CI runs it.
#
#   Scripts/check-plugin-source.sh
#
# SOURCE names another place to read the release's plugin from, a directory
# holding Plugins/AffectedTestsPlugin, for testing.
set -euo pipefail

cd "$(dirname "$0")/.."
version="$(Scripts/package-version.sh)"

released="${SOURCE:-}"
if [[ -z "$released" ]]; then
    scratch="$(mktemp -d)"
    trap 'rm -rf "$scratch"' EXIT
    released="$scratch/release"
    Scripts/fetch-release-plugin.sh "$version" "$released"
fi
if ! diff -ru "$released/Plugins/AffectedTestsPlugin" Plugins/AffectedTestsPlugin; then
    echo "error: Plugins/AffectedTestsPlugin differs from release $version's" >&2
    exit 1
fi
echo "the plugin's source is release $version's"
