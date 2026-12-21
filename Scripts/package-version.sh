#!/usr/bin/env bash
# Prints the swift-affected-tests release whose artifact bundle Package.swift
# points at, such as 0.1.1, and fails if it points at none.
#
#   Scripts/package-version.sh
set -euo pipefail

cd "$(dirname "$0")/.."
version="$(sed -nE 's#.*/releases/download/([^/]+)/affected-tests-[^/]+\.artifactbundle\.zip".*#\1#p' Package.swift)"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "error: Package.swift points at no release's artifact bundle" >&2
    exit 1
fi
if ! grep -q "/releases/download/$version/affected-tests-$version\.artifactbundle\.zip\"" Package.swift; then
    echo "error: the bundle in Package.swift isn't release $version's" >&2
    exit 1
fi
echo "$version"
