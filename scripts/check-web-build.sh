#!/usr/bin/env bash
# Gate step: run the Emscripten build the Pages workflow runs, so a push
# cannot break the web deploy. Requires the Emscripten SDK (em++ on PATH);
# the clear error is intentional — install emsdk before pushing web changes.
set -euo pipefail

if ! command -v em++ >/dev/null 2>&1; then
    echo "error: em++ not found — install the Emscripten SDK to check the web build locally" >&2
    exit 1
fi
./web/build.sh
