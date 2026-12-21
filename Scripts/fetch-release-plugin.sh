#!/usr/bin/env bash
# Writes the plugin's source as release VERSION of swift-affected-tests has it,
# from the source archive of the release's tag, into DIRECTORY, as
# DIRECTORY/Plugins/AffectedTestsPlugin. DIRECTORY must not exist yet.
#
#   Scripts/fetch-release-plugin.sh VERSION DIRECTORY
set -euo pipefail

if (($# != 2)); then
    echo "usage: $0 VERSION DIRECTORY" >&2
    exit 2
fi
version="$1"
directory="$2"
if [[ ! "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
    echo "error: '$version' isn't a release version, such as 0.1.1" >&2
    exit 1
fi
if [[ -e "$directory" ]]; then
    echo "error: $directory exists already" >&2
    exit 1
fi

mkdir -p "$directory"
curl -fsSL --retry 3 \
    "https://github.com/snofla/swift-affected-tests/archive/refs/tags/$version.tar.gz" |
    tar -xzf - -C "$directory" --strip-components=1 \
        "swift-affected-tests-$version/Plugins/AffectedTestsPlugin"
if [[ ! -d "$directory/Plugins/AffectedTestsPlugin" ]]; then
    echo "error: release $version has no Plugins/AffectedTestsPlugin" >&2
    exit 1
fi
