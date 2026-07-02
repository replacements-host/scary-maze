#!/bin/bash
# Run this once on the build machine to generate ScaryMaze.xcodeproj.
# Requires: Xcode 16+, Homebrew

set -e

if ! command -v xcodegen &> /dev/null; then
  echo "Installing xcodegen..."
  brew install xcodegen
fi

echo "Generating Xcode project..."
xcodegen generate

echo ""
echo "Done. Open ScaryMaze.xcodeproj in Xcode."
echo ""
echo "Before building, complete these steps in Xcode:"
echo "  1. Set your real Team and Bundle ID (Signing & Capabilities)."
echo "  2. Add scare_sound.caf to ScaryMaze/Resources/ then re-run this script"
echo "     (or drag it into Xcode manually)."
echo "  3. Drop your scare image PNG into scare_image.imageset in Assets.xcassets."
echo "  4. Add your app icon to AppIcon.appiconset."
