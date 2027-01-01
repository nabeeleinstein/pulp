#!/bin/bash
# Check, test and build Pulp.app in this folder.
set -eu
cd "$(dirname "$0")"
blood check
blood lint
blood test
mkdir -p build
work=$(mktemp -d "$PWD/build/bundle.XXXXXX")
app="$work/Pulp.app/Contents"
mkdir -p "$app"/{MacOS,Resources}
cp Native/Info.plist "$app/"
cp Assets/*.m4a Assets/Glass.lzfse Art/Pulp.icns "$app/Resources/"
blood build --release -o "$app/MacOS/Pulp"
codesign --force --sign - "$work/Pulp.app"
codesign --verify --strict "$work/Pulp.app"
if test -e Pulp.app; then mv Pulp.app "$work/previous.app"; fi
mv "$work/Pulp.app" Pulp.app
