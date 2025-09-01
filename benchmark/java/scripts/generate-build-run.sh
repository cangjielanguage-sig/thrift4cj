#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script
source ./../../../scripts/cangjie/cangjie-bash-functions.sh # Load common functions

project_name="[benchmark/java]"

cd ..

# Generate Java code from Thrift schema
export PATH="./../../compiler/cpp/cmake-build/bin:$PATH"
run_command "$project_name" "thrift"    "--gen java --out ./src/main/java benchmark.thrift"

run_command "$project_name" "./gradlew" "clean"

# Run benchmarks
run_command "$project_name" "./gradlew" "run"
run_command "$project_name" "./gradlew" "jmh"
