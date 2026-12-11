#!/bin/bash
# Builds "MTS to MP4.app" from the sources in src/.
set -euo pipefail

cd "$(dirname "$0")"
APP="MTS to MP4.app"

rm -rf "$APP"
osacompile -o "$APP" src/app.applescript 2>/dev/null
cp src/convert.sh "$APP/Contents/Resources/"
chmod +x "$APP/Contents/Resources/convert.sh"
/usr/libexec/PlistBuddy -c "Add :CFBundleIdentifier string local.mts-to-mp4" "$APP/Contents/Info.plist"
codesign --force --deep -s - "$APP" 2>/dev/null

if ! command -v ffmpeg >/dev/null && [ ! -x /opt/homebrew/bin/ffmpeg ] && [ ! -x /usr/local/bin/ffmpeg ]; then
  echo "Note: ffmpeg isn't installed. Run: brew install ffmpeg"
fi

echo "Built: $PWD/$APP"
