#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions
pushd "$WORK_DIR" >/dev/null

project_name="[test/cangjie/gen_test]"

# Validate pre-requisites
setup_openssl_library_path

# Build compiler
run_command "$project_name" "$REPO_ROOT/compiler/cpp/scripts/rebuild-test.sh"

# Only new layout: gen_test/*/{example.thrift,example_test.cj}
PRIMARY_GLOB="$WORK_DIR/*/example.thrift"

$SCRIPT_DIR/clean.sh

for thrift_file in $PRIMARY_GLOB; do
    [ -f "$thrift_file" ] || continue
    suite_dir=$(dirname -- "$thrift_file")
    suite_name=$(basename -- "$suite_dir")

    pushd "$suite_dir" >/dev/null

    # Generate project into the suite directory (under gen-cangjie)
    run_command "$project_name<$suite_name>" \
        "$REPO_ROOT/compiler/cpp/cmake-build/bin/thrift" \
        "--gen cangjie:generateCjpmTomlFile,depPath=$REPO_ROOT/lib/cangjie/ -out . $thrift_file"

    # Build and test generated project at suite root
    run_command "$project_name<$suite_name>" "cjfmt" "-d ."
    run_command "$project_name<$suite_name>" "cjpm" "build"
    run_command "$project_name<$suite_name>" "cjpm" "test --no-color --show-all-output"
    print_status "$project_name $suite_name build and tests succeeded"
done

popd >/dev/null

print_status "$project_name: build and tests succeeded"
