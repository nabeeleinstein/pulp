#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p build/Smoke.app/Contents/{MacOS,Resources}
cp mac/Info.plist build/Smoke.app/Contents/
plutil -replace CFBundleIdentifier -string local.pulp.smoke build/Smoke.app/Contents/Info.plist
cp Assets/Glass.lzfse build/Smoke.app/Contents/Resources/
cp Assets/*.m4a build/Smoke.app/Contents/Resources/
clang -fobjc-arc -mmacosx-version-min=15.0 -DSMOKE -O2 -framework Cocoa -framework QuartzCore -framework AVFoundation -framework Carbon mac/Pulp.m libpulp.a -o build/Smoke.app/Contents/MacOS/Pulp
build/Smoke.app/Contents/MacOS/Pulp
