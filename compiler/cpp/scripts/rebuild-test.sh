#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./../../../scripts/bash-functions.sh # Load common functions

project_name="[compiler]"

echo "$project_name: starting rebuild and test"
run_command "$project_name" "cd" ".."

# Format code
run_command "$project_name" "clang-format" "-i ./src/thrift/generate/cangjie/*.h"
run_command "$project_name" "clang-format" "-i ./src/thrift/generate/cangjie/*.cc"
run_command "$project_name" "clang-format" "-i ./src/thrift/generate/t_cangjie_generator.cc"

# Clean build directory
remove_directory "$project_name" "./cmake-build" 
create_directory "$project_name" "./cmake-build" 

# Build
run_command "$project_name" "cd"    "./cmake-build"
run_command "$project_name" "cmake" ".."
run_command "$project_name" "make"

# Exec newly generated compiler
run_command "$project_name" "./bin/thrift" "--version"

print_status "$project_name: build and tests succeeded"
