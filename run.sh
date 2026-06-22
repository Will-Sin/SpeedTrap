#!/bin/bash
set -e
cd "$(dirname "$0")"

swift build 2>&1

BINARY=".build/debug/FocusSession"
APP="FocusSession.app"
CONTENTS="$APP/Contents"

rm -rf "$APP"
mkdir -p "$CONTENTS/MacOS"
cp "$BINARY" "$CONTENTS/MacOS/FocusSession"
cp "Sources/FocusSession/Info.plist" "$CONTENTS/Info.plist"

open "$APP"
