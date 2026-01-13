#!/usr/bin/env bash

export cjHeapSize=4gb

set -eu
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

pushd "$WORK_DIR" >/dev/null

project_name="[benchmark/cangjie]"

# Build Thrift compiler
"$REPO_ROOT/compiler/cpp/scripts/rebuild-test.sh"

# Generate Cangjie code from Thrift schema
export PATH="$REPO_ROOT/compiler/cpp:$PATH"
run_command "$project_name" "thrift" "--gen cangjie --out ./src/ benchmark.thrift"

# Clean, format, build
run_cjclean "$project_name" "."
run_command "$project_name" "cjfmt" "-d src"
run_command "$project_name" "cjpm"  "build -i --lint"

# Run benchmarks
# run_command "$project_name" "cjpm" "run"

report_path="$(pwd)/reports"
run_command "$project_name" "cjpm" "bench --no-color --report-format csv_raw --report-path ${report_path}"

print_status "$project_name: generate, build and run Cangjie benchmarks succeeded"

popd >/dev/null
