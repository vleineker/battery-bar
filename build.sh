#!/bin/bash
# Builds build/BatteryBar.app from source. Usage: ./build.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
APP="$ROOT/build/BatteryBar.app"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$ROOT/Resources/Info.plist" "$APP/Contents/Info.plist"
cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

# Universal binary (Apple Silicon and Intel); falls back to arm64 only if x86_64 fails.
BIN="$APP/Contents/MacOS/BatteryBar"
swiftc -O -target arm64-apple-macosx13.0 "$ROOT/Sources/main.swift" -o "$BIN-arm64"
if swiftc -O -target x86_64-apple-macosx13.0 "$ROOT/Sources/main.swift" -o "$BIN-x86_64" 2>/dev/null; then
  lipo -create -output "$BIN" "$BIN-arm64" "$BIN-x86_64"
  rm "$BIN-arm64" "$BIN-x86_64"
else
  echo "WARNING: x86_64 build failed, binary is arm64 only" >&2
  rm -f "$BIN-x86_64"
  mv "$BIN-arm64" "$BIN"
fi

codesign -s - "$APP"

echo "Built: $APP"
