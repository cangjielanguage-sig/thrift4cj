#!/usr/bin/env bash

set -eu
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

pushd "$WORK_DIR" >/dev/null

project_name="[benchmark/java]"

# Generate Java code from Thrift schema
export PATH="$REPO_ROOT/compiler/cpp/cmake-build/bin:$PATH"
run_command "$project_name" "thrift" "--gen java --out ./src/main/java benchmark.thrift"

run_command "$project_name" "./gradlew" "clean"

# Run benchmarks
run_command "$project_name" "./gradlew" "run"
# TODO: Uncomment this when before the final releases, it is really long wating time for JMH tests
# run_command "$project_name" "./gradlew" "jmh"

print_status "$project_name: generate, build and run Java benchmarks succeeded"

popd >/dev/null
