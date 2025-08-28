#!/usr/bin/env bash

# ANSI color codes for output
G='\033[1;32m' # Green
Y='\033[1;33m' # Yellow
R='\033[1;31m' # Red
B='\033[1;34m' # Blue
N='\033[0m'    # No color

run_command() {
    local project_name="$1"
    local cmd="$2"
    local args="$3"
    echo -e "$project_name: ${B}$cmd $args${N}"
    if ! $cmd $args; then
        exit_code=$?
        echo -e "${R}[ERROR] $project_name: \"$cmd\" failed with exit code $exit_code. Full command: \"$cmd $args\"${N}"
        exit 1
    fi
    echo -e "${G}[OK] $project_name: \"$cmd\" succeeded${N}"
}

create_directory() { # if it doesn't exist
    local directory="$1"
    local description="$2"
    if [ ! -d "$directory" ]; then
        echo "$description creating directory..."
        if mkdir -p "$directory"; then
            echo -e "${G}[OK] $description directory created${N}"
        else
            echo -e "${R}[ERROR] Failed to create $directory${N}"
            exit 1
        fi
    fi
}

remove_directory() { # if it exists
    local directory="$1"
    local description="$2"
    if [ -d "$directory" ]; then
        echo "Removing $description..."
        if rm -rf "$directory"; then
            echo -e "${G}[OK] $description removed${N}"
        else
            echo -e "${R}[ERROR] Failed to remove $directory${N}"
            exit 1
        fi
    fi
}

remove_file() { # if it exists
    local file="$1"
    local description="$2"
    if [ -f "$file" ]; then
        echo "Removing $description..."
        if rm "$file"; then
            echo -e "${G}[OK] $description removed${N}"
        else
            echo -e "${R}[ERROR] Failed to remove $file${N}"
            exit 1
        fi
    fi
}

remove_files_by_pattern() {
    local pattern="$1"
    local description="$2"
    
    echo "Removing $description..."
    find . -maxdepth 6 -name "$pattern" -type f -delete # 2>/dev/null
    echo -e "${G}[OK] $description removed${N}"
}

print_status() {
    echo ""
    echo -e "${G}[STATUS] $1${N}"
    echo ""
}
