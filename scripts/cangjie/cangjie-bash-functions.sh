#!/usr/bin/env bash

source $(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)/../bash-functions.sh # Load common functions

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

clean_cangjie_project_directory() {
    # Usage: clean_cangjie_project_directory --directory PROJECT_DIRECTORY --name PROJECT_NAME
    local project_name=""
    local project_directory=""
    local original_directory=$(pwd)

    # Parse named parameters
    while [[ $# -gt 0 ]]; do
        case $1 in
            --name)
                project_name="$2"
                shift 2
                ;;
            --directory)
                project_directory="$2"
                shift 2
                ;;
            *)
                echo "Unknown parameter: $1"
                echo "Usage: clean_cangjie_project_directory --name PROJECT_NAME --directory PROJECT_DIRECTORY"
                cd "$original_directory"
                return 1
                ;;
        esac
    done

    # Validate required parameters
    if [[ -z "$project_name" || -z "$project_directory" ]]; then
        echo "Error: both project name and directory must be specified"
        echo "Usage: clean_cangjie_project_directory --name PROJECT_NAME --directory PROJECT_DIRECTORY"
        cd "$original_directory"
        return 1
    fi

    # Change to project directory
    cd "$project_directory"

    run_command $project_name "cjpm" "clean"

    # Remove standard directories
    remove_directory ".cache"             "$project_name cache directory"
    remove_directory "target"             "$project_name target directory"
    remove_directory "cov_output"         "$project_name coverage output directory"

    # Remove reports directories
    remove_directory "reports"            "$project_name reports directory"

    # Remove standard file patterns
    remove_files_by_pattern "*.lock"      "$project_name lock files"
    remove_files_by_pattern "*.gcno"      "$project_name gcno files"
    remove_files_by_pattern "*.gcda"      "$project_name gcda files"
    remove_files_by_pattern "*.log"       "$project_name log files"
    remove_files_by_pattern "*.macrocall" "$project_name macrocall files"

    print_status "$project_name: cleanup succeeded"
    cd "$original_directory"
}

lint_cangjie_project() {
    # Usage: lint_cangjie_project --directory PROJECT_DIRECTORY --name PROJECT_NAME
    local project_name=""
    local project_directory=""
    local script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
    local original_directory=$(pwd)

    # Parse named parameters
    while [[ $# -gt 0 ]]; do
        case $1 in
            --name)
                project_name="$2"
                shift 2
                ;;
            --directory)
                project_directory="$2"
                shift 2
                ;;
            *)
                echo "Unknown parameter: $1"
                echo "Usage: lint_cangjie_project --name PROJECT_NAME --directory PROJECT_DIRECTORY"
                cd "$original_directory"
                return 1
                ;;
        esac
    done

    # Validate required parameters
    if [[ -z "$project_name" || -z "$project_directory" ]]; then
        echo "Error: both project name and directory must be specified"
        echo "Usage: lint_cangjie_project --name PROJECT_NAME --directory PROJECT_DIRECTORY"
        cd "$original_directory"
        return 1
    fi

    # "cjpm build --lint --verbose" command hangs with Cangjie 1.0.0
    # Use cjlint workaround instead
    cjlint_output_file="./cjlint.log"
    cjlint_nocolor_output_file="./cjlint_nocolor.log"
    cjlint_config_directory=$script_home_directory/cjlint # path to the directory with cjlint "config" directory

    cd "$project_directory"
    remove_files_by_pattern "*.log"       "$project_name log files"

    echo "$project_name: running cjlint..."
    echo ""
    
    echo "Following cjlint rules are removed from cjlint config file: scripts/cangjie/cjlint/config/cjlint_rule_list.json"
    echo -e "${Y}[G.OTH.02]${N} error: G.OTH.02: 127:0:0:1, is sensitive information is hard-coded in the program"
    echo -e "${Y}[G.OTH.03]${N} error: G.OTH.03: https://qwerty.tld is public url, hard-coded in the program"
    echo -e "${Y}[G.FUN.02]${N} error: G.FUN.02: Parameter 'qwerty' is unused parameter"
    echo -e "${Y}[G.ITF.04]${N} warning: G.ITF.04: The type of parameter 'qwerty' is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter."
    echo -e "${Y}[G.EXP.03]${N} error: G.EXP.03: Right operand 'qwerty' include side effect"
    echo -e "${Y}[G.CHK.04]${N} error: G.CHK.04: Regular expression: '...' is susceptible to ReDos attacks, any regular expression containing a grouping expression with repetition that is itself repeated is going to be vulnerable."
    echo "To enable the rule, please append the id of the rule to the config file: scripts/cangjie/cjlint/config/cjlint_rule_list.json"
    echo ""

    # -f - source directory to analyze
    # -c - path to the directory with cjlint "config" directory 
    cjlint -f ./src -c $cjlint_config_directory > $cjlint_output_file 2>&1
    echo -e "${G}[OK]${N} $project_name: \"cjlint\" succeeded"

    echo "$project_name - removing ANSI colors from cjlint output..."
    cat $cjlint_output_file | sed -r "s/\x1B\[[0-9;]*[mK]//g" > $cjlint_nocolor_output_file
    echo -e "${G}[OK]${N} $project_name: cjlint output decolorized"

    if cat $cjlint_nocolor_output_file | grep -q "error:"; then
        echo "cjlint errors:"
        echo "===================="
        cat $cjlint_nocolor_output_file | grep "error:"
        echo "===================="
        echo ""
        echo -e "${R}[FAIL] $project_name: cjlint errors detected${N}"
        echo ""
        cd "$original_directory"
        exit 1
    fi

    print_status "$project_name: cjlint succeeded"
    cd "$original_directory"
}

