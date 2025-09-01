#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./../../../../scripts/cangjie/cangjie-bash-functions.sh # Load common functions

project_name="[tutorial/cangjie/calculator-example]"

run_cjclean "$project_name" "./.."
