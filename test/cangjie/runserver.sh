#!/usr/bin/env bash

set -eu

cd "$(dirname "$0")"

./target/release/bin/main --type server $*
# cjpm run --run-args="--type server $*"
