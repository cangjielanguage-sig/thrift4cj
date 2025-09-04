#!/usr/bin/env bash

set -eu
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

pushd "$WORK_DIR" >/dev/null

project_name="project [lib/cangjie]"

run_cjlint "$project_name" "." 

popd >/dev/null
