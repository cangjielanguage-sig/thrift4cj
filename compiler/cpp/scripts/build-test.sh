#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./../../../scripts/bash-functions.sh # Load common functions

project_name="thrift-compiler"

./clean.sh

cd ..

create_directory "cmake-build" "$project_name cmake-build"
cd cmake-build

run_command $project_name "cmake" ".."
run_command $project_name "make" ""

# Exec newly generated compiler
run_command $project_name "./bin/thrift" "--version"

print_status "$project_name: build and tests succeeded"
