#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../" && pwd)
source "$REPO_ROOT/scripts/bash-functions.sh" # Load common functions

project_name="[test/cangjie-cangjie]"

remove_directory "$project_name" "$REPO_ROOT/test/log"
"$SCRIPT_DIR/crossrun-tests.sh" --server cangjie --client cangjie
