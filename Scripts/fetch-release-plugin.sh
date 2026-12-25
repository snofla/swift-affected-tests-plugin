#!/usr/bin/env bash
# Writes the plugin's source as release VERSION of swift-affected-tests has it,
# from the source archive of the release's tag, into DIRECTORY, as
# DIRECTORY/Plugins/AffectedTestsPlugin, and the release's documents as
# DIRECTORY/Documentation, when it has them: no release before 0.2.0 does
# (row 74 there). The release's CHANGELOG.md and KNOWN-ISSUES.md go to
# DIRECTORY too, each when the release has it: every release has the
# changelog, and 0.3.0 is the first with the known issues. DIRECTORY must
# not exist yet.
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
archive="$(mktemp)"
trap 'rm -f "$archive"' EXIT
curl -fsSL --retry 3 -o "$archive" \
    "https://github.com/snofla/swift-affected-tests/archive/refs/tags/$version.tar.gz"
root="swift-affected-tests-$version"
tar -xzf "$archive" -C "$directory" --strip-components=1 "$root/Plugins/AffectedTestsPlugin"
if [[ ! -d "$directory/Plugins/AffectedTestsPlugin" ]]; then
    echo "error: release $version has no Plugins/AffectedTestsPlugin" >&2
    exit 1
fi
# The whole listing is read, not stopped at the first match, so that tar
# doesn't fail on a closed pipe.
listing="$(tar -tzf "$archive")"
if grep "^$root/Documentation/" <<< "$listing" > /dev/null; then
    tar -xzf "$archive" -C "$directory" --strip-components=1 "$root/Documentation"
fi
for document in CHANGELOG.md KNOWN-ISSUES.md; do
    if grep -qxF "$root/$document" <<< "$listing"; then
        tar -xzf "$archive" -C "$directory" --strip-components=1 "$root/$document"
    fi
done
