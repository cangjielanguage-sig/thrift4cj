#!/usr/bin/env bash

set -eu
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

pushd "$WORK_DIR" >/dev/null

project_name="[compiler]"

echo "$project_name: starting clean"

# Clean build directory
remove_directory "$project_name" "./cmake-build"

print_status "$project_name: clean succeeded"

popd >/dev/null
