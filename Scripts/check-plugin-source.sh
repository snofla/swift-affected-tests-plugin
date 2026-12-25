#!/usr/bin/env bash
# Checks that the plugin's source, Documentation, CHANGELOG.md and
# KNOWN-ISSUES.md are those of the swift-affected-tests release whose bundle
# Package.swift names, byte for byte and file for file: all are written
# there, and only copied here. A document the release doesn't have, as
# Documentation before 0.2.0, isn't here either. CI runs it.
#
#   Scripts/check-plugin-source.sh
#
# SOURCE names another place to read the release's plugin from, a directory
# holding Plugins/AffectedTestsPlugin, and the documents the release has, for
# testing.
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
for document in CHANGELOG.md KNOWN-ISSUES.md; do
    if [[ -f "$released/$document" ]]; then
        if ! diff -u "$released/$document" "$document"; then
            echo "error: $document differs from release $version's" >&2
            exit 1
        fi
    elif [[ -e "$document" ]]; then
        echo "error: release $version has no $document, and this repository has one" >&2
        exit 1
    fi
done
echo "the plugin's source and documents are release $version's"
