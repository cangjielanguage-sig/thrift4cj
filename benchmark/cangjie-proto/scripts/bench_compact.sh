#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

BIN="target/debug/unittest_bin/thrift_benchmark_cangjie_proto"
SYMDIR="target/debug/unittest_bin"
if [[ ! -x "$BIN" ]]; then echo "[compact] ERROR: $BIN not found. Run ./scripts/build.sh first." >&2; exit 1; fi
REPORTS_DIR="reports"
mkdir -p "$REPORTS_DIR"
OUT="$REPORTS_DIR/profile.compact.combo.json.gz"
SUM="profile.compact.combo.top.txt"

echo "[compact] Profiling comboAll... -> $OUT"
samply record \
  --no-open --save-only --rate 5000 --main-thread-only \
  --unstable-presymbolicate --symbol-dir "$SYMDIR" \
  --duration 25 \
  --output "$OUT" -- "$BIN" \
  --bench \
  --report-format=html \
  --report-path=$REPORTS_DIR/profile.compact.html \
  --filter=TCompactProtocolBench.comboAll

## Extra focused profiles
for CASE in writeInt64 readInt64 writeString; do
  OUT_F="$REPORTS_DIR/profile.compact.${CASE}.json.gz"
  SUM_F="profile.compact.${CASE}.top.txt"
  echo "[compact] Profiling $CASE... -> $OUT_F"
  samply record \
    --no-open --save-only --rate 5000 --main-thread-only \
    --unstable-presymbolicate --symbol-dir "$SYMDIR" \
    --duration 15 \
    --output "$OUT_F" -- "$BIN" \
    --bench --no-progress \
    --filter=TCompactProtocolBench.${CASE}
done

# Compact-specific: readMessageBegin and varint64 heavy
for CASE in readMessageBegin; do
  OUT_F="$REPORTS_DIR/profile.compact.${CASE}.json.gz"
  SUM_F="profile.compact.${CASE}.top.txt"
  echo "[compact] Profiling $CASE... -> $OUT_F"
  samply record \
    --no-open --save-only --rate 5000 --main-thread-only \
    --unstable-presymbolicate --symbol-dir "$SYMDIR" \
    --duration 15 \
    --output "$OUT_F" -- "$BIN" \
    --bench --no-progress \
    --filter=TCompactProtocolBench.${CASE}
done

echo "[compact] Done"
