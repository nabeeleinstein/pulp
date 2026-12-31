#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p build/Pulp.iconset build/Icon.app/Contents/{Resources,MacOS}
cp Assets/Glass.lzfse build/Icon.app/Contents/Resources/
clang -fobjc-arc -O2 -framework Cocoa mac/Icon.m libpulp.a -o build/Icon.app/Contents/MacOS/Icon
build/Icon.app/Contents/MacOS/Icon
iconutil -c icns build/Pulp.iconset -o Art/Pulp.icns
