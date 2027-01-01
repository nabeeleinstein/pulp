#!/bin/bash
# Put the Pulp.app from ./build.sh into a drag-to-install disk image.
set -eu
cd "$(dirname "$0")"
codesign --verify --strict Pulp.app
version=$(plutil -extract CFBundleShortVersionString raw Pulp.app/Contents/Info.plist)
mkdir -p build
work=$(mktemp -d "$PWD/build/dmg.XXXXXX")
mkdir "$work/files"
cp -R Pulp.app "$work/files/"
ln -s /Applications "$work/files/Applications"
# Blood refuses to build beside a folder that holds this link.
trap 'rm -f "$work/files/Applications"' EXIT
hdiutil create -quiet -volname "Pulp $version" -srcfolder "$work/files" -fs HFS+ -format UDRW "$work/draft.dmg"
# Finder arranges the window. Without permission to control Finder, the image still works.
mount=$(hdiutil attach -noautoopen "$work/draft.dmg" | sed -n 's|.*\(/Volumes/.*\)|\1|p')
osascript - "$(basename "$mount")" <<'SCRIPT' || echo "Finder layout skipped"
on run names
  with timeout of 20 seconds
    tell application "Finder" to tell disk (item 1 of names)
      open
      tell container window
        set current view to icon view
        set toolbar visible to false
        set statusbar visible to false
        set bounds to {300, 200, 820, 520}
      end tell
      set icon size of icon view options of container window to 128
      set text size of icon view options of container window to 14
      set arrangement of icon view options of container window to not arranged
      set position of item "Pulp.app" to {140, 140}
      set position of item "Applications" to {380, 140}
      update without registering applications
      delay 1
      close
    end tell
  end timeout
end run
SCRIPT
sync
hdiutil detach -quiet "$mount" || { sleep 2; hdiutil detach -quiet "$mount"; }
hdiutil convert -quiet "$work/draft.dmg" -format UDZO -imagekey zlib-level=9 -o "$work/Pulp-$version.dmg"
hdiutil verify -quiet "$work/Pulp-$version.dmg"
mv -f "$work/Pulp-$version.dmg" .
echo "Pulp-$version.dmg"
shasum -a 256 "Pulp-$version.dmg"
