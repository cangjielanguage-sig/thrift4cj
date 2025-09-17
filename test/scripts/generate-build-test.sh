#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions
pushd "$WORK_DIR" >/dev/null

project_name="[test/cangjie]"

# Validate pre-requisites
setup_openssl_library_path

# Build compiler
run_command "$project_name" "$REPO_ROOT/compiler/cpp/scripts/rebuild-test.sh"
for thrift_file in "$WORK_DIR"/ThriftTest.thrift; do
    [ -f "$thrift_file" ] || continue
    dir=$(dirname -- "$thrift_file")

    run_command "$project_name" \
        "$REPO_ROOT/compiler/cpp/cmake-build/bin/thrift" \
        "--gen cangjie --out "$dir"/cangjie/src $thrift_file"
done
WORK_DIR=$(cd "./cangjie" && pwd)
pushd "$WORK_DIR" >/dev/null
run_cjclean "$project_name" "$WORK_DIR"
#run_cjlint  "$project_name" "."
run_command "$project_name" "cjfmt" "-d src"
run_command "$project_name" "cjpm" "build"
run_command "$project_name" "cjpm" "test --no-color --show-all-output"

popd >/dev/null

WORK_DIR=$(cd "$WORK_DIR"/../../lib/java && pwd)
pushd "$WORK_DIR" >/dev/null
echo $WORK_DIR
./gradlew shadowJar --stacktrace
popd >/dev/null

print_status "$project_name: build and tests succeeded"
