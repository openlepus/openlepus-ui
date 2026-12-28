#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
case "$#:$*" in
  0:) node tools/specgen.cjs
      node tools/browser-ffi.cjs
      moon fmt browser/interop_js.mbt
      moon fmt css/generated.mbt css/style.mbt css/generated_wbtest.mbt ;;
  1:--probe|1:--families) node tools/specgen.cjs "$1" ;;
  *) echo 'Usage: generate.sh [--probe|--families]' >&2; exit 2 ;;
esac
