#!/usr/bin/env bash

# ANSI color codes for output
B='\033[1;34m' # Blue
N='\033[0m'    # No color

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./../../../scripts/cangjie/cangjie-bash-functions.sh # Load common functions

project_name="[lib/cangjie]"

cd ..

# Validate pre-requisites
setup_openssl_library_path

# Clean, lint, format, build, test
run_cjclean "$project_name" "." 
run_cjlint  "$project_name" "." --ignore-warnings
run_command "$project_name" "cjfmt" "-d src"
run_command "$project_name" "cjpm"  "build"
run_command "$project_name" "cjpm"  "test --no-color --show-all-output --no-capture-output --no-progress"

# Coverage report
create_directory "$project_name" "reports/coverage"
run_command "$project_name" "cjpm"  "build --coverage"
run_command "$project_name" "cjpm"  "test --coverage --no-color --no-capture-output --no-progress"
run_command "$project_name" "cjcov" "--html-details --branches --verbose --exclude=*_test.cj --output=reports/coverage"
echo ""
echo -e "$project_name: coverage report: ${B}../reports/coverage/index.html${N}"

print_status "$project_name: build and tests succeeded"
