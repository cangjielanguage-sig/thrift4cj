#!/usr/bin/env bash

project_name="cangjie-benchmarks"

set -eu
script_home_directory="$(dirname -- "${BASH_SOURCE[0]}")"
cd -P -- "$script_home_directory" # change directory to the directory of this script
source "./../../../scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

remove_directory "./../gen-cangjie" "$project_name"
remove_files_by_pattern "./../src/jobs/country_code*.cj" "$project_name country_code.cj"
remove_files_by_pattern "./../src/jobs/geo_location*.cj" "$project_name geo_location.cj"
clean_cangjie_project_directory --directory "./.." --name "$project_name"

"./../../../compiler/cpp/scripts/build-test.sh"

cd ..
"./../../compiler/cpp/cmake-build/bin/thrift" --gen cangjie benchmarks.thrift
cp ./gen-cangjie/src/geo_location.cj ./src/jobs
cp ./gen-cangjie/src/country_code.cj ./src/jobs

cjfmt -d src
cjpm build
cjpm run
cjpm bench
