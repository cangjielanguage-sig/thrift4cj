#!/usr/bin/env bash

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions
pushd "$WORK_DIR" >/dev/null

project_name="[tutorial/cangjie/calculator-example]"

# Validate pre-requisites
setup_openssl_library_path

# Build Thrift compiler
"$REPO_ROOT/compiler/cpp/scripts/rebuild-test.sh"

# Generate Cangjie code from Thrift schema
export PATH="$REPO_ROOT/compiler/cpp/cmake-build/bin:$PATH"
run_command "$project_name" "thrift" "--gen cangjie -r --out ./src $REPO_ROOT/tutorial/tutorial.thrift"

# Clean, lint, format, build, test
run_cjclean "$project_name" "." 
# run_cjlint "$project_name" "." --ignore-warnings
run_command "$project_name" "cjfmt" "-d src"
run_command "$project_name" "cjpm"  "build"
run_command "$project_name" "cjpm"  "test --no-color --show-all-output"

popd >/dev/null

print_status "$project_name: build and tests succeeded"
