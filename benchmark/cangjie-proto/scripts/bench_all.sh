#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"

# Timestamped run capture
RUN_ID="$(date +%Y%m%d_%H%M%S)"
RUN_DIR="$(cd "$SCRIPT_DIR/.." && pwd)/reports/runs/$RUN_ID"
mkdir -p "$RUN_DIR"

export PATH=$PATH:/opt/homebrew/bin

"$SCRIPT_DIR/build.sh" | tee "$RUN_DIR/build.out.txt"

"$SCRIPT_DIR/bench_binary.sh" | tee "$RUN_DIR/binary.out.txt"
"$SCRIPT_DIR/bench_compact.sh" | tee "$RUN_DIR/compact.out.txt"
"$SCRIPT_DIR/bench_json.sh" | tee "$RUN_DIR/json.out.txt"
"$SCRIPT_DIR/bench_wrapped.sh" | tee "$RUN_DIR/wrapped.out.txt"
"$SCRIPT_DIR/bench_multiplexed.sh" | tee "$RUN_DIR/multiplexed.out.txt"

# Snapshot current profiles
cp -f "$SCRIPT_DIR/../reports"/*.json.gz "$RUN_DIR/" 2>/dev/null || true

echo "[all] Profiles saved under benchmark/cangjie-proto/reports/"
