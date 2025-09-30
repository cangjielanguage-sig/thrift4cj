#!/usr/bin/env bash

set -eu

SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
TEST_DIR=$(cd "$SCRIPT_DIR/.." && pwd)
BINARY="$TEST_DIR/target/debug/bin/main"

# Check if binary exists
if [ ! -f "$BINARY" ]; then
    echo "Error: Binary not found at $BINARY"
    echo "Please build the project first."
    exit 1
fi

# Check if valgrind is installed
if ! command -v valgrind &> /dev/null; then
    echo "Error: valgrind is not installed"
    echo "Please install valgrind: sudo apt-get install valgrind"
    exit 1
fi

# Default port (can be overridden by environment variable)
PORT="${PORT:-39527}"

# Number of iterations
ITERATIONS=100

echo "=========================================="
echo "Running client under valgrind"
echo "Binary: $BINARY"
echo "Port: $PORT"
echo "Iterations: $ITERATIONS"
echo "=========================================="
echo ""

cd "$TEST_DIR/target/debug/bin"

for i in $(seq 1 $ITERATIONS); do
    echo "[$i/$ITERATIONS] Running client..."
    
    LOG_FILE="valgrind-client-run-$i.log"
    
    valgrind \
        --leak-check=full \
        --track-origins=yes \
        --show-leak-kinds=all \
        --log-file="$LOG_FILE" \
        ./main \
        --type client \
        --protocol=binary \
        --transport=buffered \
        --port=$PORT
    
    EXIT_CODE=$?
    
    if [ $EXIT_CODE -ne 0 ]; then
        echo ""
        echo "=========================================="
        echo "ERROR: Client failed on iteration $i"
        echo "Exit code: $EXIT_CODE"
        echo "Valgrind log: $LOG_FILE"
        echo "=========================================="
        exit $EXIT_CODE
    fi
    
    echo "[$i/$ITERATIONS] Success"
done

echo ""
echo "=========================================="
echo "All $ITERATIONS iterations completed successfully!"
echo "Valgrind logs: valgrind-client-run-*.log"
echo "=========================================="
