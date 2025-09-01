#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./../../../scripts/cangjie/cangjie-bash-functions.sh # Load common functions

project_name="[compiler]"

echo "$project_name: starting clean"
run_command "$project_name" "cd" ".."

# Clean build directory
remove_directory "$project_name" "./cmake-build"

print_status "$project_name: clean succeeded"
