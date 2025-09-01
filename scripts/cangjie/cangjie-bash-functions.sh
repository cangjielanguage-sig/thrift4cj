#!/usr/bin/env bash

script_home_directory=$(cd -P -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
source "$script_home_directory/../bash-functions.sh" # Load common functions

# ANSI color codes for output
G='\033[1;32m' # Green
Y='\033[1;33m' # Yellow
R='\033[1;31m' # Red
B='\033[1;34m' # Blue
N='\033[0m'    # No color

run_cjclean() {
    local project_name="$1"
    local project_directory="$2"
    if [ -z "$project_directory" ]; then # exit if project directory parameter is empty
        echo -e "${R}[ERROR] $project_name: project directory parameter is empty${N}"
        exit 1
    fi
    local original_directory=$(pwd)
    # Change to the project directory
    run_command "$project_name" cd "$project_directory"

    run_command "$project_name" "cjpm" "clean"

    # Remove standard directories
    remove_directory "$project_name" ".cache"
    remove_directory "$project_name" "target"
    remove_directory "$project_name" "cov_output"

    # Remove reports directories
    remove_directory "$project_name" "reports"

    # Remove standard file patterns
    remove_files_by_pattern "$project_name" "*.lock"
    remove_files_by_pattern "$project_name" "*.gcno"
    remove_files_by_pattern "$project_name" "*.gcda"
    remove_files_by_pattern "$project_name" "*.log"
    remove_files_by_pattern "$project_name" "*.macrocall"

    run_command "$project_name" "cd" "$original_directory"
    print_status "$project_name: cleanup succeeded"
}

# Usage: run_cjlint PROJECT_NAME PROJECT_DIRECTORY [--ignore-default-config] [--ignore-warnings]
run_cjlint() {
    local project_name="$1"
    local project_directory="$2"
    local use_default_config=true
    local enable_warnings=true
    local original_directory=$(pwd)
    # Use pre-defined absolute path to scripts/cangjie directory
    local script_home_directory="$script_home_directory"

    # Validate required positional parameters
    if [[ -z "$project_name" || -z "$project_directory" ]]; then
        echo "Error: both project name and directory must be specified"
        echo "Usage: run_cjlint PROJECT_NAME PROJECT_DIRECTORY [--ignore-default-config] [--ignore-warnings]"
        cd "$original_directory"
        return 1
    fi

    # Skip the first two positional arguments and parse optional named parameters
    shift 2
    while [[ $# -gt 0 ]]; do
        case $1 in
            --ignore-default-config)
                use_default_config=false
                shift
                ;;
            --ignore-warnings)
                enable_warnings=false
                shift
                ;;
            *)
                echo "Unknown parameter: $1"
                echo "Usage: run_cjlint PROJECT_NAME PROJECT_DIRECTORY [--ignore-default-config] [--ignore-warnings]"
                cd "$original_directory"
                return 1
                ;;
        esac
    done

    # "cjpm build --lint --verbose" command hangs with Cangjie 1.0.0
    # Use cjlint workaround instead
    cjlint_output_file="./cjlint.log"
    cjlint_nocolor_output_file="./cjlint_nocolor.log"
    cjlint_config_directory=$script_home_directory/cjlint # path to the directory with cjlint "config" directory

    cd "$project_directory"
    remove_files_by_pattern "$project_name" "*.log"

    echo "$project_name: running cjlint..."
    echo ""
    
    # echo "Following cjlint rules are removed from cjlint config file: scripts/cangjie/cjlint/config/cjlint_rule_list.json"
    # echo -e "${Y}[G.OTH.02]${N} error: G.OTH.02: 127:0:0:1, is sensitive information is hard-coded in the program"
    # echo -e "${Y}[G.OTH.03]${N} error: G.OTH.03: https://qwerty.tld is public url, hard-coded in the program"
    # echo -e "${Y}[G.FUN.02]${N} error: G.FUN.02: Parameter 'qwerty' is unused parameter"
    # echo -e "${Y}[G.ITF.04]${N} warning: G.ITF.04: The type of parameter 'qwerty' is interface, please avoid directly using interface as type parameter, and Try to constrain the generic type by interface as type parameter."
    # echo -e "${Y}[G.EXP.03]${N} error: G.EXP.03: Right operand 'qwerty' include side effect"
    # echo -e "${Y}[G.CHK.04]${N} error: G.CHK.04: Regular expression: '...' is susceptible to ReDos attacks, any regular expression containing a grouping expression with repetition that is itself repeated is going to be vulnerable."
    # echo "To enable the rule, please append the id of the rule to the config file: scripts/cangjie/cjlint/config/cjlint_rule_list.json"

    # -f - source directory to analyze
    # -c - path to the directory with cjlint "config" directory (optional)
    if [[ "$use_default_config" == true ]]; then
        echo "$project_name: running cjlint with config ($cjlint_config_directory)..."
        cjlint -f ./src -c $cjlint_config_directory > $cjlint_output_file 2>&1
    else
        echo "$project_name: running cjlint without config (using defaults)..."
        cjlint -f ./src > $cjlint_output_file 2>&1
    fi
    echo -e "${G}[OK]${N} $project_name: \"cjlint\" succeeded"

    echo "$project_name: removing ANSI colors from cjlint output..."
    cat $cjlint_output_file | sed -r "s/\x1B\[[0-9;]*[mK]//g" > $cjlint_nocolor_output_file
    echo -e "${G}[OK]${N} $project_name: cjlint output decolorized"

    echo "$project_name: checking cjlint output for errors..."
    if cat $cjlint_nocolor_output_file | grep -q "error:"; then
        echo "${R}cjlint errors:${N}"
        echo "===================="
        cat $cjlint_nocolor_output_file | grep "error:"
        echo "===================="
        echo ""
        echo -e "${R}[FAIL] $project_name: cjlint errors detected${N}"
        echo ""
        cd "$original_directory"
        exit 1
    fi

    if [[ "$enable_warnings" == true ]]; then
        echo "$project_name: checking cjlint output for warnings..."   
        if cat $cjlint_nocolor_output_file | grep -q "warning:"; then
            echo -e "${R}cjlint warnings:${N}"
            echo "===================="
            cat $cjlint_nocolor_output_file | grep "warning:"
            echo "===================="
            echo ""
            echo -e "${R}[FAIL] $project_name: cjlint warnings detected${N}"
            echo ""
            cd "$original_directory"
            exit 1
        fi
    else
        echo "$project_name: skipping warning checks (--ignore-warnings specified)..."
    fi

    cd "$project_directory"
    remove_files_by_pattern "$project_name" "*.log"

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