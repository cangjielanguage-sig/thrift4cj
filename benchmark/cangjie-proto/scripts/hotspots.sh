#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$SCRIPT_DIR/.."

REPORTS_DIR="reports"
LIMIT=20
LIB_INCLUDE=""
LIB_EXCLUDE=""
SUMMARY_LIBS=""

while [[ $# -gt 0 ]]; do
  case "$1" in
    -n|--limit)
      LIMIT="${2:-20}"; shift 2 ;;
    -d|--reports-dir)
      REPORTS_DIR="${2:-reports}"; shift 2 ;;
    --lib-include)
      LIB_INCLUDE="${2:-}"; shift 2 ;;
    --lib-exclude)
      LIB_EXCLUDE="${2:-}"; shift 2 ;;
    --summary-libs)
      SUMMARY_LIBS="--summary-libs"; shift 1 ;;
    *)
      echo "Unknown option: $1" >&2; exit 2 ;;
  esac
done

if [[ ! -d "$REPORTS_DIR" ]]; then
  echo "[hotspots] ERROR: reports dir not found: $REPORTS_DIR" >&2
  exit 1
fi

PY="$(command -v python3 || true)"
if [[ -z "$PY" ]]; then
  echo "[hotspots] ERROR: python3 not found" >&2
  exit 1
fi

# Detect if stdout is a TTY; disable colors when piped
if [[ -t 1 ]]; then
  COLOR_FLAG="--color=always"
else
  COLOR_FLAG="--color=never"
fi

exec "$PY" "$SCRIPT_DIR/analyze_hotspots.py" \
  --reports-dir "$REPORTS_DIR" \
  --write-top --aggregate \
  --limit "$LIMIT" \
  $COLOR_FLAG \
  ${LIB_INCLUDE:+--lib-include "$LIB_INCLUDE"} \
  ${LIB_EXCLUDE:+--lib-exclude "$LIB_EXCLUDE"} \
  ${SUMMARY_LIBS}
