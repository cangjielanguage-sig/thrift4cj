#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script

./../../../../compiler/cpp/scripts/build-test.sh
./../../../../compiler/cpp/cmake-build/bin/thrift --gen cangjie documents.thrift
cd gen-cangjie
cjpm build
