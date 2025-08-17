#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./../../../scripts/cangjie/cangjie-bash-functions.sh # Load common functions

project_name="thrift-lib-cangjie"

./clean.sh
./lint.sh

cd ..

run_command $project_name "cjfmt" "-d src"
run_command $project_name "cjpm"  "build"
run_command $project_name "cjpm"  "test --no-color --show-all-output"
run_command $project_name "cjpm"  "build --coverage"
run_command $project_name "cjpm"  "test --coverage --no-color"

create_directory "reports/coverage" "$project_name reports/coverage"
run_command $project_name "cjcov" "--html-details --branches --verbose --exclude=*_test.cj --output=reports/coverage"

print_status "$project_name: build and tests succeeded"
