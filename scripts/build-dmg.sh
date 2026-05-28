#!/usr/bin/env bash
set -euo pipefail

PROJECT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT="$PROJECT_ROOT/MeetingNyan.xcodeproj"
SCHEME="MeetingNyan"
VERSION="${1:-1.0}"
DIST="$PROJECT_ROOT/dist"

echo "▶ Building $SCHEME $VERSION (Release)..."
xcodebuild \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  build

# Locate the built app in Xcode's default DerivedData
APP=$(find ~/Library/Developer/Xcode/DerivedData -name "MeetingNyan.app" \
  -path "*/Release/*" ! -path "*/SourcePackages/*" 2>/dev/null | head -1)

if [ -z "$APP" ] || [ ! -d "$APP" ]; then
  echo "✖ Could not find MeetingNyan.app in DerivedData"
  exit 1
fi

echo "  App: $APP"

echo "▶ Staging..."
STAGING="$(mktemp -d)/stage"
mkdir -p "$STAGING"
cp -r "$APP" "$STAGING/MeetingNyan.app"

echo "▶ Creating DMG..."
mkdir -p "$DIST"
DMG="$DIST/MeetingNyan-$VERSION.dmg"

create-dmg \
  --volname "MeetingNyan $VERSION" \
  --window-pos 200 120 \
  --window-size 560 340 \
  --icon-size 128 \
  --icon "MeetingNyan.app" 140 160 \
  --hide-extension "MeetingNyan.app" \
  --app-drop-link 420 160 \
  "$DMG" \
  "$STAGING" || {
    # create-dmg exits non-zero when no signing identity — DMG is still valid
    [ -f "$DMG" ] || exit 1
  }

echo "▶ Cleaning up..."
rm -rf "$(dirname "$STAGING")"

echo "✔ Done: $DMG ($(du -sh "$DMG" | cut -f1))"
