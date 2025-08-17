#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./scripts/cangjie/cangjie-bash-functions.sh # Load common functions

./clean.sh
./compiler/cpp/scripts/build-test.sh
./lib/cangjie/scripts/build-test.sh

print_status "Pre-commit checks succeeded"
