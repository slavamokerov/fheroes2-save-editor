#!/usr/bin/env bash
# Gate step: configure, build and run the whole test suite. The same commands
# CI runs, so a green local gate means a green CI build.
set -euo pipefail

cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_CXX_FLAGS="-Werror"
cmake --build build -j 8
ctest --test-dir build --output-on-failure
