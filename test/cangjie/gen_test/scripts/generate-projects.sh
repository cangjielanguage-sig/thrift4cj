#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions
pushd "$WORK_DIR" >/dev/null

project_name="[test/cangjie/gen_test]"
remove_directory "$project_name" "generated"

print_status "$project_name: clean succeeded"

# Validate pre-requisites
setup_openssl_library_path

# Build compiler
run_command "$project_name" "$REPO_ROOT/compiler/cpp/scripts/rebuild-test.sh"

THRIFT_BIN="$REPO_ROOT/compiler/cpp/cmake-build/bin/thrift"

# All generated outputs go into this directory
OUT_BASE="$WORK_DIR/generated"
mkdir -p "$OUT_BASE"

# Ignored Thrift files (relative to repo root)
IGNORED_THRIFT=(
  # These are already being generated with tests
  gen_test/thrift_test/example.thrift
  gen_test/enums/example.thrift
  gen_test/exceptions/example.thrift
  gen_test/typedefs/example.thrift
  gen_test/structs/example.thrift
  gen_test/keywords/example.thrift
  gen_test/consts/example.thrift
  gen_test/services/example.thrift
  benchmark/cangjie/benchmark.thrift
  benchmark/java/benchmark.thrift
  # [ERROR:test/BrokenConstants.thrift:21] (last token was '9876543210987654321')
  # This integer is too big: "9876543210987654321"
  test/BrokenConstants.thrift
)

should_ignore() {
  local file="$1"
  local rel
  for entry in "${IGNORED_THRIFT[@]}"; do
    if [[ "$file" == *"/$entry" ]]; then
      return 0
    fi
  done
  return 1
}

# Number of Thrift targets to process concurrently.
# Override with PARALLEL=<n>, default = number of CPU cores (fallback 4)
CPU_CORES=$( (command -v sysctl >/dev/null 2>&1 && sysctl -n hw.ncpu 2>/dev/null) || (command -v nproc >/dev/null 2>&1 && nproc) || echo 4 )
PARALLEL=${PARALLEL:-$CPU_CORES}
BUILD=${BUILD:-true}

thrift_targets=()
while IFS= read -r -d '' f; do
    if ! grep -qE '^[[:space:]]*include[[:space:]]*"' "$f"; then
        thrift_targets+=("$f")
    fi
done < <(find "$REPO_ROOT" -type f -name '*.thrift' -print0)

# Generate for each target .thrift file into its own subdirectory (in parallel)
pids=()
fail=0

wait_one() {
  set +e
  wait "$1"
  rc=$?
  set -e
  if [ $rc -ne 0 ]; then
    fail=1
  fi
}

for thrift_file in "${thrift_targets[@]}"; do
    [ -f "$thrift_file" ] || continue

    if should_ignore "$thrift_file"; then
      file_name=$(basename -- "$thrift_file")
      print_status "$project_name<$file_name>: skipped (ignored in script)"
      continue
    fi

    # Throttle to PARALLEL concurrent jobs
    if [ "${#pids[@]}" -ge "$PARALLEL" ]; then
      wait_one "${pids[0]}"
      pids=("${pids[@]:1}")
    fi

    (
      file_name=$(basename -- "$thrift_file")
      rel_path="${thrift_file#${REPO_ROOT}/}"
      project_dir="$OUT_BASE/${rel_path%.thrift}"
      run_command "$project_name<$file_name>" "mkdir" "-p $project_dir"

      log_file="$project_dir/thrift.log"

      echo "$THRIFT_BIN -verbose -debug -recurse --gen \"cangjie:generateCjpmTomlFile,depPath=$REPO_ROOT/lib/cangjie/,reuseAnyNamespace\" -out \"$project_dir\" \"$thrift_file\""
      if ! "$THRIFT_BIN" -verbose -debug -recurse \
           --gen "cangjie:generateCjpmTomlFile,depPath=$REPO_ROOT/lib/cangjie/,reuseAnyNamespace" \
           -out "$project_dir" "$thrift_file" \
           > "$log_file" 2>&1; then
        print_error "$project_name<$file_name>: \"thrift\" failed. See $log_file"
        exit 1
      fi

      if [ -d "$project_dir" ]; then
          if [ "$BUILD" = true ]; then
            pushd "$project_dir" >/dev/null
            run_command "$project_name<$file_name>" "cjfmt" "-d $project_dir/src"
            run_command "$project_name<$file_name>" "cjpm" "build --jobs 8"
            popd >/dev/null
          fi
      else
          print_error "$project_name<$file_name>: $project_dir not found after generation"
          exit 1
      fi
    ) &

    pids+=("$!")
done

# Wait for remaining jobs
for pid in "${pids[@]}"; do
  wait_one "$pid"
done

if [ "$fail" -ne 0 ]; then
  print_failure "$project_name: one or more builds failed"
  exit 1
fi

popd >/dev/null

print_status "$project_name: build succeeded"
