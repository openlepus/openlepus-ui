#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
case "${1:-}" in
  browser) ;;
  host|live) moon build "tests/fixtures/$1" --target wasm-gc --release --deny-warn ;;
  *) echo 'Usage: test-browser.sh browser|host|live' >&2; exit 2 ;;
esac
exec node "tests/browser/$1.cjs"
