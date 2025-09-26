#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script

./bootstrap.sh

autoreconf

./configure               \
  --with-cangjie          \
  --with-java             \
  --with-go               \
  --with-kotlin           \
  --with-rs               \
  --without-cpp           \
  --without-c_glib        \
  --without-cl            \
  --without-d             \
  --without-dart          \
  --without-erlang        \
  --without-haxe          \
  --without-lua           \
  --without-netstd        \
  --without-nodejs        \
  --without-nodets        \
  --without-perl          \
  --without-php           \
  --without-php_extension \
  --without-py3           \
  --without-python        \
  --without-ruby          \
  --without-swift

# Clean
make clean

# Build
make

# Run tests
make check

# Run cross tests
make cross
