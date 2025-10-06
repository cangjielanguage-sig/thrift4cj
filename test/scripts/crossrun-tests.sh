#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
WORK_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
REPO_ROOT=$(cd "$SCRIPT_DIR/../../" && pwd)
source "$REPO_ROOT/scripts/bash-functions.sh" # Load common functions

SERVER=""
CLIENT=""

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --server)
            SERVER="$2"
            shift 2
            ;;
        --client)
            CLIENT="$2"
            shift 2
            ;;
        -h|--help)
            echo "Usage: $0 --server <server_type> --client <client_type>"
            echo "  --server    Server type (cangjie|java|...)"
            echo "  --client    Client type (cangjie|java|...)"
            echo "  -h|--help   Show this help message"
            echo ""
            echo "Examples:"
            echo "  $0 --server cangjie --client cangjie"
            echo "  $0 --server java --client cangjie"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

# Validate required parameters
if [[ -z "$SERVER" || -z "$CLIENT" ]]; then
    echo "Error: Both --server and --client parameters are required"
    echo "Use --help for usage information"
    exit 1
fi

pushd "$WORK_DIR" >/dev/null

project_name="[test/scripts]"
remove_directory "$project_name" "log"
run_command "$project_name" "python3" "./test.py --server $SERVER --client $CLIENT -s"
print_status "$project_name: server[$SERVER] <==> client[$CLIENT] crossrun tests succeeded"

popd >/dev/null
