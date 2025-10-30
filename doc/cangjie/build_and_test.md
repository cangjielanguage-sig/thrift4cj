# Build And Test Instructions

## Table of Contents

- [Prerequisites](#prerequisites)
  - [Common Prerequisites](#common-prerequisites)
  - [Prerequisites For Linux](#prerequisites-for-linux)
  - [Prerequisites For Windows](#prerequisites-for-windows)
- [Getting Started](#getting-started)
- [Build And Run Tests on Linux/MacOS](#build-and-run-tests-on-linuxmacos)
  - [Bootstrap and autoreconf](#bootstrap-and-autoreconf)
  - [Configure required modules](#configure-required-modules)
  - [Build All Libraries](#build-all-libraries)
  - [Run Tests](#run-tests)
  - [Run Cross Tests](#run-cross-tests)
  - [Run Performance Tests](#run-performance-tests)
- [Build And Run Tests on Windows](#build-and-run-tests-on-windows)
  - [Via Git Bash](#via-git-bash)
  - [Via CMD](#via-cmd)
- [Run Linter](#run-linter)
- [Run RPC Runtime Library Tests](#run-rpc-runtime-library-tests)
- [Test Coverage](#test-coverage)
- [Running Benchmarks](#running-benchmarks)
  - [Cangjie Benchmarks](#cangjie-benchmarks)
  - [Java Benchmarks](#java-benchmarks)
- [Running Tutorial](#running-tutorial)
- [Troubleshooting](#troubleshooting)

## Prerequisites

### Common Prerequisites

The thrift4cj project uses

- The native Cangjie package manager (cjpm) for building, testing, and running the Cangjie benchmark project
- C++ compiler and build tools for thrift compiler
- JDK and Gradle for building, testing, and running the Java benchmark projects
- OpenSSL for running tests and cross tests

**Note:** The process of installing and configuring the Cangjie SDK, the Cangjie STDX library and JDK is outside the scope of this document. Please refer to the official documentation for the detailed installation instructions.

The following software must be installed prior to building and testing the project.

### Cangjie SDK

The Cangjie homepage provides links to installation packages for your target platform.
This project was created with Cangjie SDK 1.0.0.

- [Cangjie homepage](https://gitcode.com/Cangjie)
- [Cangjie SDK 1.0.1](https://cangjie-lang.cn/download/1.0.1)

### Cangjie STDX Library

The project uses the Cangjie STDX library for TLS, HTTP client operations and logging. The project was developed and tested with the Cangjie STDX library version 1.0.1.1.

- [Cangjie STDX 1.0.1.1](https://gitcode.com/Cangjie/cangjie-stdx-bin/releases/v1.0.1.1)

### JDK

The JDK and Gradle are required to run the Java benchmarks. The project was developed and tested with JDK 11 or 17.
The project was tested with Gradle 8.5. Download and install latest gradle from

- [services.gradle.org/ distributions](https://services.gradle.org/distributions/)
  - [gradle-8.5-bin.zip](https://services.gradle.org/distributions/gradle-8.5-bin.zip)

### OpenSSL

- Required for running TLS-based tests

## Prerequisites For Linux

### Required Packages

Install following packages

```
apt install -y -qq \
    git \
    cmake flex bison ccache clang clang-format lld libtool pkg-config \
    automake autoconf g++-10 \
    libssl-dev libboost-all-dev libevent-dev libssl-dev libqt5core5a \
    libqt5network5 qtbase5-dev \
    python3 python-is-python3 \
    ant
```

#### Optional Packages

Golang, Rust are required to run run additional cross tests against Cangjie library. The project was tested with

- Golang 1.24.4
- Rust 1.90.0
- Kotlin 1.3

## Prerequisites For Windows

### Microsoft Visual Studio

Microsoft Visual Studio is a recommended tool to build the compiler on Windows. Download and install Visual Studio 2022 Community Edition:

- https://visualstudio.microsoft.com/vs/
  - Choose "Community 2022" from dropdown list

During setup choose "Desktop development with C++" and select following features:

- ![Visual Studio Installation Details](images/visual-studio-installation-details.png)

### OpenSSL

Use OpenSSL for Windows. Download and install Win64 OpenSSL v3.5.3:

- [Win32/Win64 OpenSSL](https://slproweb.com/products/Win32OpenSSL.html)
  - [Win64OpenSSL-3_5_3.msi](https://slproweb.com/download/Win64OpenSSL-3_5_3.msi)

### Bison

Use Flex and Bison for Microsoft Windows. Download and install the latest release 2.5.25:

- [WinFlexBison - Flex and Bison for Microsoft Windows](https://github.com/lexxmark/winflexbison/releases)
  - [win_flex_bison-2.5.25.zip](https://github.com/lexxmark/winflexbison/releases/download/v2.5.25/win_flex_bison-2.5.25.zip)
    - Unzip the archive to the local directory and add this path to the PATH enviroment variable.

### CMake

Use CMake for Windows. Download and install the latest release 4.1.1:

- [CMake](https://cmake.org/download/)
  - [cmake-4.1.1-windows-x86_64.msi](https://github.com/Kitware/CMake/releases/download/v4.1.1/cmake-4.1.1-windows-x86_64.msi)
    - Check option "Add CMake to system PATH" during the installation process.

### Git for Windows

Git for Windows. Download and install the latest version 2.51.0:

- [Git for Windows](https://git-scm.com/downloads/win)
  - [Git-2.51.0-64-bit.exe](https://github.com/git-for-windows/git/releases/download/v2.51.0.windows.1/Git-2.51.0-64-bit.exe)
    - Install Git Bash (NOTE: add installation directoty to PATH env variable!)

## Getting Started

Clone the repository:

```bash
$ git clone https://gitcode.com/Cangjie-TPC/thrift4cj.git
$ cd thrift4cj
```

## Build And Run Tests on Linux/MacOS

### Bootstrap and autoreconf

From the root of the repository run the following commands:

```bash
$ ./bootstrap.sh
$ autoreconf
```

### Configure required modules

```bash
$ ./configure             \
  --with-cangjie          \
  --with-java             \
  --with-go               \
  --with-rs               \
  --with-kotlin           \
                          \
  --without-cpp           \
  --without-c_glib        \
  --without-cl            \
  --without-d             \
  --without-dart          \
  --without-erlang        \
  --without-haxe          \
  --without-lua           \
  --without-netstd        \
  --without-nodejs        \
  --without-nodets        \
  --without-perl          \
  --without-php           \
  --without-php_extension \
  --without-py3           \
  --without-python        \
  --without-ruby          \
  --without-swift
```

### Build All Libraries

```bash
$ make
```

### Run Tests

```bash
$ make check
```

### Run Cross Tests

```bash
$ make cross
```

### Run Performance Tests

```bash
$ make cross-perf
```

## Build And Run Tests on Windows

## Via Git Bash

- Open Explorer window from the root of the repository
- Use right mouse click to open the context menu
- Click on the "Open Git Bash here" menu item
- Run "cangjie-build-test-via-cmake.sh" in the console

```GitBash
./cangjie-build-test-via-cmake.sh
```

## Via CMD

- Open cmd.exe
- Change directory to the top of the repository
- Execute `cangjie-build-test-via-cmake.cmd`

```GitBash
cangjie-build-test-via-cmake.cmd
```

## Run Linter

Change to the Cangjie library project directory:

```bash
$ cd lib/cangjie
```

Run the `cjlint` command.

```bash
cjlint -f src -c "../../scripts/cangjie/cjlint"
```

## Run RPC Runtime Library Tests

Change to the Cangjie library project directory:

```bash
$ cd lib/cangjie
```

Run the `cjpm test` command.

```bash
$ cjpm test --no-color --show-all-output --no-progress
```

This command runs all unit tests and displays the total number of tests.

### Run Cross Tests (via CMD.exe)

- Open cmd.exe
- Change directory to the top of the repository
- Execute `cangjie-run-crosstests-via-cmake.cmd`

```GitBash
cangjie-run-crosstests-via-cmake.cmd
```

## Test Coverage

To generate test coverage reports, follow the steps below.

Change to the Cangjie library project directory:

```bash
$ cd lib/cangjie
```

Run the `cjpm test` command with additional parameters to collect coverage information.

```bash
$ cjpm test --coverage --no-color --show-all-output --no-progress
```

Generate the HTML coverage report:

```bash
$ cjcov --html-details --exclude=*_test.cj --output=reports
```

View the coverage report by changing to the `reports` directory and opening the `index.html` file in your web browser.

## Running Benchmarks

**Note:** You can refer to a separate [README.md](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/master/benchmarks/README.md) documentation page about running benchmarks.

### Cangjie Benchmarks

From the root of the repository change to the Cangjie benchmarks project:

```bash
$ cd benchmark/cangjie
```

Generate required source files

```bash
$ ../../compiler/cpp/thrift --gen cangjie --out ./src benchmark.thrift
$ cjfmt -d src
```

Run the benchmarks:

```bash
$ cjpm run
$ cjpm bench
```

The output will contain a table with information about the average serialization time for different test scenarios.

### Java Benchmarks

**Prerequisites:** Ensure JDK 11 or 17 is installed and configured.

From the root of the repository change to the Java benchmarks project:

```bash
$ cd benchmark/java
```

Generate required source files

```bash
$ ../../compiler/cpp/thrift --gen java --out ./src benchmark.thrift
```

Run the Gradle benchmark:

```bash
$ ./gradlew clean run
```

The output will contain a table with information about the average serialization time, allowing you to compare performance between Cangjie and Java implementations.

### Run Benchmarks in Windows (both Cangjie and Java)

- Open cmd.exe
- Change directory to the top of the repository
- Execute `cangjie-run-benchmarks-via-cmake.cmd`

```GitBash
cangjie-run-benchmarks-via-cmake.cmd
```

## Running Tutorial

From the root of the repository change to the tutorial project:

```bash
$ cd tutorial/cangjie
```

Generate Cangjie code from the Thrift definition:

```bash
$ thrift --gen cangjie -r --out ./src ../../tutorial/tutorial.thrift
```

Build and test the tutorial application:

```bash
$ cjpm build
$ cjpm test --no-color --show-all-output
```

Run the tutorial application:

```bash
$ cjpm run
```

## Troubleshooting

If you encounter any issues during the build or test process:

1. Ensure all prerequisites are properly installed and configured.
2. Verify that the required Cangjie SDK environment variables are correctly configured using the `envsetup` script.
3. Check that you are using the correct versions as specified in the prerequisites.
4. For Java benchmark issues, verify your JDK installation and the `JAVA_HOME` environment variable.

For additional help, please refer to the project's issue tracker or documentation.
