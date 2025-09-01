#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./../../../../scripts/cangjie/cangjie-bash-functions.sh # Load common functions

project_name="thrift-cangjie-tutorial"

./clean.sh
# ./lint.sh

cd ..

run_command "$project_name" "cjfmt" "-d src"
run_command "$project_name" "cjpm"  "build"
run_command "$project_name" "cjpm"  "test --no-color --show-all-output"

print_status "$project_name: build and tests succeeded"
