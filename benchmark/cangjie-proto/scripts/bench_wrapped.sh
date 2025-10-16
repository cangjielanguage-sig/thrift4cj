#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

BIN="target/debug/unittest_bin/thrift_benchmark_cangjie_proto"
SYMDIR="target/debug/unittest_bin"
if [[ ! -x "$BIN" ]]; then echo "[wrapped] ERROR: $BIN not found. Run ./scripts/build.sh first." >&2; exit 1; fi
REPORTS_DIR="reports"
mkdir -p "$REPORTS_DIR"
OUT="$REPORTS_DIR/profile.wrapped.combo.json.gz"
SUM="profile.wrapped.combo.top.txt"

echo "[wrapped] Profiling comboAll... -> $OUT"
samply record \
  --no-open --save-only --rate 5000 --main-thread-only \
  --unstable-presymbolicate --symbol-dir "$SYMDIR" \
  --duration 30 \
  --output "$OUT" -- "$BIN" \
  --bench \
  --report-format=html \
  --report-path=$REPORTS_DIR/profile.wrapped.html \
  --filter=TWrappedProtocolBench.comboAll


echo "[wrapped] Done (reports in $REPORTS_DIR)"
