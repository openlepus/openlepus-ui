#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
node tools/browser-ffi.cjs
moon fmt browser/interop_js.mbt
