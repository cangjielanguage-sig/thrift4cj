#!/usr/bin/env bash

set -eu
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR" && pwd)
source "$REPO_ROOT/scripts/bash-functions.sh" # Load common functions

pushd "$WORK_DIR" >/dev/null

project_name="[cangjie-build-test-via-cmake]"

remove_directory "$project_name" "cmake-build"

# Configure
cmake -S . -B cmake-build       \
    -DWITH_CANGJIE=ON           \
    -DWITH_JAVA=ON              \
    -DWITH_CPP=OFF              \
    -DWITH_NODEJS=OFF           \
    -DWITH_JAVASCRIPT=OFF       \
    -DWITH_PYTHON=OFF           \
    -DWITH_ZLIB=ON              \
    -DBUILD_TUTORIALS=OFF       \
    -DCMAKE_CXX_STANDARD=17     \
    -DCMAKE_BUILD_TYPE=Release

# Build
cmake --build cmake-build --config Release

print_status "$project_name: build and tests succeeded"

popd >/dev/null
