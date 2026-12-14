#!/bin/bash
# Downloads AdjustSdk.xcframework (Adjust ios_sdk release asset, static) into the extension's third_party folder.
# The iOS build compiles against its Objective-C headers only; the game links Adjust from CocoaPods
# (pod 'Adjust' in the extension's iOS injection), so keep both on the same version.
#     bash tools/mac/fetch_adjust_ios.sh [version]
set -euo pipefail
VERSION="${1:-5.8.2}"
HERE="$(cd "$(dirname "$0")" && pwd)"
TP="$HERE/../../source/GMAdjust_gml/extensions/GMAdjust/source/third_party"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
URL="https://github.com/adjust/ios_sdk/releases/download/v$VERSION/AdjustSdk-iOS-tvOS-Static-$VERSION.xcframework.zip"
echo "Downloading $URL"
curl -fL --retry 3 -o "$TMP/adj.zip" "$URL"
unzip -q "$TMP/adj.zip" -d "$TMP/x"
SRC="$(find "$TMP/x" -maxdepth 3 -type d -name AdjustSdk.xcframework | head -1)"
[ -n "$SRC" ] || { echo "AdjustSdk.xcframework not found in the zip" >&2; exit 1; }
rm -rf "$TP/AdjustSdk.xcframework"
cp -R "$SRC" "$TP/AdjustSdk.xcframework"
echo "Adjust $VERSION -> $TP/AdjustSdk.xcframework"
