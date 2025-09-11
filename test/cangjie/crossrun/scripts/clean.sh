#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions
pushd "$WORK_DIR" >/dev/null

project_name="[test/cangjie/crossrun/test/cangjie]"

run_cjclean "$project_name" "$WORK_DIR/test/cangjie"
rm -r -f "$WORK_DIR/test/log"

popd >/dev/null

print_status "$project_name: clean succeeded"
