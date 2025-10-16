#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

BIN="target/debug/unittest_bin/thrift_benchmark_cangjie_proto"
SYMDIR="target/debug/unittest_bin"
if [[ ! -x "$BIN" ]]; then echo "[multiplexed] ERROR: $BIN not found. Run ./scripts/build.sh first." >&2; exit 1; fi
REPORTS_DIR="reports"
mkdir -p "$REPORTS_DIR"
OUT="$REPORTS_DIR/profile.multiplexed.combo.json.gz"
SUM="profile.multiplexed.combo.top.txt"

echo "[multiplexed] Profiling comboAll... -> $OUT"
samply record \
  --no-open --save-only --rate 5000 --main-thread-only \
  --unstable-presymbolicate --symbol-dir "$SYMDIR" \
  --duration 30 \
  --output "$OUT" -- "$BIN" \
  --bench \
  --report-format=html \
  --report-path=$REPORTS_DIR/profile.multiplexed.html \
  --filter=TMultiplexedProtocolBench.comboAll


echo "[multiplexed] Done (reports in $REPORTS_DIR)"
