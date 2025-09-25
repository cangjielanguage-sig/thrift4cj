#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

# Validate pre-requisites
setup_openssl_library_path

cd "$SCRIPT_DIR"
./target/release/bin/main --type client $*
# cjpm run --run-args="--type client $*"
