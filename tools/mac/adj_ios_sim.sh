#!/bin/bash
# Builds the GMAdjust demo (Autotest config) for the iOS SIMULATOR and runs its full autotest there.
#     bash tools/mac/sn_ios_sim.sh [work folder]
# Never touches a real device: it creates (or reuses) its own simulator "gmadjust_autotest_sim".
# The Mac has no CocoaPods, so instead of `pod 'Adjust'` the app links Adjust's static xcframework
# (third_party/AdjustSdk.xcframework, from tools/mac/fetch_adjust_ios.sh) through OTHER_LDFLAGS.
# Known limit (2026-12): the iOS 27 simulator refuses GameMaker 2024.14 apps ("UIScene life cycle is required"),
# so on the macmini this script proves the app builds and links; the run step only works with an older runtime.
# Steps: GMAdjust.xcframework (CMake preset ios-xcframework-release) -> Igor "ios Package" (makes the Xcode project;
# signing is not needed) -> xcodebuild for the simulator without signing -> install, launch, read the log.
set -u
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
WORK="${1:-/tmp/gmadjust_autotest_ios}"
SIM_NAME="gmadjust_autotest_sim"
BUNDLE="com.kaguva.adjustdemo"
export PATH="$HOME/tools/bin:$PATH"
RT=$(ls -d /Users/Shared/GameMakerStudio2/Cache/runtimes/runtime-* | sort -V | tail -1)
IGOR="$RT/bin/igor/osx/arm64/Igor"
UF=$(dirname "$(ls -t "$HOME/Library/Application Support/GameMakerStudio2"/*/licence.plist | head -1)")
OUT="$WORK/out"
rm -rf "$WORK"; mkdir -p "$WORK/proj" "$OUT"

echo "== xcframework"
EXT="$ROOT/source/GMAdjust_gml/extensions/GMAdjust/source"
(cd "$EXT" && cmake --preset ios-xcframework-release > "$OUT/cmake.log" 2>&1 \
    && cmake --build out/build/ios-xcframework-release --config Release --target package_ios_xcframework >> "$OUT/cmake.log" 2>&1) \
    || { echo "XCFRAMEWORK BUILD FAILED"; grep -E "error" "$OUT/cmake.log" | head -20; exit 1; }
grep -E "warning:" "$OUT/cmake.log" | grep -v "has no symbols" | sort -u | head -10

echo "== igor ($(basename "$RT"))"
# build a copy of the project, never the repo folder (Igor writes beside it)
cp -R "$ROOT/source/GMAdjust_gml/." "$WORK/proj/"
rm -rf "$WORK/proj/extensions/GMAdjust/source/out"
(cd "$WORK" && "$IGOR" -j=8 "--project=$WORK/proj/GMAdjust.yyp" --config=Autotest "--rp=$RT" "--uf=$UF" \
    "--cache=$WORK/cache" "--temp=$WORK/temp" "--of=$WORK/bin/game.ios" "--tf=$WORK/bin/GMAdjust.ipa" -r=VM -- ios Package \
    > "$OUT/igor.log" 2>&1)
XP="$WORK/bin/GMAdjust"
[ -d "$XP/GMAdjust.xcodeproj" ] || { echo "IGOR MADE NO XCODE PROJECT"; grep -iE "error" "$OUT/igor.log" | head -20; exit 1; }
# Igor leaves Fw/ empty when it runs on the Mac itself (the IDE unzips the framework when it builds remotely)
unzip -q -o "$WORK/proj/extensions/GMAdjust/iOSSourceFromMac/GMAdjust.zip" -d "$XP/Fw"

ADJ="$EXT/third_party/AdjustSdk.xcframework"
[ -d "$ADJ" ] || bash "$ROOT/tools/mac/fetch_adjust_ios.sh"
SIMSLICE=$(ls -d "$ADJ"/ios-*simulator | head -1)
[ -d "$SIMSLICE/AdjustSdk.framework" ] || { echo "NO ADJUST SIMULATOR SLICE in $ADJ"; exit 1; }
# Igor's Podfile asks for the Adjust pod; without CocoaPods the project builds without it
rm -f "$XP/Podfile"

