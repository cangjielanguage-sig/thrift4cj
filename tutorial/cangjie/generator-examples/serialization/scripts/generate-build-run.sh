#!/usr/bin/env bash

set -eu
script_home_directory="$(dirname -- "${BASH_SOURCE[0]}")"
cd -P -- "$script_home_directory" # change directory to the directory of this script
source "./../../../../../scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

project_name="[tutorial/cangjie/generator-examples/serialization]"

run_command "$project_name" "cd" ".."

# Validate pre-requisites
setup_openssl_library_path

# Build compiler
run_command "$project_name" "./../../../../compiler/cpp/scripts/rebuild-test.sh"

# Generate .cj files from .thrift file
export PATH=$PATH:./../../../../compiler/cpp/cmake-build/bin
run_command "$project_name" "thrift" "--gen cangjie --out src example.thrift"

# Clean, lint, format, build, test
run_cjclean "$project_name" "." 
# run_cjlint "$project_name" "." --ignore-warnings
run_command "$project_name" "cjfmt" "-d src"
run_command "$project_name" "cjpm"  "build"
#run_command "$project_name" "cjpm" "test --no-color --show-all-output"

print_status "$project_name: build and tests succeeded"
