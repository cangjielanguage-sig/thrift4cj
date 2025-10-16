#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

BIN="target/debug/unittest_bin/thrift_benchmark_cangjie_proto"
SYMDIR="target/debug/unittest_bin"
if [[ ! -x "$BIN" ]]; then echo "[binary] ERROR: $BIN not found. Run ./scripts/build.sh first." >&2; exit 1; fi
REPORTS_DIR="reports"
mkdir -p "$REPORTS_DIR"
OUT="$REPORTS_DIR/profile.binary.combo.json.gz"

echo "[binary] Profiling comboAll... -> $OUT"
samply record \
  --no-open --save-only --rate 5000 --main-thread-only \
  --unstable-presymbolicate --symbol-dir "$SYMDIR" \
  --duration 25 \
  --output "$OUT" -- "$BIN" \
  --bench \
  --report-format=html \
  --report-path=$REPORTS_DIR/profile.binary.html \
  --filter=TBinaryProtocolBench.comboAll

## Extra focused profiles (html не генерируем, только prof.json.gz)
for CASE in writeInt64 readInt64 writeString; do
  OUT_F="$REPORTS_DIR/profile.binary.${CASE}.json.gz"
  SUM_F="profile.binary.${CASE}.top.txt"
  echo "[binary] Profiling $CASE... -> $OUT_F"
  samply record \
    --no-open --save-only --rate 5000 --main-thread-only \
    --unstable-presymbolicate --symbol-dir "$SYMDIR" \
    --duration 15 \
    --output "$OUT_F" -- "$BIN" \
    --bench --no-progress \
    --filter=TBinaryProtocolBench.${CASE}
done

# Binary-specific extra cases
for CASE in writeBinary readBinary readMessageBegin; do
  OUT_F="$REPORTS_DIR/profile.binary.${CASE}.json.gz"
  SUM_F="profile.binary.${CASE}.top.txt"
  echo "[binary] Profiling $CASE... -> $OUT_F"
  samply record \
    --no-open --save-only --rate 5000 --main-thread-only \
    --unstable-presymbolicate --symbol-dir "$SYMDIR" \
    --duration 15 \
    --output "$OUT_F" -- "$BIN" \
    --bench --no-progress \
    --filter=TBinaryProtocolBench.${CASE}
done

echo "[binary] Done (reports in $REPORTS_DIR)"
