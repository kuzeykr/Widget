#!/bin/zsh
set -e

PROJECT="AestheticWidgets.xcodeproj"
SCHEME="AestheticWidgets"
ARCHIVE_PATH="build/AuraWidgets.xcarchive"
EXPORT_PATH="build/ipa"

mkdir -p build
xcodebuild -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -archivePath "$ARCHIVE_PATH" \
  archive

cat > build/export-options.plist <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>method</key><string>development</string>
    <key>signingStyle</key><string>automatic</string>
    <key>compileBitcode</key><false/>
</dict>
</plist>
PLIST

rm -rf "$EXPORT_PATH"
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportPath "$EXPORT_PATH" \
  -exportOptionsPlist build/export-options.plist

echo "IPA: $EXPORT_PATH"
