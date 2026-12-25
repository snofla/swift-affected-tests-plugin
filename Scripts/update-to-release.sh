#!/usr/bin/env bash
# Points the package at release VERSION of swift-affected-tests: sets the
# binary target's URL and checksum in Package.swift, sets the version the
# README names, and replaces Plugins/AffectedTestsPlugin, Documentation,
# CHANGELOG.md and KNOWN-ISSUES.md with the release's; a release without one
# of the documents, as any before 0.2.0 without Documentation, leaves none.
# Nothing is copied by hand:
# the checksum comes from the release's SHA256SUMS, and the downloaded bundle
# must match it. The update workflow runs it; so can anyone.
#
#   Scripts/update-to-release.sh VERSION
#
# BUNDLE names a file to keep the downloaded bundle in, for the workflow to
# verify its attestation.
set -euo pipefail

if (($# != 1)); then
    echo "usage: $0 VERSION" >&2
    exit 2
fi
version="$1"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "error: '$version' isn't a release version, such as 0.1.1" >&2
    exit 1
fi
cd "$(dirname "$0")/.."

sha256() {
    if command -v sha256sum > /dev/null; then
        sha256sum "$1" | cut -d ' ' -f 1
    else
        shasum -a 256 "$1" | cut -d ' ' -f 1
    fi
}

scratch="$(mktemp -d)"
trap 'rm -rf "$scratch"' EXIT
releases="https://github.com/snofla/swift-affected-tests/releases/download/$version"
name="affected-tests-$version.artifactbundle.zip"

curl -fsSL --retry 3 -o "$scratch/SHA256SUMS" "$releases/SHA256SUMS"
checksum="$(awk -v name="$name" '$2 == name || $2 == "*" name { print $1 }' "$scratch/SHA256SUMS")"
if [[ ! "$checksum" =~ ^[0-9a-f]{64}$ ]]; then
    echo "error: release $version's SHA256SUMS lists no $name" >&2
    exit 1
fi
bundle="${BUNDLE:-$scratch/$name}"
curl -fsSL --retry 3 -o "$bundle" "$releases/$name"
if [[ "$(sha256 "$bundle")" != "$checksum" ]]; then
    echo "error: $name doesn't match its checksum in SHA256SUMS" >&2
    exit 1
fi

url="$releases/$name"
for pattern in \
    'url: "https://github\.com/snofla/swift-affected-tests/releases/download/[^"]+\.artifactbundle\.zip"' \
    'checksum: "[0-9a-f]{64}"'; do
    if (($(grep -cE "$pattern" Package.swift) != 1)); then
        echo "error: Package.swift doesn't name exactly one bundle (/$pattern/)" >&2
        exit 1
    fi
done

# The README names the version where it adds the plugin, in the output of
# --version, a line of its own, and in the bundle's URL (row 75 of
# swift-affected-tests). Scripts/check-readme-version.sh then checks that it
# names no other.
number='[0-9]+\.[0-9]+\.[0-9]+'
from="(swift-affected-tests-plugin\\.git\", from: \")$number(\")"
if (($(grep -cE "$from" README.md) != 1)); then
    echo "error: the README doesn't add the plugin exactly once (/$from/)" >&2
    exit 1
fi
if ! grep -qxE "$number" README.md; then
    echo "error: the README shows no output of --version, a version on a line of its own" >&2
    exit 1
fi
sed -E -i.orig \
    -e "s#url: \"https://github\\.com/snofla/swift-affected-tests/releases/download/[^\"]+\\.artifactbundle\\.zip\"#url: \"$url\"#" \
    -e "s#checksum: \"[0-9a-f]{64}\"#checksum: \"$checksum\"#" \
    Package.swift
rm Package.swift.orig
sed -E -i.orig \
    -e "s#$from#\\1$version\\2#" \
    -e "s#^$number\$#$version#" \
    -e "s#(/releases/download/)$number(/affected-tests-)$number(\\.artifactbundle\\.zip)#\\1$version\\2$version\\3#g" \
    README.md
rm README.md.orig

Scripts/fetch-release-plugin.sh "$version" "$scratch/release"
rm -rf Plugins/AffectedTestsPlugin
cp -R "$scratch/release/Plugins/AffectedTestsPlugin" Plugins/AffectedTestsPlugin
rm -rf Documentation
if [[ -d "$scratch/release/Documentation" ]]; then
    cp -R "$scratch/release/Documentation" Documentation
fi
for document in CHANGELOG.md KNOWN-ISSUES.md; do
    rm -f "$document"
    if [[ -f "$scratch/release/$document" ]]; then
        cp "$scratch/release/$document" "$document"
    fi
done
Scripts/check-readme-version.sh

echo "updated to release $version: $name, checksum $checksum"
