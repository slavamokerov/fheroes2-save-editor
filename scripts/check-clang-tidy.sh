#!/usr/bin/env bash
# Gate step: clang-tidy on the given files against the project's
# compile_commands.json (the configure inside regenerates it, so the database
# always matches the tree).
set -euo pipefail

cmake -S . -B build -G Ninja -DCMAKE_BUILD_TYPE=Release >/dev/null

# The pinned clang-tidy (pypi, plain LLVM build) does not know Apple's
# default SDK location; the compile database has no -isysroot because
# Apple clang finds the SDK on its own. Point clang-tidy at it explicitly.
extra_args=()
if [[ "$(uname)" == "Darwin" ]]; then
    sdk="$(xcrun --show-sdk-path)"
    extra_args+=(--extra-arg-before="-isysroot${sdk}")
fi

exec clang-tidy -p build "${extra_args[@]}" "$@" --quiet
