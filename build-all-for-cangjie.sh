#!/usr/bin/env bash

set -eu
cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" # change directory to the directory of this script

export CMAKE_CXX_COMPILER_LAUNCHER=ccache

./bootstrap.sh

autoreconf

./configure               \
  --with-cangjie          \
  --with-java             \
  --with-go               \
  --with-rs               \
  --without-cpp           \
  --without-c_glib        \
  --without-cl            \
  --without-d             \
  --without-dart          \
  --without-erlang        \
  --without-haxe          \
  --without-kotlin        \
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
  --without-swift         \
  CXX="ccache clang++"

# Clean
make clean GRADLE="./gradlew"

# Build
make GRADLE="./gradlew"

# Run tests
make check GRADLE="./gradlew"

# Run cross tests
make precross GRADLE="./gradlew"
make cross GRADLE="./gradlew"
