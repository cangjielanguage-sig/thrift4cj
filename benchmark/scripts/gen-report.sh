#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/../.." && pwd)"
VENV_DIR="${ROOT_DIR}/benchmark/.venv"
REQ_FILE="${ROOT_DIR}/benchmark/scripts/requirements.txt"
CJ_REPORT_DIR="${ROOT_DIR}/benchmark/cangjie/reports/benchmarks"
JMH_JSON="${ROOT_DIR}/benchmark/java/build/reports/jmh/jmh.json"
OUT_DIR="${ROOT_DIR}/benchmark/report"
PY=${PYTHON:-python3}

echo "[INFO] Using repository root: ${ROOT_DIR}"

if [[ ! -f "${VENV_DIR}/bin/activate" ]]; then
  echo "[INFO] Creating venv at ${VENV_DIR}"
  ${PY} -m venv "${VENV_DIR}"
fi

source "${VENV_DIR}/bin/activate"

# Install requirements if missing
NEED_INSTALL=0
python -c "import pandas, plotly, scipy" >/dev/null 2>&1 || NEED_INSTALL=1
if [[ ${NEED_INSTALL} -eq 1 ]]; then
  echo "[INFO] Installing Python dependencies"
  pip install --upgrade pip >/dev/null
  pip install -r "${REQ_FILE}"
fi

missing_report=0
if ! compgen -G "${CJ_REPORT_DIR}/"*.csv >/dev/null 2>&1; then
  echo "[ERROR] Missing Cangjie CSV reports under ${CJ_REPORT_DIR}"
  missing_report=1
fi
if [[ ! -f "${JMH_JSON}" ]]; then
  echo "[ERROR] Missing Java JMH JSON report at ${JMH_JSON}"
  missing_report=1
fi
if [[ ${missing_report} -eq 1 ]]; then
  echo "[INFO] Run the benchmarks first:"
  echo "  - Cangjie: ${ROOT_DIR}/benchmark/cangjie/scripts/generate-build-run.sh"
  echo "  - Java: ${ROOT_DIR}/benchmark/java/scripts/generate-build-run.sh"
  echo "[INFO] Re-run this script after both artifacts are available."
  exit 1
fi

echo "[INFO] Generating HTML report"
${PY} "${ROOT_DIR}/benchmark/scripts/gen-report.py"

echo "[INFO] Done. See: ${OUT_DIR}/report/report.html"
