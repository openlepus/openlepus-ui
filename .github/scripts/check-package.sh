#!/usr/bin/env bash
set -euo pipefail
moon package
version=${1:-$(grep '^version = ' moon.mod | cut -d '"' -f 2)}
archive=$(realpath "_build/publish/openlepus-ui-$version.zip")
stage=$(mktemp -d)
trap 'rm -rf "$stage"' EXIT
unzip -q "$archive" -d "$stage"

# Compare the actual payload with the consumer sources in this checkout.
# Include new adapters and reject unexpected development files.
{
  printf '%s\n' LICENSE logo.svg README.md README_zh_CN.md moon.mod
  find browser compiler components css design html i18n reactive -type f \
    ! -name '*_test.mbt' ! -name '*_wbtest.mbt' \
    \( -name moon.pkg -o -name '*.mbt' -o -name '*.mbtp' -o -name '*.js' -o -name '*.md' \)
} | LC_ALL=C sort > "$stage/expected"
unzip -Z1 "$archive" | grep -v '\.mbti$' | LC_ALL=C sort | diff -u "$stage/expected" -
rm "$stage/expected"
moon -C "$stage" check --target wasm-gc --deny-warn
moon -C "$stage" check --target native --deny-warn
moon -C "$stage" check --target js --deny-warn
