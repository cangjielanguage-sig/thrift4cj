#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
WORK_DIR=$(cd "$SCRIPT_DIR" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../" && pwd)
THRIFT_EXECUTABLE=$REPO_ROOT/compiler/cpp/thrift

source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions

pushd "$WORK_DIR" >/dev/null

project_name="[test/audit]"

echo ""
echo -e "$project_name: checks that compiler correctly validates incorrect .thrift files"

${SCRIPT_DIR}/thrift_audit_test.pl -f ${SCRIPT_DIR} -t ${THRIFT_EXECUTABLE}
print_status "$project_name: check completed."

popd >/dev/null