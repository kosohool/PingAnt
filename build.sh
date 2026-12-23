#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"
export MACOSX_DEPLOYMENT_TARGET=13.0
out=.build
mkdir -p "$out"
export CLANG_MODULE_CACHE_PATH="$PWD/$out/modules"
swiftc -swift-version 5 -warnings-as-errors Sources/Policy.swift Tests/Checks.swift -o "$out/tests"
"$out/tests"
swiftc -swift-version 5 -warnings-as-errors Sources/Policy.swift Sources/Monitor.swift Tests/Smoke.swift -o "$out/smoke"
"$out/smoke"
app="$out/PingAnt.app"
mkdir -p "$app/Contents/"{Resources,MacOS}
swiftc -swift-version 5 -warnings-as-errors -O Sources/*.swift -o "$app/Contents/MacOS/PingAnt"
cp -X Info.plist "$app/Contents/"
cp -X assets/PingAnt*.png assets/PingAnt.icns "$app/Contents/Resources/"
plutil -lint "$app/Contents/Info.plist"
codesign --force --sign - "$app"
codesign --verify --strict "$app"
echo "Built $app"
