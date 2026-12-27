#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
unset MOON_WORK
mkdir -p .local
trial=$(mktemp -d .local/preview.XXXXXXXX)
trap 'rm -rf "$trial"' EXIT
mkdir -p "$trial/author/theme" "$trial/site"
echo 'members = ["../..","./author"]' > "$trial/moon.work"
printf '%s\n' 'name = "preview/author"' 'import { "openlepus/ui@0.0.1" }' > "$trial/author/moon.mod"
cp examples/network/{moon.pkg,styles.mbt} "$trial/author/theme/"
moon build tools/css --target native --release
cp _build/native/release/build/tools/css/css.exe "$trial/css"
(
  cd "$trial/author"
  ../css build ../site/styles theme
  ../css check ../site/styles theme
)
echo 'name = "preview/site"' > "$trial/site/moon.mod"
printf '%s\n' 'import { "preview/site/styles/theme" }' 'pkgtype(kind: "executable")' > "$trial/site/moon.pkg"
cp tests/fixtures/preview/main.mbt.in "$trial/site/main.mbt"
MOON_WORK=off moon -C "$trial/site" run . --target native | grep -F '<main class="a">'
grep -Fq '.a:hover' "$trial/site/styles/style.css"
