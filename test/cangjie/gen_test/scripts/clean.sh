#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../../../" && pwd)
source "$REPO_ROOT/scripts/cangjie/cangjie-bash-functions.sh" # Load common functions
pushd "$WORK_DIR" >/dev/null

project_name="[test/cangjie/gen_test]"

# Clean each suite directory, preserving only example.thrift and src/example_test.cj
for suite_dir in "$WORK_DIR"/*; do
  [ -d "$suite_dir" ] || continue
  suite_name="$(basename -- "$suite_dir")"
  # Heuristic: consider only suite dirs that contain example.thrift
  if [ ! -f "$suite_dir/example.thrift" ]; then
    continue
  fi

  echo "$project_name: cleaning <$suite_name> ..."

  # Remove files at suite root except example.thrift
  find "$suite_dir" -maxdepth 1 -type f ! -name 'example.thrift' -print -delete

  # Remove directories at suite root except src
  find "$suite_dir" -maxdepth 1 -mindepth 1 -type d ! -name 'src' -print -exec rm -rf {} +

  # Inside src: keep only example_test.cj, drop everything else
  if [ -d "$suite_dir/src" ]; then
    find "$suite_dir/src" -type f ! -name 'example_test.cj' -print -delete
    # Remove empty subdirectories under src
    find "$suite_dir/src" -type d -mindepth 1 -empty -print -delete
  fi

  print_status "$project_name suite <$suite_name> cleaned"
done

# Optionally clean top-level build artifacts in gen_test root
remove_directory "$project_name" "$WORK_DIR/target"
remove_directory "$project_name" "$WORK_DIR/.cache"

popd >/dev/null

print_status "$project_name: clean succeeded"
