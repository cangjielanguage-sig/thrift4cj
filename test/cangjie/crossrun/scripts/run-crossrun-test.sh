#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/../test" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions
pushd "$WORK_DIR" >/dev/null

project_name="[test/cangjie/crossrun/test/cangjie]"
rm -f -r ./log
python3 ./test.py --server cangjie --client cangjie

popd >/dev/null

print_status "$project_name: crossrun tests succeeded"
