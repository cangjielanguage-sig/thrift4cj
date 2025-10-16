#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

rm -f profile.json.* || true

echo "[build] Rebuild lib/cangjie with debug symbols (-g)"
pushd "$ROOT_DIR/../../lib/cangjie" >/dev/null

cjfmt -d src/

cjpm clean
cjpm build -g
popd >/dev/null

echo "[build] Rebuild benchmark/cangjie-proto tests (unittest executable)"
pushd "$ROOT_DIR" >/dev/null
mkdir -p reports
cjpm clean
# Build artifacts (debug)
cjpm build -g || true

# Build unittest executable directly with cjc (no cjpm bench)
# We compile tests for the current package with `cjc --test` and link
# against local outputs and required stdx dynamic libs.
BIN_DBG="target/debug/unittest_bin/thrift_benchmark_cangjie_proto"
mkdir -p "$(dirname "$BIN_DBG")"

# Detect platform-specific stdx/runtime locations
UNAME_S="$(uname -s)"
UNAME_M="$(uname -m)"
case "${UNAME_S}:${UNAME_M}" in
  Darwin:arm64)   CJ_PLAT="darwin_aarch64_llvm" ;;
  Darwin:x86_64)  CJ_PLAT="darwin_x86_64_llvm"  ;;
  Linux:aarch64)  CJ_PLAT="linux_aarch64_llvm"  ;;
  Linux:x86_64)   CJ_PLAT="linux_x86_64_llvm"   ;;
  *)
    echo "[build] ERROR: Unsupported platform ${UNAME_S}/${UNAME_M}" >&2
    exit 1
    ;;
esac

# Allow overriding SDK locations via env, fallback to common defaults
SDK_ROOT_DEFAULT="$HOME/workspace/cangjie-sdk"
STDX_ROOT_IN="${CANGJIE_STDX_PATH:-${SDK_ROOT_DEFAULT}/stdx}"
RT_ROOT="${CANGJIE_HOME:-${SDK_ROOT_DEFAULT}}"

# Resolve stdx dynamic dir either when STDX_ROOT points to stdx root or stdx/<ver>
STDX_DYNAMIC_DIR=""
if [[ -d "${STDX_ROOT_IN}/${CJ_PLAT}/dynamic" ]]; then
  # STDX_ROOT_IN already points to stdx/<ver>
  STDX_DYNAMIC_DIR="${STDX_ROOT_IN}/${CJ_PLAT}/dynamic"
else
  # STDX_ROOT_IN points to stdx root; pick latest version
  # shellcheck disable=SC2012
  CANGJIE_STDX_VER="${CANGJIE_STDX_VER:-$(ls -1 "${STDX_ROOT_IN}" 2>/dev/null | sort -V | tail -n1)}"
  STDX_DYNAMIC_DIR="${STDX_ROOT_IN}/${CANGJIE_STDX_VER}/${CJ_PLAT}/dynamic"
fi
STDX_LIB_DIR="${STDX_DYNAMIC_DIR}/stdx"
if [[ -d "${RT_ROOT}/runtime/lib/${CJ_PLAT}" ]]; then
  RT_LIB_DIR="${RT_ROOT}/runtime/lib/${CJ_PLAT}"
else
  RT_LIB_DIR="${RT_ROOT}/1.0.0/runtime/lib/${CJ_PLAT}"
fi

if [[ ! -d "$STDX_DYNAMIC_DIR" || ! -d "$RT_LIB_DIR" ]]; then
  echo "[build] ERROR: stdx/runtime not found. Set CANGJIE_STDX_PATH and CANGJIE_HOME or install SDK." >&2
  echo "        Expected: $STDX_DYNAMIC_DIR and $RT_LIB_DIR" >&2
  exit 1
fi

# Direct cjc build: compile tests for this package and link deps
set +e
cjc -j14 \
  -Os \
  --stack-trace-format all \
  --import-path="$(pwd)/target/debug" \
  --import-path="$STDX_DYNAMIC_DIR" \
  -g -O2 -Woff all -Woff deprecated --diagnostic-format noColor \
  --link-options "-rpath $STDX_LIB_DIR -rpath $RT_LIB_DIR -rpath /opt/homebrew/opt/openssl@3/lib" \
  -p src \
  -L "$(pwd)/target/debug/thrift_benchmark_cangjie_proto" -l thrift_benchmark_cangjie_proto \
  -L "$(pwd)/target/debug/thrift4cj" -l thrift4cj \
  -L "$STDX_LIB_DIR" \
  -l stdx.net.http -l stdx.net.tls -l stdx.logger -l stdx.log -l stdx.encoding.url -l stdx.encoding.json.stream -l stdx.crypto.x509 -l stdx.encoding.hex -l stdx.encoding.base64 -l stdx.crypto.crypto -l stdx.crypto.digest \
  --test -o "$BIN_DBG"
BUILD_STATUS=$?
set -e

if [[ $BUILD_STATUS -ne 0 || ! -x "$BIN_DBG" ]]; then
  echo "[build] ERROR: cjc test build failed or unittest binary missing." >&2
  echo "        Inspect paths and SDK variables, or run: cjpm bench -- --filter=TBinaryProtocolBench.newDefault" >&2
  exit 1
fi

echo "[build] Unittest executable: $BIN_DBG"

echo "[build] Done"
popd >/dev/null
