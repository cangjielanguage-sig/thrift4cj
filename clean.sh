#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./scripts/cangjie/cangjie-bash-functions.sh # Load common functions

project_name="[thrift-cangjie]"

# Compiler
run_command "$project_name" "./compiler/cpp/scripts/clean.sh"

# Cangjie library
run_command "$project_name" "./lib/cangjie/scripts/clean.sh"

# Tests
run_command "$project_name" "./test/cangjie/gen_test/scripts/clean.sh"

# Tutorial
run_command "$project_name" "./tutorial/cangjie/calculator-example/scripts/clean.sh"

# Benchmark
run_command "$project_name" "benchmark/cangjie/scripts/clean.sh"
run_command "$project_name" "benchmark/java/scripts/clean.sh"

print_status "$project_name: clean succeeded"
