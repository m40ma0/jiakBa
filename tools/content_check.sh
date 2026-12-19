#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_root"
binary_path="${TMPDIR:-/tmp}/jiakba-content-check-$$"
module_cache_dir=$(mktemp -d "${TMPDIR:-/tmp}/jiakba-content-modules.XXXXXX")
trap 'rm -f "$binary_path"; rm -rf "$module_cache_dir"' EXIT HUP INT TERM

playground_sdk="/Applications/Swift Playground.app/Contents/Developer/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
if [ -d "$playground_sdk" ]; then
    sdk_path="$playground_sdk"
else
    sdk_path=$(xcrun --sdk macosx --show-sdk-path)
fi

swiftc -module-cache-path "$module_cache_dir" -sdk "$sdk_path" \
    JiakBa.swiftpm/Model/*.swift JiakBa.swiftpm/Content/*.swift tools/ContentCheck.swift -o "$binary_path"
"$binary_path"