# Setup OpenSSL library path for TLS tests
setup_openssl_library_path() {
    os="$(uname -s)"
    case "$os" in
        Darwin)
            # Ensure Homebrew exists
            if ! command -v brew >/dev/null 2>&1; then
                echo -e "${R}Homebrew not found${N}. Please install it or set DYLD_LIBRARY_PATH manually" >&2
                echo
                echo -e "${Y}Please make sure you have libcrypto.so and libcrypto.so.3 installed or @Skip t_ssl_e2e_test.cj and t_ssl_transport_factory_test.cj${N}"
                exit 1
            fi
            openssl_lib="$(brew --prefix openssl@3)/lib"
            export DYLD_LIBRARY_PATH="${openssl_lib}:${DYLD_LIBRARY_PATH:-}"
            ;;
        Linux)
            if ! check_libcrypto_on_linux; then
                echo -e "${Y}Please make sure you have libcrypto.so and libcrypto.so.3 installed or @Skip t_ssl_e2e_test.cj and t_ssl_transport_factory_test.cj${N}"
                echo
                echo -e "${Y}For Linux, perform the following operations:${N}"
                echo -e "${Y}- Install the OpenSSL 3 development tool package using the package management tool of the system if the tool supports the installation,${N}"
                echo -e "${Y}and ensure that the system installation directory contains the libcrypto.so and libcrypto.so.3 dynamic library files.${N}"
                echo -e "${Y}For example, on Ubuntu 22.04, run the sudo apt install libssl-dev command to install the libssl-dev tool package.${N}"
                exit 1
            fi
            ;;
        CYGWIN*|MINGW*|MINGW32*|MSYS*)
            echo -e "${Y}Please configure library path or @Skip t_ssl_e2e_test.cj and t_ssl_transport_factory_test.cj${N}"
            echo
            echo -e "${Y}For Windows, perform the following operations:${N}"
            echo -e "${Y}- Download and install the OpenSSL 3.x.x source code compilation software package for the x64 architecture, or download and install the OpenSSL 3.x.x software package precompiled by a third party for developers.${N}"
            echo -e "${Y}- Ensure that the installation directory contains the libcrypto.dll.a (or libcrypto.lib) and libcrypto-3-x64.dll library files.${N}"
            echo -e "${Y}- Set the directory containing the libcrypto.dll.a (or libcrypto.lib) to the environment variable LIBRARY_PATH, and the directory containing libcrypto-3-x64.dll to the environment variable PATH.${N}"
            echo
            echo -e "${Y}Please fix this esac branch if you have a Windows OS.${N}"
            exit 1
            ;;
        *)
            echo -e "${Y}Unsupported OS: $os${N}."
            echo -e "${Y}Please configure library path or @Skip t_ssl_e2e_test.cj and t_ssl_transport_factory_test.cj${N}"
            exit 1
            ;;
    esac
}

check_libcrypto_on_linux() {
  arch="$(uname -m)"
  case "$arch" in
    x86_64)
      dirs="/usr/lib/x86_64-linux-gnu /lib/x86_64-linux-gnu"
      ;;
    aarch64|arm64)
      dirs="/usr/lib/aarch64-linux-gnu /lib/aarch64-linux-gnu"
      ;;
    *)
      echo -e "${R}Unsupported arch: $arch${N}"
      return 2
      ;;
  esac

  local ok=0 found_so3=0 found_so=0

  for d in $dirs; do
    [ -f "$d/libcrypto.so.3" ] && found_so3=1
    [ -f "$d/libcrypto.so" ]   && found_so=1
  done

  if [ $found_so3 -eq 1 ]; then
    echo -e "${G}[OK]${N} libcrypto.so.3 found (runtime)"
  else
    echo -e "${R}[FAIL]${N} libcrypto.so.3 not found (install runtime: libssl3)"
    ok=1
  fi

  if [ $found_so -eq 1 ]; then
    echo -e "${G}[OK]${N} libcrypto.so found (dev link)"
  else
    echo -e "${R}[FAIL]${N} libcrypto.so not found (install dev package: libssl-dev)"
    ok=1
  fi

  return $ok
}