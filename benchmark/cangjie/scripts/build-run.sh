#!/usr/bin/env bash

set -eu
script_home_directory="$(dirname -- "${BASH_SOURCE[0]}")"
cd -P -- "$script_home_directory" # change directory to the directory of this script
source "./../../../scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

project_name="[benchmark/cangjie]"

cd ..

# Clean, format, build
clean_cangjie_project_directory --directory "." --name "$project_name"
run_command $project_name "cjfmt" "-d src"
run_command $project_name "cjpm" "build"

# Run benchmarks
run_command $project_name "cjpm" "run"
run_command $project_name "cjpm" "bench"
