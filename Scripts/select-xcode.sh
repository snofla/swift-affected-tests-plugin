#!/usr/bin/env bash
# Copied from swift-affected-tests' Scripts/select-xcode.sh, with only this line added.
# Prints DEVELOPER_DIR=<path> for the newest Xcode in /Applications whose Swift
# has the version given, e.g. 6.2, for a CI job to append to $GITHUB_ENV.
# Exits 1, listing every Xcode and its Swift, when none has it. APPLICATIONS
# names another folder to look in, for testing.
#
#   Scripts/select-xcode.sh 6.2 >> "$GITHUB_ENV"
set -euo pipefail

WANTED="${1:?usage: Scripts/select-xcode.sh SWIFT_VERSION}"

APPLICATIONS="${APPLICATIONS:-/Applications}"

shopt -s nullglob
xcodes=("$APPLICATIONS"/Xcode*.app)
found=""
listing=""
for xcode in $(printf '%s\n' "${xcodes[@]}" | sort -V -r); do
    version="$(DEVELOPER_DIR="$xcode/Contents/Developer" xcrun swift --version 2>/dev/null \
        | sed -n 's/.*Swift version \([0-9][0-9.]*\).*/\1/p' | head -1)"
    listing+="  $xcode: Swift ${version:-unknown}"$'\n'
    if [[ -z "$found" && ( "$version" == "$WANTED" || "$version" == "$WANTED".* ) ]]; then
        found="$xcode"
    fi
done

if [[ -z "$found" ]]; then
    echo "error: no Xcode with Swift $WANTED; found:" >&2
    printf '%s' "$listing" >&2
    exit 1
fi
echo "Selected $found for Swift $WANTED; found:" >&2
printf '%s' "$listing" >&2
echo "DEVELOPER_DIR=$found/Contents/Developer"
