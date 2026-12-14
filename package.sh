#!/bin/sh
# Builds a universal Gridminal.app and zips it for GitHub Releases: dist/Gridminal-<version>.zip
set -e
cd "$(dirname "$0")"
UNIVERSAL=1 NO_INSTALL=1 ./build.sh
mkdir -p dist
ZIP=dist/Gridminal-$(cat VERSION).zip
rm -f "$ZIP"
ditto -c -k --sequesterRsrc --keepParent Gridminal.app "$ZIP"
lipo -archs Gridminal.app/Contents/MacOS/Gridminal
echo "$ZIP  $(du -h "$ZIP" | cut -f1)"
