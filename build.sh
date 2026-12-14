#!/bin/sh
# Builds Gridminal.app next to this script.
set -e
cd "$(dirname "$0")"
# UNIVERSAL=1 builds for Apple Silicon and Intel (used for releases).
if [ -n "$UNIVERSAL" ]; then
  swift build -c release --arch arm64 --arch x86_64 > .build/universal.log 2>&1 || { cat .build/universal.log; exit 1; }
  BIN=.build/out/Products/Release
else
  swift build -c release
  BIN=.build/release
fi
VERSION=$(cat VERSION)
BUILD=$(( $(cat .build-number 2>/dev/null || echo 0) + 1 ))
echo $BUILD > .build-number
APP=Gridminal.app/Contents
mkdir -p $APP/MacOS $APP/Resources
rm -f $APP/MacOS/Gridminal   # new file, so a running copy is not disturbed
cp $BIN/Gridminal $APP/MacOS/
cp -R $BIN/*.bundle $APP/Resources/ 2>/dev/null || true
cp CHANGELOG.md $APP/Resources/
cp Resources/completions.json $APP/Resources/
cp icon/AppIcon.icns $APP/Resources/
cat > $APP/Info.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleExecutable</key><string>Gridminal</string>
<key>CFBundleIdentifier</key><string>local.gridminal</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>CFBundleName</key><string>Gridminal</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>$BUILD</string>
<key>NSHumanReadableCopyright</key><string>Terminal engine: SwiftTerm (MIT)</string>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - Gridminal.app
echo "Gridminal $VERSION (build $BUILD)"

# Install into /Applications (NO_INSTALL=1 skips). Copied beside the old one first, then swapped,
# so a copy that is running keeps working until it is quit.
if [ -z "$NO_INSTALL" ]; then
  rm -rf /Applications/Gridminal.app.new
  ditto Gridminal.app /Applications/Gridminal.app.new
  rm -rf /Applications/Gridminal.app
  mv /Applications/Gridminal.app.new /Applications/Gridminal.app
  echo "Installed in /Applications. Quit Gridminal (⌘Q) and open it again to use this build."
fi
