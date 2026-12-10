#!/usr/bin/env bash
set -euo pipefail
site=$(cd "$(dirname "$0")" && pwd)
source_tree=${1:-"$site/../puffer"}
weights=${2:-"$source_tree/.archive/build/pogema-warehouse-retention/checkpoints/pogema/warehouse_retention/0000001275068416.bin"}
source_tree=$(cd "$source_tree" && pwd)
[[ -f $weights ]] || { echo "Missing Prior Mixed weights: $weights" >&2; exit 1; }
weights=$(cd "$(dirname "$weights")" && pwd)/$(basename "$weights")
cd "$source_tree"
raylib=${RAYLIB_WEB_DIR:-raylib-5.5_webassembly}
[[ -f $raylib/lib/libraylib.a ]] || { echo "Missing raylib 5.5 WebAssembly archive: $raylib" >&2; exit 1; }
mkdir -p "$site/docs"
output=$(mktemp -d)
trap 'rm -rf "$output"' EXIT
bundle=sim-v3
emcc src/puffercpu.c "$raylib/lib/libraylib.a" -O3 \
  -I. -Isrc -Ivendor -I"$raylib/include" \
  -DPLATFORM_WEB -DGRAPHICS_API_OPENGL_ES3 -DPUFFERCPU_EVAL_MAIN \
  '-DENV_HEADER="ocean/pogema/pogema.h"' '-DPUFFER_ENV_NAME="pogema"' \
  -DPOGEMA_DEFAULT_SPS=8 -DPOGEMA_WEB_SPEED_SLIDER \
  -sUSE_GLFW=3 -sUSE_WEBGL2=1 -sASYNCIFY -sFORCE_FILESYSTEM=1 \
  -sINITIAL_MEMORY=32MB -sALLOW_MEMORY_GROWTH -sSTACK_SIZE=512KB \
  --js-library "$site/vsync.js" --shell-file "$site/shell.html" \
  --preload-file config/default.ini@config/default.ini \
  --preload-file config/pogema.ini@config/pogema.ini \
  --preload-file "$site/pogema_web.ini@config/pogema_web.ini" \
  --preload-file "$weights@resources/pogema/pogema_weights.bin" \
  -o "$output/$bundle.html"
mv "$output/$bundle.html" "$site/docs/index.html"
mv "$output/$bundle."{data,js,wasm} "$site/docs/"
