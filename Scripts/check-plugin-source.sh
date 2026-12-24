#!/usr/bin/env bash
# Checks that the plugin's source, and Documentation, are those of the
# swift-affected-tests release whose bundle Package.swift names, byte for byte
# and file for file: both are written there, and only copied here. A release
# without Documentation, as any before 0.2.0, has none here. CI runs it.
#
#   Scripts/check-plugin-source.sh
#
# SOURCE names another place to read the release's plugin from, a directory
# holding Plugins/AffectedTestsPlugin, and Documentation when the release has
# it, for testing.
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
if [[ -d "$released/Documentation" ]]; then
    if ! diff -ru "$released/Documentation" Documentation; then
        echo "error: Documentation differs from release $version's" >&2
        exit 1
    fi
elif [[ -e Documentation ]]; then
    echo "error: release $version has no Documentation, and this repository has one" >&2
    exit 1
fi
echo "the plugin's source and documents are release $version's"
