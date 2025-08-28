#!/usr/bin/env bash

set -eu
script_home_directory="$(dirname -- "${BASH_SOURCE[0]}")"
cd -P -- "$script_home_directory" # change directory to the directory of this script
source "./../../../../../scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

project_name="exception-example"

cd ..

"./../../../../compiler/cpp/scripts/build-test.sh"

remove_directory "./gen-cangjie" "$project_name"
"./../../../../compiler/cpp/cmake-build/bin/thrift" --gen cangjie empty_exception.thrift
"./../../../../compiler/cpp/cmake-build/bin/thrift" --gen cangjie exception_with_primitive_fields.thrift
"./../../../../compiler/cpp/cmake-build/bin/thrift" --gen cangjie exception_with_collections.thrift

remove_file "./src/empty_exception.cj"                 "$project_name empty_exception.cj"
remove_file "./src/exception_with_primitive_fields.cj" "$project_name exception_with_primitive_fields.cj"
remove_file "./src/exception_with_collections.cj"      "$project_name exception_with_collections.cj"
cp ./gen-cangjie/src/* ./src

clean_cangjie_project_directory --directory "." --name "$project_name"
run_command $project_name "cjfmt" "-d src"
run_command $project_name "cjpm"  "build"
run_command $project_name "cjpm"  "test --show-all-output --no-capture-output"
run_command $project_name "cjpm"  "run"
