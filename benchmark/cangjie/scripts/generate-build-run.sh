#!/usr/bin/env bash

set -eu
script_home_directory="$(dirname -- "${BASH_SOURCE[0]}")"
cd -P -- "$script_home_directory" # change directory to the directory of this script
source "./../../../scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

project_name="[benchmark/cangjie]"

cd ..

# Build Thrift compiler
"./../../compiler/cpp/scripts/rebuild-test.sh"

# Generate Cangjie code from Thrift schema
export PATH="./../../compiler/cpp/cmake-build/bin:$PATH"
run_command "$project_name" "thrift" "--gen cangjie --out ./src/jobs benchmark.thrift"

# Clean, format, build
run_cjclean "$project_name" "."
run_command "$project_name" "cjfmt" "-d src"
run_command "$project_name" "cjpm"  "build"

# Run benchmarks
run_command "$project_name" "cjpm"  "run"
run_command "$project_name" "cjpm"  "bench"
