#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../.." && pwd)
# shellcheck disable=SC1090
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh"

if [[ $(uname -s) == "Darwin" && -n "${OPENSSL_LIBRARY_PATH:-}" ]]; then
    export DYLD_LIBRARY_PATH="${OPENSSL_LIBRARY_PATH}:${DYLD_LIBRARY_PATH:-}"
fi

CJPM_BIN="cjpm"
if [[ $# -gt 0 ]]; then
    candidate="$1"
    if [[ -x "$candidate" && "$(basename "$candidate")" == "cjpm" ]]; then
        CJPM_BIN="$candidate"
        shift
    fi
fi

exec "$CJPM_BIN" "$@"
