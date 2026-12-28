#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$PWD/node_modules/.bin:$PATH"
mkdir -p .local
stage=$(mktemp -d .local/bundle.XXXXXXXX)
trap 'rm -rf "$stage"' EXIT
moon build examples/console examples/history examples/child --target js --release --deny-warn
for name in first second; do
  moon run examples/bundle --target native --deny-warn -- "$stage/$name"
done
diff -r "$stage/first" "$stage/second"
node tests/browser/bundle.cjs "$stage/first"
