#!/bin/bash
set -e

SCHEME="StitchNCut"
PROJECT="StitchNCut.xcodeproj"
ARCHIVE_PATH="build/StitchNCut.xcarchive"
EXPORT_PATH="build/export"
API_KEY="YC5HT34Q9F"
API_ISSUER="69a6de89-6493-47e3-e053-5b8c7c11a4d1"

echo "==> Archiving..."
xcodebuild archive \
  -project "$PROJECT" \
  -scheme "$SCHEME" \
  -configuration Release \
  -archivePath "$ARCHIVE_PATH" \
  | xcpretty 2>/dev/null || true

echo "==> Exporting IPA..."
xcodebuild -exportArchive \
  -archivePath "$ARCHIVE_PATH" \
  -exportOptionsPlist ExportOptions.plist \
  -exportPath "$EXPORT_PATH"

echo "==> Uploading to TestFlight..."
xcrun altool --upload-app \
  --type ios \
  --file "$EXPORT_PATH/$SCHEME.ipa" \
  --apiKey "$API_KEY" \
  --apiIssuer "$API_ISSUER"

echo "==> Done! Check App Store Connect / TestFlight for processing status."
