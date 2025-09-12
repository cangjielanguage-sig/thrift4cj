#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./scripts/cangjie/cangjie-bash-functions.sh # Load common functions

project_name="[thrift-cangjie]"

run_command "$project_name" "./clean.sh"

# Compiler
run_command "$project_name" "./compiler/cpp/scripts/rebuild-test.sh"

# Cangjie library
run_command "$project_name" "./lib/cangjie/scripts/build-test.sh"

# Tests
run_command "$project_name" "./test/cangjie/gen_test/scripts/generate-build-test.sh"

# Tests Generated Projects
run_command "$project_name" "./test/cangjie/gen_test/scripts/generate-projects.sh"

# Tutorial
run_command "$project_name" "./tutorial/cangjie/calculator-example/scripts/generate-build-test.sh"

# Benchmark
run_command "$project_name" "benchmark/cangjie/scripts/generate-build-run.sh"
run_command "$project_name" "benchmark/java/scripts/generate-build-run.sh"

print_status "$project_name: Pre-commit checks succeeded"
