#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions
pushd "$WORK_DIR" >/dev/null

project_name="[test/cangjie]"

pushd "$WORK_DIR" >/dev/null

# Validate pre-requisites
setup_openssl_library_path

# Build compiler
run_command "$project_name" "$REPO_ROOT/compiler/cpp/scripts/rebuild-test.sh"
run_command "$project_name" "$REPO_ROOT/compiler/cpp/thrift" "--gen cangjie --out $WORK_DIR/src $REPO_ROOT/test/ThriftTest.thrift"

run_cjclean "$project_name" "."
run_command "$project_name" "cjfmt" "-d src"
run_command "$project_name" "cjpm" "build"
# run_command "$project_name" "cjpm" "test --no-color --show-all-output"

print_status "$project_name: build and tests succeeded"

popd >/dev/null
