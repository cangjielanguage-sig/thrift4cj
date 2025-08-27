#!/usr/bin/env bash

project_name="cangjie-benchmarks"

set -eu
script_home_directory="$(dirname -- "${BASH_SOURCE[0]}")"
cd -P -- "$script_home_directory" # change directory to the directory of this script
source "./../../../scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

cd ..

clean_cangjie_project_directory --directory "." --name "$project_name"
cjfmt -d src
cjpm build
cjpm run
cjpm bench
