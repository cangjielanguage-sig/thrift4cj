#!/usr/bin/env bash

set -eu

cd "$(dirname "$0")"
cjpm run --run-args="--type client $*"

