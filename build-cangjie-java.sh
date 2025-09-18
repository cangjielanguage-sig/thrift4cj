#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script

export CMAKE_CXX_COMPILER_LAUNCHER=ccache

autoreconf
./configure               \
  --with-cangjie          \
  --with-java             \
  --without-cpp           \
  --without-c_glib        \
  --without-cl            \
  --without-kotlin        \
  --without-python        \
  --without-py3           \
  --without-ruby          \
  --without-haxe          \
  --without-netstd        \
  --without-perl          \
  --without-php           \
  --without-php_extension \
  --without-dart          \
  --without-erlang        \
  --without-go            \
  --without-d             \
  --without-nodejs        \
  --without-nodets        \
  --without-lua           \
  --without-rs            \
  --without-swift         \
  CXX=clang++

# Build Cangjie & Java
make GRADLE="./gradlew"

# Run tests
make check GRADLE="./gradlew"
