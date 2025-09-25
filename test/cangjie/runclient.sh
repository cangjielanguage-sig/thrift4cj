#!/usr/bin/env bash

set -eu

cd "$(dirname "$0")"

./target/release/bin/main --type client $*
# cjpm run --run-args="--type client $*"

