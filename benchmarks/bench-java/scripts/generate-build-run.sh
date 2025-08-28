#!/usr/bin/env bash

project_name="java-benchmarks"

set -eu
script_home_directory="$(dirname -- "${BASH_SOURCE[0]}")"
cd -P -- "$script_home_directory" # change directory to the directory of this script
source "./../../../scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

remove_directory "./../gen-java" "$project_name"
remove_files_by_pattern "./../src/main/java/thrift4cj_cangjie_benchmarks/jobs/CountryCode*.java" "$project_name CountryCode.java"
remove_files_by_pattern "./../src/main/java/thrift4cj_cangjie_benchmarks/jobs/GeoLocation*.java" "$project_name GeoLocation.java"

cd ..
"./../../compiler/cpp/cmake-build/bin/thrift" --gen java "../bench-cangjie/benchmarks.thrift"
cp ./gen-java/thrift4cj_cangjie_benchmarks/jobs/GeoLocation.java ./src/main/java/thrift4cj_cangjie_benchmarks/jobs
cp ./gen-java/thrift4cj_cangjie_benchmarks/jobs/CountryCode.java ./src/main/java/thrift4cj_cangjie_benchmarks/jobs

./gradlew run
./gradlew jmh

