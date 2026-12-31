#!/bin/bash
set -eu
cd "$(dirname "$0")"
blood check
blood lint
blood test
blood build --release --emit staticlib --emit-header pulp.h -o libpulp.a
mkdir -p build
work=$(mktemp -d "$PWD/build/bundle.XXXXXX")
app="$work/Pulp.app/Contents"
mkdir -p "$app"/{MacOS,Resources}
cp mac/Info.plist "$app/"
cp Assets/*.lzfse "$app/Resources/"
cp Assets/*.m4a "$app/Resources/"
if test -f Art/Pulp.icns; then cp Art/Pulp.icns "$app/Resources/"; fi
clang -fobjc-arc -O2 -mmacosx-version-min=15.0 -framework Cocoa -framework QuartzCore -framework AVFoundation -framework Carbon mac/Pulp.m libpulp.a -o "$app/MacOS/Pulp"
strip -x "$app/MacOS/Pulp"
codesign --force --sign - "$work/Pulp.app"
codesign --verify --strict "$work/Pulp.app"
if test -e Pulp.app; then mv Pulp.app "$work/previous.app"; fi
mv "$work/Pulp.app" Pulp.app
