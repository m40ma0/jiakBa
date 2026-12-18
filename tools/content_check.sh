#!/bin/sh
set -eu

repo_root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
cd "$repo_root"
binary_path="${TMPDIR:-/tmp}/jiakba-content-check-$$"
trap 'rm -f "$binary_path"' EXIT HUP INT TERM

swiftc JiakBa.swiftpm/Model/*.swift JiakBa.swiftpm/Content/*.swift tools/ContentCheck.swift -o "$binary_path"
"$binary_path"
