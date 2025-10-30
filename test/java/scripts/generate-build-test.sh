#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../" && pwd)
source "$REPO_ROOT/scripts/bash-functions.sh" # Load common functions

WORK_DIR=$(cd "$REPO_ROOT/lib/java" && pwd)
pushd "$WORK_DIR" >/dev/null

project_name="[test/java]"

THRIFT_COMPILER_GRADLE_PARAM=""
if [ $# -eq 1 ]; then
	THRIFT_COMPILER_GRADLE_PARAM="-Pthrift.compiler=$1"
fi

"$SCRIPT_DIR/init-java-keystore.sh"
run_command "$project_name" "./gradlew" "$THRIFT_COMPILER_GRADLE_PARAM shadowJar --stacktrace"
print_status "$project_name: build and tests succeeded"

popd >/dev/null
