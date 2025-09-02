#!/usr/bin/env bash

set -eu

# Resolve paths so the script can run from any directory
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
GEN_TEST_DIR=$(cd "$SCRIPT_DIR/.." && pwd) && pushd "$GEN_TEST_DIR" >/dev/null

REPO_ROOT=$(cd "$GEN_TEST_DIR/../../../" && pwd)

# Load common functions
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh"

project_name="[test/cangjie/gen_test]"

# Validate pre-requisites
setup_openssl_library_path

# Build compiler
run_command "$project_name" "$REPO_ROOT/compiler/cpp/scripts/rebuild-test.sh"

for thrift_file in "$GEN_TEST_DIR"/src/*/*.thrift; do
    [ -f "$thrift_file" ] || continue
    dir=$(dirname -- "$thrift_file")

    # Remove all files in the target dir except the Thrift spec and tests
    find "$dir" -maxdepth 1 -type f \
        ! -name 'example.thrift' \
        ! -name 'example_test.cj' \
        -print -exec rm -f {} \;

    run_command "$project_name" \
        "$REPO_ROOT/compiler/cpp/cmake-build/bin/thrift" \
        "--gen cangjie --out $dir $thrift_file"
done

run_cjclean "$project_name" "$GEN_TEST_DIR"
run_command "$project_name" "cjfmt" "-d src"
run_command "$project_name" "cjpm" "build"
run_command "$project_name" "cjpm" "test --no-color --show-all-output"

popd >/dev/null

print_status "$project_name: build and tests succeeded"
