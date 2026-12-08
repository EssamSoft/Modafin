#!/bin/bash
set -euo pipefail

project_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
build_dir="$project_dir/.build"
mkdir -p "$build_dir"

stage="$(mktemp -d "$build_dir/stage.XXXXXX")"
trap 'rm -rf "$stage"' EXIT

app="$stage/Modafin.app"
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "$project_dir/Resources/Info.plist" "$app/Contents/Info.plist"
cp "$project_dir/Resources/AppIcon.icns" "$app/Contents/Resources/AppIcon.icns"

for architecture in arm64 x86_64; do
    xcrun --sdk macosx swiftc \
        -target "${architecture}-apple-macos12.0" -O \
        -module-cache-path "$build_dir/module-cache-$architecture" \
        "$project_dir/Sources/SleepSetting.swift" \
        "$project_dir/Sources/ModafinApp.swift" \
        -o "$stage/Modafin-$architecture"
done

lipo -create "$stage/Modafin-arm64" "$stage/Modafin-x86_64" \
    -output "$app/Contents/MacOS/Modafin"
codesign --force --sign - "$app"
codesign --verify --strict "$app"

destination="$build_dir/Modafin.app"
ditto "$app" "$destination"
codesign --verify --strict "$destination"
printf '%s\n' "$destination"
