#!/bin/bash
# Builds MagicClick.app into build/. Pass "install" to copy it to ~/Applications and open it.
#
# Signing: set SIGN_IDENTITY to a certificate name from `security find-identity -v -p codesigning`.
# A real certificate keeps the Accessibility permission across rebuilds. Without one the app is
# signed ad hoc, and you must turn the permission off and on again after each rebuild.
set -euo pipefail
cd "$(dirname "$0")/.."

APP=build/MagicClick.app
# Build each architecture independently with Apple's compiler. This avoids the
# SwiftPM/XCBuild universal graph bug (duplicate tasks and empty SWIFT_VERSION).
mkdir -p build/bin
SDK="$(xcrun --sdk macosx --show-sdk-path)"
for ARCH in arm64 x86_64; do
    echo "Compiling $ARCH (macOS 14+)"
    xcrun --sdk macosx swiftc -swift-version 5 -O -whole-module-optimization \
        -target "$ARCH-apple-macosx14.0" -sdk "$SDK" -module-name MagicClick \
        Sources/MagicClick/*.swift \
        -framework AppKit -framework Carbon -framework IOKit -framework ServiceManagement \
        -o "build/bin/MagicClick-$ARCH"
done
BIN="build/bin/MagicClick"
lipo -create build/bin/MagicClick-arm64 build/bin/MagicClick-x86_64 -output "$BIN"
lipo -verify_arch arm64 x86_64 "$BIN"

swift scripts/make-icon.swift
iconutil -c icns build/AppIcon.iconset -o build/OrbitClick.icns

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN" "$APP/Contents/MacOS/MagicClick"
cp Resources/Info.plist "$APP/Contents/Info.plist"
cp build/OrbitClick.icns "$APP/Contents/Resources/AppIcon.icns"
cp Resources/orbit-update.sh "$APP/Contents/Resources/orbit-update.sh"

IDENTITY="${SIGN_IDENTITY:--}"
if [ "$IDENTITY" = "-" ]; then
    codesign --force --options runtime --sign - "$APP"
else
    # Notarization needs a secure timestamp.
    codesign --force --options runtime --timestamp --sign "$IDENTITY" "$APP"
fi
echo "Built $APP (signed with: $IDENTITY)"

if [ "${1:-}" = "install" ]; then
    mkdir -p "$HOME/Applications"
    pkill -x MagicClick 2>/dev/null && sleep 1 || true
    rm -rf "$HOME/Applications/MagicClick.app"
    cp -R "$APP" "$HOME/Applications/MagicClick.app"
    open "$HOME/Applications/MagicClick.app"
    echo "Installed to ~/Applications/MagicClick.app"
fi
