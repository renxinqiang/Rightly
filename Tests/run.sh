#!/bin/zsh
set -euo pipefail
cd "$(dirname "$0")/.."
OUT="$(mktemp -d)"
trap 'rm -rf "$OUT"' EXIT
swiftc -sdk "$(xcrun --show-sdk-path)" -target arm64-apple-macosx14.0 -o "$OUT/tests" Tests/main.swift Shared/Shared.swift
"$OUT/tests"