echo "== xcodebuild (simulator, no signing, Adjust linked by hand)"
# Xcode 27 builds the simulator from iOS 15; the game's own minimum (options_ios) is 15.0 too
(cd "$XP" && xcodebuild -project GMAdjust.xcodeproj -scheme GMAdjust -configuration Release -sdk iphonesimulator \
    -destination "generic/platform=iOS Simulator" -derivedDataPath "$WORK/dd" CODE_SIGNING_ALLOWED=NO \
    IPHONEOS_DEPLOYMENT_TARGET=15.0 "FRAMEWORK_SEARCH_PATHS=\$(inherited) $SIMSLICE"     "OTHER_LDFLAGS=\$(inherited) -ObjC -framework AdjustSdk -framework AdSupport -framework StoreKit -weak_framework AdServices -weak_framework AppTrackingTransparency" build > "$OUT/xcodebuild.log" 2>&1)
APP="$WORK/dd/Build/Products/Release-iphonesimulator/GMAdjust.app"
if ! grep -q "BUILD SUCCEEDED" "$OUT/xcodebuild.log"; then
    echo "XCODEBUILD FAILED"; grep -E "error:|Undefined symbols|referenced from" "$OUT/xcodebuild.log" | sort -u | head -30; exit 1
fi
echo "build ok"

echo "== simulator"
UDID=$(xcrun simctl list devices | grep " $SIM_NAME (" | head -1 | sed -E 's/.*\(([0-9A-F-]{36})\).*/\1/')
if [ -z "$UDID" ]; then
    RUNTIME=$(xcrun simctl list runtimes | grep -E "^iOS " | grep -v unavailable | tail -1 | sed -E 's/.* - (com\.apple\.[^ ]+).*/\1/')
    # a current model: the list is sorted by name, so "iPhone 7" would come last and the newest runtime refuses it
    TYPE=$(xcrun simctl list devicetypes | grep -E "^iPhone 17 \(" | head -1 | sed -E 's/.*\((com\.apple\.[^)]+)\).*/\1/')
    [ -n "$TYPE" ] || TYPE=$(xcrun simctl list devicetypes | grep -E "^iPhone 1[5-9] \(" | tail -1 | sed -E 's/.*\((com\.apple\.[^)]+)\).*/\1/')
    UDID=$(xcrun simctl create "$SIM_NAME" "$TYPE" "$RUNTIME")
    echo "created $SIM_NAME $UDID ($TYPE, $RUNTIME)"
fi
xcrun simctl boot "$UDID" 2>/dev/null
xcrun simctl bootstatus "$UDID" -b > /dev/null 2>&1
xcrun simctl uninstall "$UDID" "$BUNDLE" 2>/dev/null
xcrun simctl install "$UDID" "$APP" || { echo "INSTALL FAILED"; exit 1; }
xcrun simctl launch --console-pty "$UDID" "$BUNDLE" > "$OUT/console.log" 2>&1 &
LPID=$!

echo "== waiting for the autotest"
DATA=""
SECS=0
while [ $SECS -lt 240 ]; do
    sleep 2; SECS=$((SECS + 2))
    [ -z "$DATA" ] && DATA=$(xcrun simctl get_app_container "$UDID" "$BUNDLE" data 2>/dev/null)
    LOG=$( [ -n "$DATA" ] && find "$DATA" -name "gmadjust_autotest_log.txt" 2>/dev/null | head -1)
    if [ -n "$LOG" ] && grep -q "^RESULT " "$LOG"; then break; fi
done
xcrun simctl terminate "$UDID" "$BUNDLE" 2>/dev/null
kill $LPID 2>/dev/null
if [ -n "${LOG:-}" ]; then cp "$LOG" "$OUT/"; cat "$LOG"; else echo "NO gmadjust_autotest_log.txt after ${SECS}s"; grep -iE "error|exception|crash" "$OUT/console.log" | head -20; fi
xcrun simctl shutdown "$UDID" 2>/dev/null
echo "output: $OUT"
