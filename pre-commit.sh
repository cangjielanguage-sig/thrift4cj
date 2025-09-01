#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./scripts/cangjie/cangjie-bash-functions.sh # Load common functions

project_name="[thrift-cangjie]"

run_command "$project_name" "./clean.sh"
run_command "$project_name" "./compiler/cpp/scripts/rebuild-test.sh"
run_command "$project_name" "./lib/cangjie/scripts/build-test.sh"

print_status "$project_name: Pre-commit checks succeeded"
