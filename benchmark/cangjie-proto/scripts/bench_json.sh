#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."

BIN="target/debug/unittest_bin/thrift_benchmark_cangjie_proto"
SYMDIR="target/debug/unittest_bin"
if [[ ! -x "$BIN" ]]; then echo "[json] ERROR: $BIN not found. Run ./scripts/build.sh first." >&2; exit 1; fi
REPORTS_DIR="reports"
mkdir -p "$REPORTS_DIR"
OUT="$REPORTS_DIR/profile.jsonproto.combo.json.gz"
SUM="profile.jsonproto.combo.top.txt"

echo "[json] Profiling comboAll... -> $OUT"
samply record \
  --no-open --save-only --rate 5000 --main-thread-only \
  --unstable-presymbolicate --symbol-dir "$SYMDIR" \
  --duration 25 \
  --output "$OUT" -- "$BIN" \
  --bench \
  --report-format=html \
  --report-path=$REPORTS_DIR/profile.jsonproto.html \
  --filter=TJSONProtocolBench.comboAll

## Extra focused profiles
for CASE in writeString readString; do
  OUT_F="$REPORTS_DIR/profile.jsonproto.${CASE}.json.gz"
  SUM_F="profile.jsonproto.${CASE}.top.txt"
  echo "[json] Profiling $CASE... -> $OUT_F"
  samply record \
    --no-open --save-only --rate 5000 --main-thread-only \
    --unstable-presymbolicate --symbol-dir "$SYMDIR" \
    --duration 20 \
    --output "$OUT_F" -- "$BIN" \
    --bench --no-progress \
    --filter=TJSONProtocolBench.${CASE}
done

# JSON-specific: binary payload
for CASE in writeBinary readBinary; do
  OUT_F="$REPORTS_DIR/profile.jsonproto.${CASE}.json.gz"
  SUM_F="profile.jsonproto.${CASE}.top.txt"
  echo "[json] Profiling $CASE... -> $OUT_F"
  samply record \
    --no-open --save-only --rate 5000 --main-thread-only \
    --unstable-presymbolicate --symbol-dir "$SYMDIR" \
    --duration 20 \
    --output "$OUT_F" -- "$BIN" \
    --bench --no-progress \
    --filter=TJSONProtocolBench.${CASE}
done

echo "[json] Done"
