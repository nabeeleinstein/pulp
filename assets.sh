#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p Assets build/Texture.app/Contents/{MacOS,Resources}
cp Art/Reference.png build/Texture.app/Contents/Resources/
clang -fobjc-arc -O2 -framework Cocoa mac/Texture.m -o build/Texture.app/Contents/MacOS/Texture
build/Texture.app/Contents/MacOS/Texture
for audio in Sounds/*.wav; do
    ffmpeg -loglevel error -y -i "$audio" -c:a alac "Assets/$(basename "$audio" .wav).m4a"
done
