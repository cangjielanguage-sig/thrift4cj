#!/usr/bin/env bash

set -eu
script_home_directory="$(dirname -- "${BASH_SOURCE[0]}")"
cd -P -- "$script_home_directory" # change directory to the directory of this script
source "./../../../../../scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

project_name="[tutorial/cangjie/generator-examples/enum]"

cd ..

# Validate pre-requisites
setup_openssl_library_path

# Build the compiler
"./../../../../compiler/cpp/scripts/rebuild-test.sh"

# Generate .cj file from .thrift file
export PATH=$PATH:./../../../../compiler/cpp/cmake-build/bin
run_command "$project_name" "thrift" "--gen cangjie --out src empty_exception.thrift"
run_command "$project_name" "thrift" "--gen cangjie --out src exception_with_primitive_fields.thrift"
run_command "$project_name" "thrift" "--gen cangjie --out src exception_with_collections.thrift"

# Clean, lint, format, build, test
run_cjclean "$project_name" "." 
run_cjlint  "$project_name" "." --ignore-warnings
run_command "$project_name" "cjfmt" "-d src"
run_command "$project_name" "cjpm"  "build"
run_command "$project_name" "cjpm"  "test --show-all-output --no-capture-output"
