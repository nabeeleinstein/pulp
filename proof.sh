#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p build/Proof.app/Contents/{Resources,MacOS}
cp Assets/Glass.lzfse build/Proof.app/Contents/Resources/
clang -fobjc-arc -O2 -framework Cocoa mac/proof.m libpulp.a -o build/Proof.app/Contents/MacOS/Proof
build/Proof.app/Contents/MacOS/Proof
