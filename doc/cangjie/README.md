# thrift4cj: Developer Guide & API Reference

## Table of Contents

- [Introduction](#introduction)
- [Key Features](#key-features)
  - [Supported Languages](#supported-languages)
- [Dependencies](#dependencies)
  - [Standard Library Components](#standard-library-components)
  - [STDX Library Components](#stdx-library-components)
- [Project Structure](#project-structure)
  - [Compiler](#compiler)
    - [Compiler Options](#compiler-options)
  - [RPC Library](#rpc-library)
  - [Tests](#tests)
    - [Unit Tests](#unit-tests)
    - [Generation Tests](#generation-tests)
    - [Cross-Language Tests](#cross-language-tests)
  - [Benchmarks](#benchmarks)
  - [Tutorial](#tutorial)
    - [Tutorial Components](#tutorial-components)
    - [Demonstrated Features](#demonstrated-features)
    - [Running the Tutorial](#running-the-tutorial)

## Introduction

This user guide provides a high‑level overview of the thrift4cj framework, including its capabilities, architecture, and links to detailed API documentation and runnable examples.

Apache Thrift is a software framework for scalable cross-language services development. It combines a software stack with a code generation engine to build services that work efficiently and seamlessly between different programming languages and platforms.

This is the original [Apache Thrift](https://thrift.apache.org/) framework extended with Cangjie language support, providing comprehensive support for Thrift IDL (Interface Definition Language) compilation, serialization protocols, and transport mechanisms optimized for the Cangjie ecosystem.

## Key Features

- Native Cangjie code generation from Thrift IDL files:
  - Constants
  - Structs
  - Unions
  - Enums
  - Exceptions
- Multiple Protocol Support for efficient data serialization:
  - Binary
  - Compact
  - JSON
  - Multiplexed
- Comprehensive Transport Layer with connection pooling:
  - Socket
  - SSL/TLS
  - HTTP
  - Memory Buffer
  - Framed
  - Fast Framed (optimized, reduced allocation overhead)
  - Paged Byte Array (page-based memory pool for high-throughput serialization)
  - File
- Server Implementations:
  - Simple server architecture
  - Threaded server architecture
- SSL/TLS Security
- Performance Benchmarks:
  - End-to-end performance tests via cross tests runner
  - Java vs Cangjie implementation comparison across Binary, Compact, and JSON protocols
- Cross-Platform Compatibility:
  - Linux (x86_64, aarch64)
  - macOS (aarch64)
  - Windows (x86_64)

### Supported Languages

The thrift4cj implementation has been successfully tested for cross-language compatibility with the following languages through comprehensive cross-tests:

- Cangjie
- Java
- Go
- Kotlin  
- Rust
  - Note: Cross-language compatibility with Rust is limited due to an issue in the Rust library's compact protocol implementation. Rust compact protocol implementation fails with all other languages.

## Dependencies

Version 1.0.4 of the thrift4cj library was built and tested with:

- Cangjie standard library 1.0.4
- Cangjie STDX library version 1.0.4.1

The Cangjie implementation leverages both the standard library `std.*` and the extended library `stdx.*` components to provide comprehensive RPC functionality.

### Standard Library Components

- `std.core.*` - Core language features such as collections, iterators, interfaces
- `std.collection.*` - Basic collecations
- `std.convert.*` - Type conversion utilities like Parsable and Formattable
- `std.net.*` - Network primitives for socket operations
- `std.io.*` - Input/Output streams
- `std.fs.*` - File system operations
- `std.binary.*` - Binary data handling for little/big endian support
- `std.sync.*` - Thread synchronization routines
- `std.random.*` - Random number utilities

### STDX Library Components

- `stdx.net.tls.*` - TLS/SSL implementation
- `stdx.net.http.*` - HTTP protocol support
- `stdx.crypto.x509.*` - X.509 certificate handling
- `stdx.log.*` - Logging system (Logger, getGlobalLogger, LogLevel)

## Project Structure

The Apache Thrift project is organized into several key directories that reflect its modular design and multi-language nature. At the top level, it contains core components such as the compiler, libraries for each supported language, the cross-language test framework, and a set of tutorial projects. This structure allows developers to navigate the source tree efficiently, contribute to specific language implementations, or modify the core serialization and transport logic independently.

```
├── compiler/                      # Compiler for Thrift IDL (implemented in C++)
│   └── cpp/src/thrift/generate/   # - Code Generators
│       ├── cangjie/               #   - Cangjie
│       └── ...
├── doc/                           # Documentation
│   ├── cangjie/                   # - for Cangjie
│   └── ...
├── lib/                           # RPC Libraries
│   ├── cangjie/                   # - Cangjie
│   ├── go/                        # - Go
│   ├── java/                      # - Java
│   ├── kotlin/                    # - Kotlin
│   ├── rs/                        # - Rust
│   └── ...
├── test/                          # Crosstest Suites
│   ├── cangjie/                   # - Cangjie
│   └── ...
└── tutorial/                      # Tutorial Examples
    ├── cangjie/                   # - Cangjie
    └── ...
```

### Compiler

The Thrift compiler is a code generation tool that transforms Thrift IDL (Interface Definition Language) files into native Cangjie source code. The compiler can automatically generate a complete, ready-to-use Cangjie project structure including `cjpm.toml` with all necessary dependencies pre-configured. This eliminates the need for manual project setup and dependency management, allowing developers to start working immediately with generated code.

```bash
# Compile IDL file to Cangjie code
thrift --gen cangjie tutorial.thrift

# Compile with cjpm.toml project structure
thrift --gen cangjie:generateCjpmTomlFile,depPath=/path/to/thrift4cj tutorial.thrift

# Compile with namespace reuse option
thrift --gen cangjie:reuseAnyNamespace tutorial.thrift
```

#### Compiler Options

- `generateCjpmTomlFile` - Generate cjpm.toml and 'src' directory structure. Output layout: `<out>/gen-cangjie/cjpm.toml` and `<out>/gen-cangjie/src/*.cj` (default: false)
- `depPath=<path>` - **REQUIRED** when using `generateCjpmTomlFile`. Path to thrift4cj library for cjpm.toml [dependencies] section. Note: This is a temporary workaround until cjpm supports Git repository references. Refer [Cangjie: unable to reference the library which resides not in the topmost directory of the repository](https://gitcode.com/Cangjie-TPC/thrift4cj/issues/50) for more details.
- `reuseAnyNamespace` - If no 'namespace cangjie' or 'namespace *' is set in the IDL file, reuse another declared namespace (java/kotlin/cpp/swift/...)

### RPC Library

The RPC library (`lib/cangjie`) is the runtime component that provides all functionality needed for Thrift-based communication in Cangjie applications. The library implemented entirely in Cangjie and is organized into three main layers:

- Protocol Layer - handles data serialization formats (Binary, Compact, JSON, Multiplexed)
- Transport Layer - manages data transmission mechanisms (Socket, HTTP, SSL, Memory, Framed, File)
- Service Layer - implements client-server communication patterns (Client, Server, Processor)

Additionally, the library provides a comprehensive type system, exception handling hierarchy, and utility functions for common operations. The clean interface-based design ensures type safety, extensibility, and seamless integration with generated code.

For detailed architecture information, see [Architecture Overview](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/master/doc/cangjie/architecture.md).

### Tests

The thrift4cj implementation includes comprehensive testing infrastructure.

#### Unit Tests

The Cangjie library includes extensive unit tests for all components:
- [lib/cangjie/src/](https://gitcode.com/Cangjie-TPC/thrift4cj/tree/master/lib/cangjie/src/) - 930+ test files covering protocols, transports, servers, and data types, test coverage is 92.4%

#### Generation Tests  

Generation tests for the Thrift IDL compiler ensuring code generation works correctly:
- [test/cangjie/gen_test/](https://gitcode.com/Cangjie-TPC/thrift4cj/tree/master/test/cangjie/gen_test/) - Tests compiler functionality on all .thrift file types including constants, enums, exceptions, structs, services, and typedefs

#### Cross-Language Tests

Comprehensive cross-language compatibility testing:
- [test/cangjie/src/](https://gitcode.com/Cangjie-TPC/thrift4cj/tree/master/test/cangjie/src/) - 462 integration tests verifying Cangjie protocol implementation compatibility with Java, Go, Kotlin, and Rust protocol implementations

The testing suite ensures reliable cross-language communication and validates that the Cangjie implementation maintains full compatibility with the Apache Thrift specification.

The full cross-language test suite can be executed via `make cross` from the root of the repository. All 462 Cangjie-involving tests pass successfully. The only failures in the full suite (31 cases) are caused by a known upstream issue in the Rust Thrift library's compact protocol implementation (see [Supported Languages](#supported-languages)).

##### Cangjie Cross-Test Results Summary

| Direction          | Binary | Compact | JSON | SSL/TLS |  Passed |
|:-------------------|:------:|:-------:|:----:|:-------:|--------:|
| Cangjie → Cangjie  |   ✓    |    ✓    |  ✓   |    ✓    | 120/120 |
| Cangjie → Java     |   ✓    |    ✓    |  ✓   |    ✓    | 120/120 |
| Java → Cangjie     |   ✓    |    ✓    |  ✓   |    ✓    | 120/120 |
| Cangjie → Go       |   ✓    |    ✓    |  ✓   |    ✓    |  36/36  |
| Go → Cangjie       |   ✓    |    ✓    |  ✓   |    ✓    |  24/24  |
| Cangjie → Kotlin   |   ✓    |    ✓    |  ✓   |  —\*\*  |  12/12  |
| Kotlin → Cangjie   |   ✓    |    ✓    |  ✓   |  —\*\*  |   6/6   |
| Cangjie → Rust     |   ✓    |   —\*   |  —   |   —     |  12/12  |
| Rust → Cangjie     |   ✓    |   —\*   |  —   |   —     |  12/12  |
| **Total**          |        |         |      |         | **462/462** |

\* Rust compact protocol is broken upstream — affects all language pairs involving Rust, not specific to Cangjie.

\*\* Kotlin test infrastructure does not support SSL/TLS — this is a Kotlin test server/client limitation, not a Cangjie limitation. Cangjie covers all protocol and transport combinations available in the Kotlin test configuration.

**Protocol families tested:** Binary (binary, multi, multi-binary), Compact (compact, multic, multic-compact), JSON (json, multij, multij-json).

**Transports tested:** buffered, framed, fastframed, framed-fastframed, fastframed-framed — each over TCP and (where supported) SSL/TLS. Go → Cangjie additionally supports HTTP and HTTP over SSL/TLS.

##### Full Cross-Test Log

Below is the complete output of a cross test run covering all supported server-client language combinations (Cangjie, Java, Go, Kotlin, Rust) across all protocols and transports.
```
/usr/bin/python test/test.py --retry-count 5 --skip-known-failures --server cangjie,,,,,java,,,,,,go,,,,,rs,,,kotlin, --client cangjie,,,,,java,,,,,,go,,,,,rs,,,kotlin, --regex ".*"
Apache Thrift - Integration Test Suite
Wed Apr 08 00:58:02 2026
===============================================================================
server-client:          protocol:         transport:               result:
cangjie-cangjie         multij-json       framed-fastframed-ip     success
cangjie-cangjie         multic            framed-fastframed-ip     success
cangjie-cangjie         multij-json       framed-ip                success
cangjie-cangjie         multij-json       buffered-ip              success
cangjie-cangjie         multic-compact    framed-ip                success
cangjie-cangjie         multij-json       fastframed-ip            success
cangjie-cangjie         multij-json       fastframed-framed-ip     success
cangjie-cangjie         multi-binary      buffered-ip              success
cangjie-cangjie         multi-binary      fastframed-framed-ip     success
cangjie-cangjie         multi-binary      framed-fastframed-ip     success
cangjie-cangjie         multic            fastframed-framed-ip     success
cangjie-cangjie         multic            buffered-ip              success
cangjie-cangjie         multic            framed-ip                success
cangjie-cangjie         multic            fastframed-ip            success
cangjie-cangjie         multi-binary      framed-ip                success
cangjie-cangjie         multi-binary      fastframed-ip            success
cangjie-cangjie         multic-compact    framed-fastframed-ip     success
cangjie-cangjie         multic-compact    buffered-ip              success
cangjie-cangjie         multic-compact    fastframed-framed-ip     success
cangjie-cangjie         multic-compact    fastframed-ip            success
cangjie-cangjie         compact           framed-ip                success
cangjie-cangjie         compact           framed-fastframed-ip     success
cangjie-cangjie         compact           buffered-ip              success
cangjie-cangjie         compact           fastframed-framed-ip     success
cangjie-cangjie         compact           fastframed-ip            success
cangjie-cangjie         multi-binary      framed-ip                success
cangjie-cangjie         multi-binary      framed-fastframed-ip     success
cangjie-cangjie         multi-binary      buffered-ip              success
cangjie-cangjie         multi-binary      fastframed-framed-ip     success
cangjie-cangjie         multi-binary      fastframed-ip            success
cangjie-cangjie         multi             framed-ip                success
cangjie-cangjie         multij-json       framed-ip-ssl            success
cangjie-cangjie         multij-json       framed-fastframed-ip-ssl success
cangjie-cangjie         multic            framed-ip-ssl            success
cangjie-cangjie         multij-json       fastframed-framed-ip-ssl success
cangjie-cangjie         multi-binary      framed-ip-ssl            success
cangjie-cangjie         multij-json       fastframed-ip-ssl        success
cangjie-cangjie         multi-binary      framed-fastframed-ip-ssl success
cangjie-cangjie         multi-binary      fastframed-framed-ip-ssl success
cangjie-cangjie         multic            framed-fastframed-ip-ssl success
cangjie-cangjie         multic            fastframed-ip-ssl        success
cangjie-cangjie         multi-binary      fastframed-ip-ssl        success
cangjie-cangjie         multic            fastframed-framed-ip-ssl success
cangjie-cangjie         multi-binary      buffered-ip-ssl          success
cangjie-cangjie         multic            buffered-ip-ssl          success
cangjie-cangjie         multij-json       buffered-ip-ssl          success
cangjie-cangjie         multic-compact    framed-ip-ssl            success
cangjie-cangjie         multic-compact    framed-fastframed-ip-ssl success
cangjie-cangjie         multic-compact    buffered-ip-ssl          success
cangjie-cangjie         multi             framed-fastframed-ip     success
cangjie-cangjie         multi             buffered-ip              success
cangjie-cangjie         multi             fastframed-framed-ip     success
cangjie-cangjie         multi             fastframed-ip            success
cangjie-cangjie         compact           framed-fastframed-ip-ssl success
cangjie-cangjie         binary            buffered-ip              success
cangjie-cangjie         compact           buffered-ip-ssl          success
cangjie-cangjie         multic-compact    fastframed-ip-ssl        success
cangjie-cangjie         multic-compact    fastframed-framed-ip-ssl success
cangjie-cangjie         compact           framed-ip-ssl            success
cangjie-cangjie         binary            framed-ip                success
cangjie-cangjie         binary            fastframed-framed-ip     success
cangjie-cangjie         binary            framed-fastframed-ip     success
cangjie-cangjie         compact           fastframed-framed-ip-ssl success
cangjie-cangjie         binary            fastframed-ip            success
cangjie-cangjie         compact           fastframed-ip-ssl        success
cangjie-cangjie         multi-binary      framed-ip-ssl            success
cangjie-cangjie         json              framed-ip                success
cangjie-cangjie         json              framed-fastframed-ip     success
cangjie-cangjie         json              buffered-ip              success
cangjie-cangjie         multi-binary      framed-fastframed-ip-ssl success
cangjie-cangjie         json              fastframed-ip            success
cangjie-cangjie         multic-compact    framed-ip                success
cangjie-cangjie         multic-compact    framed-fastframed-ip     success
cangjie-cangjie         json              fastframed-framed-ip     success
cangjie-cangjie         multic-compact    buffered-ip              success
cangjie-cangjie         multi-binary      buffered-ip-ssl          success
cangjie-cangjie         multic-compact    fastframed-framed-ip     success
cangjie-cangjie         multi-binary      fastframed-framed-ip-ssl success
cangjie-cangjie         multic-compact    fastframed-ip            success
cangjie-cangjie         multij-json       framed-ip                success
cangjie-cangjie         multij-json       framed-fastframed-ip     success
cangjie-cangjie         multij-json       buffered-ip              success
cangjie-cangjie         multij-json       fastframed-framed-ip     success
cangjie-cangjie         multi-binary      fastframed-ip-ssl        success
cangjie-cangjie         multij-json       fastframed-ip            success
cangjie-cangjie         multij            framed-ip                success
cangjie-cangjie         multij            framed-fastframed-ip     success
cangjie-cangjie         multij            buffered-ip              success
cangjie-cangjie         multij            fastframed-framed-ip     success
cangjie-cangjie         multi             framed-ip-ssl            success
cangjie-cangjie         multij            fastframed-ip            success
cangjie-cangjie         multi             framed-fastframed-ip-ssl success
cangjie-cangjie         multi             buffered-ip-ssl          success
cangjie-cangjie         multi             fastframed-framed-ip-ssl success
cangjie-cangjie         binary            framed-ip-ssl            success
cangjie-cangjie         binary            framed-fastframed-ip-ssl success
cangjie-cangjie         binary            buffered-ip-ssl          success
cangjie-cangjie         multi             fastframed-ip-ssl        success
cangjie-cangjie         binary            fastframed-framed-ip-ssl success
cangjie-cangjie         binary            fastframed-ip-ssl        success
cangjie-cangjie         json              framed-ip-ssl            success
cangjie-cangjie         json              framed-fastframed-ip-ssl success
cangjie-cangjie         json              fastframed-framed-ip-ssl success
cangjie-cangjie         json              fastframed-ip-ssl        success
cangjie-cangjie         json              buffered-ip-ssl          success
cangjie-cangjie         multic-compact    framed-ip-ssl            success
cangjie-cangjie         multic-compact    framed-fastframed-ip-ssl success
cangjie-cangjie         multic-compact    buffered-ip-ssl          success
cangjie-cangjie         multic-compact    fastframed-framed-ip-ssl success
cangjie-cangjie         multic-compact    fastframed-ip-ssl        success
cangjie-cangjie         multij-json       framed-ip-ssl            success
cangjie-cangjie         multij-json       framed-fastframed-ip-ssl success
cangjie-cangjie         multij-json       buffered-ip-ssl          success
cangjie-cangjie         multij-json       fastframed-framed-ip-ssl success
cangjie-cangjie         multij-json       fastframed-ip-ssl        success
cangjie-cangjie         multij            framed-ip-ssl            success
cangjie-cangjie         multij            framed-fastframed-ip-ssl success
cangjie-cangjie         multij            buffered-ip-ssl          success
cangjie-cangjie         multij            fastframed-framed-ip-ssl success
cangjie-cangjie         multij            fastframed-ip-ssl        success
cangjie-go              multij-json       framed-ip                success
cangjie-go              multij-json       framed-ip-ssl            success
cangjie-go              multij-json       buffered-ip              success
cangjie-go              multij-json       fastframed-framed-ip     success
cangjie-go              multi-binary      framed-ip                success
cangjie-go              multij-json       buffered-ip-ssl          success
cangjie-go              multi-binary      buffered-ip              success
cangjie-go              multij-json       fastframed-framed-ip-ssl success
cangjie-go              multi-binary      framed-ip-ssl            success
cangjie-go              multi-binary      fastframed-framed-ip     success
cangjie-go              multi-binary      buffered-ip-ssl          success
cangjie-go              compact           framed-ip                success
cangjie-go              compact           buffered-ip              success
cangjie-go              multi-binary      fastframed-framed-ip-ssl success
cangjie-go              compact           framed-ip-ssl            success
cangjie-go              compact           fastframed-framed-ip     success
cangjie-go              compact           buffered-ip-ssl          success
cangjie-java            multij-json       framed-fastframed-ip     success
cangjie-go              binary            framed-ip                success
cangjie-java            multij-json       framed-ip                success
cangjie-go              binary            buffered-ip              success
cangjie-go              compact           fastframed-framed-ip-ssl success
cangjie-go              binary            framed-ip-ssl            success
cangjie-go              binary            fastframed-framed-ip     success
cangjie-go              binary            buffered-ip-ssl          success
cangjie-java            multij-json       buffered-ip              success
cangjie-java            multij-json       fastframed-framed-ip     success
cangjie-go              json              framed-ip                success
cangjie-go              binary            fastframed-framed-ip-ssl success
cangjie-go              json              buffered-ip              success
cangjie-java            multij-json       fastframed-ip            success
cangjie-go              json              framed-ip-ssl            success
cangjie-java            multi-binary      framed-ip                success
cangjie-java            multi-binary      framed-fastframed-ip     success
cangjie-java            multi-binary      buffered-ip              success
cangjie-go              json              fastframed-framed-ip     success
cangjie-go              json              buffered-ip-ssl          success
cangjie-java            multi-binary      fastframed-framed-ip     success
cangjie-go              json              fastframed-framed-ip-ssl success
cangjie-java            multi-binary      fastframed-ip            success
cangjie-java            multic            framed-ip                success
cangjie-go              multic-compact    framed-ip                success
cangjie-java            multic            framed-fastframed-ip     success
cangjie-java            multic            buffered-ip              success
cangjie-java            multic            fastframed-framed-ip     success
cangjie-java            multic            fastframed-ip            success
cangjie-java            multic-compact    framed-ip                success
cangjie-java            multic-compact    framed-fastframed-ip     success
cangjie-java            multic-compact    fastframed-framed-ip     success
cangjie-java            multic-compact    buffered-ip              success
cangjie-java            multic-compact    fastframed-ip            success
cangjie-java            compact           framed-ip                success
cangjie-java            multij-json       framed-ip-ssl            success
cangjie-java            compact           framed-fastframed-ip     success
cangjie-java            multij-json       framed-fastframed-ip-ssl success
cangjie-java            compact           buffered-ip              success
cangjie-java            multij-json       buffered-ip-ssl          success
cangjie-java            multij-json       fastframed-framed-ip-ssl success
cangjie-java            compact           fastframed-framed-ip     success
cangjie-java            compact           fastframed-ip            success
cangjie-java            multij-json       fastframed-ip-ssl        success
cangjie-java            multi-binary      framed-ip-ssl            success
cangjie-java            multi-binary      framed-ip                success
cangjie-java            multi-binary      framed-fastframed-ip-ssl success
cangjie-go              multic-compact    framed-ip-ssl            success
cangjie-java            multi-binary      framed-fastframed-ip     success
cangjie-java            multi-binary      fastframed-framed-ip-ssl success
cangjie-java            multi-binary      fastframed-ip-ssl        success
cangjie-java            multi-binary      buffered-ip-ssl          success
cangjie-go              multic-compact    buffered-ip              success
cangjie-java            multic            framed-ip-ssl            success
cangjie-java            multi-binary      buffered-ip              success
cangjie-go              multic-compact    fastframed-framed-ip     success
cangjie-java            multi-binary      fastframed-framed-ip     success
cangjie-go              multic-compact    buffered-ip-ssl          success
cangjie-java            multic            framed-fastframed-ip-ssl success
cangjie-java            multic            buffered-ip-ssl          success
cangjie-java            multic            fastframed-framed-ip-ssl success
cangjie-java            multi-binary      fastframed-ip            success
cangjie-go              multic-compact    fastframed-framed-ip-ssl success
cangjie-java            multi             framed-ip                success
cangjie-java            multic            fastframed-ip-ssl        success
cangjie-java            multic-compact    framed-ip-ssl            success
cangjie-java            multic-compact    framed-fastframed-ip-ssl success
cangjie-java            multi             framed-fastframed-ip     success
cangjie-java            multic-compact    buffered-ip-ssl          success
cangjie-java            multic-compact    fastframed-framed-ip-ssl success
cangjie-java            multi             buffered-ip              success
cangjie-java            multi             fastframed-framed-ip     success
cangjie-java            multic-compact    fastframed-ip-ssl        success
cangjie-java            compact           framed-ip-ssl            success
cangjie-java            binary            framed-ip                success
cangjie-java            multi             fastframed-ip            success
cangjie-java            binary            fastframed-framed-ip     success
cangjie-java            compact           framed-fastframed-ip-ssl success
cangjie-java            binary            framed-fastframed-ip     success
cangjie-java            binary            buffered-ip              success
cangjie-java            compact           buffered-ip-ssl          success
cangjie-java            json              framed-ip                success
cangjie-java            binary            fastframed-ip            success
cangjie-java            json              framed-fastframed-ip     success
cangjie-java            compact           fastframed-framed-ip-ssl success
cangjie-java            compact           fastframed-ip-ssl        success
cangjie-java            json              buffered-ip              success
cangjie-java            json              fastframed-framed-ip     success
cangjie-java            multi-binary      framed-ip-ssl            success
cangjie-java            json              fastframed-ip            success
cangjie-java            multic-compact    framed-ip                success
cangjie-java            multi-binary      framed-fastframed-ip-ssl success
cangjie-java            multic-compact    framed-fastframed-ip     success
cangjie-java            multic-compact    buffered-ip              success
cangjie-java            multic-compact    fastframed-framed-ip     success
cangjie-java            multic-compact    fastframed-ip            success
cangjie-java            multi-binary      buffered-ip-ssl          success
cangjie-java            multi-binary      fastframed-framed-ip-ssl success
cangjie-java            multij-json       framed-ip                success
cangjie-java            multi-binary      fastframed-ip-ssl        success
cangjie-java            multij-json       framed-fastframed-ip     success
cangjie-java            multi             framed-ip-ssl            success
cangjie-java            multij-json       buffered-ip              success
cangjie-java            multij-json       fastframed-framed-ip     success
cangjie-java            multij-json       fastframed-ip            success
cangjie-java            multij            framed-ip                success
cangjie-java            multi             framed-fastframed-ip-ssl success
cangjie-java            multi             buffered-ip-ssl          success
cangjie-java            multij            framed-fastframed-ip     success
cangjie-java            binary            framed-ip-ssl            success
cangjie-java            multi             fastframed-framed-ip-ssl success
cangjie-java            multij            buffered-ip              success
cangjie-java            binary            fastframed-framed-ip-ssl success
cangjie-java            binary            framed-fastframed-ip-ssl success
cangjie-java            multi             fastframed-ip-ssl        success
cangjie-java            multij            fastframed-framed-ip     success
cangjie-java            binary            buffered-ip-ssl          success
cangjie-java            binary            fastframed-ip-ssl        success
cangjie-java            multij            fastframed-ip            success
cangjie-java            json              framed-ip-ssl            success
cangjie-java            json              framed-fastframed-ip-ssl success
cangjie-java            json              buffered-ip-ssl          success
cangjie-java            json              fastframed-framed-ip-ssl success
cangjie-java            json              fastframed-ip-ssl        success
cangjie-java            multic-compact    framed-ip-ssl            success
cangjie-java            multic-compact    buffered-ip-ssl          success
cangjie-java            multic-compact    framed-fastframed-ip-ssl success
cangjie-java            multic-compact    fastframed-framed-ip-ssl success
cangjie-java            multic-compact    fastframed-ip-ssl        success
cangjie-java            multij-json       framed-ip-ssl            success
cangjie-kotlin          multij-json       framed-ip                success
cangjie-java            multij-json       framed-fastframed-ip-ssl success
cangjie-kotlin          multij-json       fastframed-framed-ip     success
cangjie-java            multij-json       buffered-ip-ssl          success
cangjie-java            multij-json       fastframed-framed-ip-ssl success
cangjie-kotlin          multi-binary      framed-ip                success
cangjie-kotlin          multi-binary      fastframed-framed-ip     success
cangjie-java            multij-json       fastframed-ip-ssl        success
cangjie-kotlin          binary            fastframed-framed-ip     success
cangjie-kotlin          compact           framed-ip                success
cangjie-kotlin          compact           fastframed-framed-ip     success
cangjie-kotlin          json              framed-ip                success
cangjie-kotlin          binary            framed-ip                success
cangjie-java            multij            framed-ip-ssl            success
go-cangjie              binary            framed-ip                success
cangjie-kotlin          multic-compact    fastframed-framed-ip     success
cangjie-kotlin          json              fastframed-framed-ip     success
go-cangjie              binary            framed-fastframed-ip     success
cangjie-kotlin          multic-compact    framed-ip                success
cangjie-java            multij            framed-fastframed-ip-ssl success
go-cangjie              binary            buffered-ip              success
cangjie-java            multij            buffered-ip-ssl          success
go-cangjie              json              framed-ip                success
go-cangjie              json              framed-fastframed-ip     success
go-cangjie              json              buffered-ip              success
go-cangjie              compact           framed-ip                success
cangjie-java            multij            fastframed-framed-ip-ssl success
go-cangjie              compact           framed-fastframed-ip     success
go-cangjie              compact           buffered-ip              success
cangjie-java            multij            fastframed-ip-ssl        success
cangjie-rs              multi-binary      buffered-ip              success
cangjie-rs              multi-binary      buffered-ip              success
cangjie-rs              multi             buffered-ip              success
cangjie-rs              binary            buffered-ip              success
go-cangjie              binary            framed-ip-ssl            success
go-cangjie              binary            framed-fastframed-ip-ssl success
go-cangjie              binary            buffered-ip-ssl          success
go-cangjie              json              framed-ip-ssl            success
go-cangjie              json              framed-fastframed-ip-ssl success
go-cangjie              json              buffered-ip-ssl          success
go-cangjie              compact           framed-ip-ssl            success
go-cangjie              compact           framed-fastframed-ip-ssl success
go-cangjie              compact           buffered-ip-ssl          success
cangjie-rs              multi-binary      framed-ip                success
cangjie-rs              multi-binary      framed-ip                success
cangjie-rs              multi-binary      fastframed-framed-ip     success
cangjie-rs              multi-binary      fastframed-framed-ip     success
cangjie-rs              multi             framed-ip                success
cangjie-rs              binary            framed-ip                success
cangjie-rs              multi             fastframed-framed-ip     success
cangjie-rs              binary            fastframed-framed-ip     success
go-go                   header            framed-ip                success
go-go                   header            framed-ip-ssl            success
go-go                   header            buffered-ip              success
go-go                   header            buffered-ip-ssl          success
go-go                   header            http-ip                  success
go-go                   header            http-ip-ssl              success
go-go                   header            zlib-ip                  success
go-go                   header            zlib-ip-ssl              success
go-cangjie              binary            http-ip                  success
go-cangjie              binary            http-ip-ssl              success
go-go                   binary            framed-ip                success
go-cangjie              json              http-ip                  success
go-cangjie              json              http-ip-ssl              success
go-go                   binary            framed-ip-ssl            success
go-java                 binary            framed-ip                success
go-go                   binary            buffered-ip              success
go-go                   binary            buffered-ip-ssl          success
go-go                   binary            http-ip                  success
go-cangjie              compact           http-ip                  success
go-go                   binary            http-ip-ssl              success
go-go                   binary            zlib-ip                  success
go-java                 binary            framed-fastframed-ip     success
go-cangjie              compact           http-ip-ssl              success
go-go                   binary            zlib-ip-ssl              success
go-go                   json              framed-ip                success
go-java                 binary            buffered-ip              success
go-java                 binary            zlib-ip                  success
go-java                 json              framed-ip                success
go-java                 json              framed-fastframed-ip     success
go-java                 json              buffered-ip              success
go-java                 binary            zlib-ip-ssl              success
go-java                 json              zlib-ip                  success
go-go                   json              framed-ip-ssl            success
go-java                 compact           framed-fastframed-ip     success
go-java                 compact           framed-ip                success
go-java                 json              zlib-ip-ssl              success
go-go                   json              buffered-ip              success
go-go                   json              buffered-ip-ssl          success
go-java                 compact           buffered-ip              success
go-java                 compact           zlib-ip                  success
go-go                   json              http-ip                  success
go-go                   json              http-ip-ssl              success
go-java                 compact           zlib-ip-ssl              success
go-go                   json              zlib-ip                  success
go-go                   json              zlib-ip-ssl              success
java-cangjie            multij-json       framed-ip                success
go-go                   compact           framed-ip                success
java-cangjie            multij-json       framed-fastframed-ip     success
java-cangjie            multij-json       buffered-ip              success
java-cangjie            multij-json       fastframed-framed-ip     success
go-java                 binary            framed-ip-ssl            success
go-kotlin               binary            framed-ip                success
java-cangjie            multij-json       fastframed-ip            success
go-go                   compact           framed-ip-ssl            success
go-go                   compact           buffered-ip              success
go-kotlin               json              framed-ip                success
go-java                 binary            framed-fastframed-ip-ssl success
go-kotlin               compact           framed-ip                success
go-go                   compact           buffered-ip-ssl          success
go-java                 binary            buffered-ip-ssl          success
go-go                   compact           http-ip                  success
java-cangjie            multi-binary      framed-ip                success
go-java                 json              framed-ip-ssl            success
go-go                   compact           http-ip-ssl              success
java-cangjie            multi-binary      buffered-ip              success
go-java                 json              framed-fastframed-ip-ssl success
go-rs                   compact           buffered-ip              failure(1)
go-java                 json              buffered-ip-ssl          success
go-java                 compact           framed-ip-ssl            success
java-cangjie            multi-binary      fastframed-framed-ip     success
go-go                   compact           zlib-ip                  success
java-cangjie            multi-binary      framed-fastframed-ip     success
go-java                 compact           framed-fastframed-ip-ssl success
java-cangjie            multic            framed-ip                success
go-go                   compact           zlib-ip-ssl              success
go-rs                   binary            buffered-ip              success
java-cangjie            multic            framed-fastframed-ip     success
java-cangjie            multi-binary      fastframed-ip            success
go-java                 compact           buffered-ip-ssl          success
java-cangjie            multic            buffered-ip              success
java-cangjie            multic            fastframed-framed-ip     success
java-cangjie            multic            fastframed-ip            success
java-cangjie            multic-compact    buffered-ip              success
java-cangjie            multic-compact    framed-ip                success
java-cangjie            multic-compact    framed-fastframed-ip     success
java-cangjie            multic-compact    fastframed-framed-ip     success
java-cangjie            multij-json       framed-ip-ssl            success
java-cangjie            multic-compact    fastframed-ip            success
go-rs                   compact           framed-ip                failure(1)
java-cangjie            compact           framed-ip                success
java-cangjie            multij-json       framed-fastframed-ip-ssl success
java-cangjie            multij-json       buffered-ip-ssl          success
java-cangjie            multij-json       fastframed-framed-ip-ssl success
java-cangjie            compact           framed-fastframed-ip     success
java-cangjie            compact           fastframed-framed-ip     success
java-cangjie            compact           buffered-ip              success
java-cangjie            multi-binary      framed-ip                success
java-cangjie            multij-json       fastframed-ip-ssl        success
java-cangjie            compact           fastframed-ip            success
java-cangjie            multi-binary      framed-ip-ssl            success
java-cangjie            multi-binary      framed-fastframed-ip     success
java-cangjie            multi-binary      buffered-ip              success
java-cangjie            multi-binary      buffered-ip-ssl          success
go-rs                   binary            framed-ip                success
java-cangjie            multi             framed-ip                success
java-cangjie            multi-binary      fastframed-framed-ip     success
java-cangjie            multi-binary      fastframed-ip            success
java-cangjie            multi             framed-fastframed-ip     success
java-cangjie            multi-binary      fastframed-ip-ssl        success
java-cangjie            multi-binary      framed-fastframed-ip-ssl success
java-cangjie            multi             buffered-ip              success
java-cangjie            multi-binary      fastframed-framed-ip-ssl success
java-cangjie            multic            framed-ip-ssl            success
java-cangjie            multic            framed-fastframed-ip-ssl success
java-cangjie            multi             fastframed-framed-ip     success
java-cangjie            multi             fastframed-ip            success
java-cangjie            multic            fastframed-framed-ip-ssl success
java-cangjie            multic            buffered-ip-ssl          success
java-cangjie            binary            framed-ip                success
java-cangjie            multic            fastframed-ip-ssl        success
java-cangjie            binary            framed-fastframed-ip     success
java-cangjie            multic-compact    framed-fastframed-ip-ssl success
java-cangjie            multic-compact    framed-ip-ssl            success
java-cangjie            binary            buffered-ip              success
java-cangjie            binary            fastframed-framed-ip     success
java-cangjie            multic-compact    fastframed-ip-ssl        success
java-cangjie            multic-compact    buffered-ip-ssl          success
java-cangjie            multic-compact    fastframed-framed-ip-ssl success
java-cangjie            binary            fastframed-ip            success
java-cangjie            compact           framed-ip-ssl            success
java-cangjie            json              framed-ip                success
java-cangjie            json              framed-fastframed-ip     success
java-cangjie            json              buffered-ip              success
java-cangjie            compact           framed-fastframed-ip-ssl success
java-cangjie            compact           buffered-ip-ssl          success
java-cangjie            compact           fastframed-framed-ip-ssl success
java-cangjie            compact           fastframed-ip-ssl        success
java-cangjie            json              fastframed-framed-ip     success
java-cangjie            multi-binary      framed-ip-ssl            success
java-cangjie            multi-binary      fastframed-ip-ssl        success
java-cangjie            multi-binary      fastframed-framed-ip-ssl success
java-cangjie            multic-compact    framed-ip                success
java-cangjie            multi-binary      buffered-ip-ssl          success
java-cangjie            json              fastframed-ip            success
java-cangjie            multi-binary      framed-fastframed-ip-ssl success
java-cangjie            multic-compact    framed-fastframed-ip     success
java-cangjie            multic-compact    buffered-ip              success
java-cangjie            multic-compact    fastframed-framed-ip     success
java-cangjie            multi             buffered-ip-ssl          success
java-cangjie            multic-compact    fastframed-ip            success
java-cangjie            multij-json       framed-ip                success
java-cangjie            multi             fastframed-framed-ip-ssl success
java-cangjie            multi             framed-ip-ssl            success
java-cangjie            multij-json       framed-fastframed-ip     success
java-cangjie            multi             framed-fastframed-ip-ssl success
java-cangjie            multij-json       buffered-ip              success
java-cangjie            multij-json       fastframed-framed-ip     success
java-cangjie            multij-json       fastframed-ip            success
java-cangjie            multi             fastframed-ip-ssl        success
java-cangjie            binary            framed-ip-ssl            success
java-cangjie            multij            framed-ip                success
java-cangjie            binary            fastframed-ip-ssl        success
java-cangjie            multij            framed-fastframed-ip     success
java-cangjie            multij            buffered-ip              success
java-cangjie            multij            fastframed-framed-ip     success
java-cangjie            multij            fastframed-ip            success
java-cangjie            binary            framed-fastframed-ip-ssl success
java-cangjie            json              framed-fastframed-ip-ssl success
java-cangjie            binary            buffered-ip-ssl          success
java-cangjie            json              buffered-ip-ssl          success
java-cangjie            binary            fastframed-framed-ip-ssl success
java-cangjie            json              framed-ip-ssl            success
java-cangjie            json              fastframed-framed-ip-ssl success
java-cangjie            json              fastframed-ip-ssl        success
java-cangjie            multic-compact    fastframed-ip-ssl        success
java-cangjie            multic-compact    framed-ip-ssl            success
java-cangjie            multic-compact    framed-fastframed-ip-ssl success
java-cangjie            multic-compact    buffered-ip-ssl          success
java-cangjie            multic-compact    fastframed-framed-ip-ssl success
java-cangjie            multij-json       framed-ip-ssl            success
java-cangjie            multij-json       framed-fastframed-ip-ssl success
java-cangjie            multij-json       fastframed-framed-ip-ssl success
java-cangjie            multij-json       buffered-ip-ssl          success
java-cangjie            multij-json       fastframed-ip-ssl        success
java-cangjie            multij            framed-ip-ssl            success
java-cangjie            multij            framed-fastframed-ip-ssl success
java-cangjie            multij            buffered-ip-ssl          success
java-cangjie            multij            fastframed-ip-ssl        success
java-cangjie            multij            fastframed-framed-ip-ssl success
java-go                 multij-json       framed-ip                success
java-go                 multij-json       buffered-ip              success
java-go                 multij-json       zlib-ip                  success
java-go                 multij-json       fastframed-framed-ip     success
java-go                 multi-binary      zlib-ip                  success
java-go                 multij-json       buffered-ip-ssl          success
java-go                 multij-json       framed-ip-ssl            success
java-go                 multi-binary      framed-ip                success
java-go                 multij-json       zlib-ip-ssl              success
java-go                 multi-binary      buffered-ip              success
java-go                 multi-binary      buffered-ip-ssl          success
java-go                 multij-json       fastframed-framed-ip-ssl success
java-go                 multi-binary      framed-ip-ssl            success
java-go                 multi-binary      fastframed-framed-ip     success
java-go                 multi-binary      zlib-ip-ssl              success
java-go                 compact           framed-ip                success
java-go                 compact           zlib-ip                  success
java-go                 multi-binary      fastframed-framed-ip-ssl success
java-go                 compact           framed-ip-ssl            success
java-go                 compact           buffered-ip              success
java-go                 compact           zlib-ip-ssl              success
java-go                 compact           fastframed-framed-ip     success
java-go                 binary            framed-ip                success
java-java               multij-json       framed-ip                success
java-go                 compact           buffered-ip-ssl          success
java-java               multij-json       framed-fastframed-ip     success
java-go                 compact           fastframed-framed-ip-ssl success
java-go                 binary            zlib-ip                  success
java-go                 binary            framed-ip-ssl            success
java-java               multij-json       zlib-ip                  success
java-go                 binary            buffered-ip              success
java-go                 binary            fastframed-framed-ip     success
java-java               multij-json       buffered-ip              success
java-go                 binary            zlib-ip-ssl              success
java-java               multij-json       fastframed-framed-ip     success
java-go                 binary            buffered-ip-ssl          success
java-java               multij-json       fastframed-ip            success
java-java               multi-binary      framed-ip                success
java-java               multi-binary      framed-fastframed-ip     success
java-java               multi-binary      zlib-ip                  success
java-java               multi-binary      buffered-ip              success
java-go                 binary            fastframed-framed-ip-ssl success
java-go                 json              framed-ip                success
java-go                 json              zlib-ip                  success
java-java               multi-binary      fastframed-framed-ip     success
java-java               multij-json       framed-ip-ssl            success
java-go                 json              buffered-ip              success
java-java               multi-binary      fastframed-ip            success
java-go                 json              fastframed-framed-ip     success
java-go                 json              framed-ip-ssl            success
java-go                 multic-compact    framed-ip                success
java-java               multic            framed-ip                success
java-go                 json              zlib-ip-ssl              success
java-go                 json              buffered-ip-ssl          success
java-java               multij-json       framed-fastframed-ip-ssl success
java-go                 multic-compact    zlib-ip                  success
java-go                 json              fastframed-framed-ip-ssl success
java-go                 multic-compact    buffered-ip              success
java-java               multij-json       zlib-ip-ssl              success
java-go                 multic-compact    framed-ip-ssl            success
java-java               multic            framed-fastframed-ip     success
java-go                 multic-compact    fastframed-framed-ip     success
java-java               multic            zlib-ip                  success
java-go                 multic-compact    zlib-ip-ssl              success
java-java               multij-json       buffered-ip-ssl          success
java-java               multic            buffered-ip              success
java-go                 multic-compact    buffered-ip-ssl          success
java-java               multij-json       fastframed-framed-ip-ssl success
java-go                 multic-compact    fastframed-framed-ip-ssl success
java-java               multij-json       fastframed-ip-ssl        success
java-java               multi-binary      framed-ip-ssl            success
java-java               multi-binary      framed-fastframed-ip-ssl success
java-java               multi-binary      zlib-ip-ssl              success
java-java               multic            fastframed-ip            success
java-java               multic-compact    framed-fastframed-ip     success
java-java               multi-binary      buffered-ip-ssl          success
java-java               multic            fastframed-framed-ip     success
java-java               multic-compact    framed-ip                success
java-java               multic-compact    fastframed-framed-ip     success
java-java               multi-binary      fastframed-framed-ip-ssl success
java-java               compact           framed-ip                success
java-java               multic-compact    zlib-ip                  success
java-java               multic-compact    buffered-ip              success
java-java               multi-binary      fastframed-ip-ssl        success
java-java               multic-compact    fastframed-ip            success
java-java               compact           framed-fastframed-ip     success
java-java               multic            framed-ip-ssl            success
java-java               compact           buffered-ip              success
java-java               multi-binary      framed-fastframed-ip     success
java-java               multic            framed-fastframed-ip-ssl success
java-java               multi-binary      framed-ip                success
java-java               compact           zlib-ip                  success
java-java               compact           fastframed-framed-ip     success
java-java               compact           fastframed-ip            success
java-java               multic            buffered-ip-ssl          success
java-java               multic            zlib-ip-ssl              success
java-java               multi-binary      fastframed-framed-ip     success
java-java               multi-binary      zlib-ip                  success
java-java               multi-binary      fastframed-ip            success
java-java               multic-compact    buffered-ip-ssl          success
java-java               multic            fastframed-ip-ssl        success
java-java               multic-compact    framed-fastframed-ip-ssl success
java-java               multi             framed-ip                success
java-java               compact           framed-ip-ssl            success
java-java               multic-compact    zlib-ip-ssl              success
java-java               compact           framed-fastframed-ip-ssl success
java-java               multi-binary      buffered-ip              success
java-java               multic-compact    fastframed-ip-ssl        success
java-java               multi             framed-fastframed-ip     success
java-java               multic            fastframed-framed-ip-ssl success
java-java               multi             zlib-ip                  success
java-java               compact           zlib-ip-ssl              success
java-java               multic-compact    framed-ip-ssl            success
java-java               multi             fastframed-framed-ip     success
java-java               multi             buffered-ip              success
java-java               binary            framed-ip                success
java-java               binary            framed-fastframed-ip     success
java-java               compact           buffered-ip-ssl          success
java-java               multic-compact    fastframed-framed-ip-ssl success
java-java               binary            zlib-ip                  success
java-java               multi-binary      buffered-ip-ssl          success
java-java               multi             fastframed-ip            success
java-java               binary            buffered-ip              success
java-java               binary            fastframed-framed-ip     success
java-java               multi-binary      framed-fastframed-ip-ssl success
java-java               binary            fastframed-ip            success
java-java               multi-binary      framed-ip-ssl            success
java-java               compact           fastframed-framed-ip-ssl success
java-java               multi-binary      zlib-ip-ssl              success
java-java               multi-binary      fastframed-framed-ip-ssl success
java-java               json              framed-ip                success
java-java               multi             framed-fastframed-ip-ssl success
java-java               compact           fastframed-ip-ssl        success
java-java               multi             framed-ip-ssl            success
java-java               json              framed-fastframed-ip     success
java-java               multi-binary      fastframed-ip-ssl        success
java-java               json              zlib-ip                  success
java-java               multi             zlib-ip-ssl              success
java-java               json              fastframed-framed-ip     success
java-java               multi             fastframed-framed-ip-ssl success
java-java               json              buffered-ip              success
java-java               json              fastframed-ip            success
java-java               multic-compact    framed-fastframed-ip     success
java-java               multic-compact    framed-ip                success
java-java               multic-compact    zlib-ip                  success
java-java               multi             buffered-ip-ssl          success
java-java               multi             fastframed-ip-ssl        success
java-java               binary            framed-ip-ssl            success
java-java               multic-compact    fastframed-framed-ip     success
java-java               multic-compact    buffered-ip              success
java-java               binary            buffered-ip-ssl          success
java-java               multic-compact    fastframed-ip            success
java-java               binary            framed-fastframed-ip-ssl success
java-java               multij-json       framed-ip                success
java-java               binary            zlib-ip-ssl              success
java-java               binary            fastframed-framed-ip-ssl success
java-java               binary            fastframed-ip-ssl        success
java-java               multij-json       framed-fastframed-ip     success
java-java               multij-json       buffered-ip              success
java-java               json              framed-ip-ssl            success
java-java               multij-json       zlib-ip                  success
java-java               multij-json       fastframed-framed-ip     success
java-java               multij-json       fastframed-ip            success
java-java               json              framed-fastframed-ip-ssl success
java-java               multij            framed-fastframed-ip     success
java-java               multic-compact    framed-ip-ssl            success
java-java               json              fastframed-framed-ip-ssl success
java-java               multij            buffered-ip              success
java-java               multij            zlib-ip                  success
java-java               multij            framed-ip                success
java-java               multij            fastframed-framed-ip     success
java-java               json              fastframed-ip-ssl        success
java-java               json              buffered-ip-ssl          success
java-java               multij            fastframed-ip            success
java-java               json              zlib-ip-ssl              success
java-java               multic-compact    zlib-ip-ssl              success
java-java               multic-compact    framed-fastframed-ip-ssl success
java-java               multij-json       framed-ip-ssl            success
java-java               multic-compact    buffered-ip-ssl          success
java-java               multij-json       framed-fastframed-ip-ssl success
java-java               multij-json       buffered-ip-ssl          success
java-java               multij-json       fastframed-framed-ip-ssl success
java-kotlin             multi-binary      framed-ip                success
java-java               multij-json       zlib-ip-ssl              success
java-kotlin             multij-json       framed-ip                success
java-kotlin             multij-json       fastframed-framed-ip     success
java-kotlin             multi-binary      fastframed-framed-ip     success
java-java               multic-compact    fastframed-framed-ip-ssl success
java-java               multij-json       fastframed-ip-ssl        success
java-kotlin             json              framed-ip                success
java-java               multij            framed-fastframed-ip-ssl success
java-kotlin             compact           framed-ip                success
java-kotlin             binary            fastframed-framed-ip     success
java-kotlin             multic-compact    framed-ip                success
java-kotlin             binary            framed-ip                success
java-kotlin             compact           fastframed-framed-ip     success
java-kotlin             json              fastframed-framed-ip     success
java-java               multic-compact    fastframed-ip-ssl        success
java-kotlin             multic-compact    fastframed-framed-ip     success
java-java               multij            fastframed-framed-ip-ssl success
java-java               multij            zlib-ip-ssl              success
java-java               multij            framed-ip-ssl            success
java-java               multij            fastframed-ip-ssl        success
java-rs                 multi-binary      buffered-ip              success
java-rs                 multic            buffered-ip              failure(1)
java-java               multij            buffered-ip-ssl          success
java-rs                 multic-compact    buffered-ip              failure(1)
kotlin-cangjie          binary            framed-fastframed-ip     success
kotlin-cangjie          json              framed-ip                success
kotlin-cangjie          compact           framed-ip                success
kotlin-cangjie          json              framed-fastframed-ip     success
java-rs                 multi-binary      buffered-ip              success
kotlin-cangjie          binary            framed-ip                success
java-rs                 multic            framed-ip                failure(1)
java-rs                 multic            fastframed-framed-ip     failure(1)
java-rs                 compact           buffered-ip              failure(1)
java-rs                 multi             buffered-ip              success
kotlin-cangjie          compact           framed-fastframed-ip     success
kotlin-go               binary            framed-ip                success
java-rs                 binary            buffered-ip              success
kotlin-go               json              framed-ip                success
kotlin-go               compact           framed-ip                success
java-rs                 multic-compact    framed-ip                failure(1)
java-rs                 multic-compact    buffered-ip              failure(1)
rs-cangjie              multi-binary      framed-ip                success
rs-cangjie              multi-binary      framed-fastframed-ip     success
rs-cangjie              multi-binary      buffered-ip              success
java-rs                 multi-binary      framed-ip                success
rs-cangjie              multi-binary      framed-ip                success
kotlin-java             binary            framed-ip                success
rs-cangjie              multi             framed-fastframed-ip     success
rs-cangjie              multi-binary      framed-fastframed-ip     success
rs-cangjie              multi-binary      buffered-ip              success
java-rs                 multic-compact    fastframed-framed-ip     failure(1)
rs-cangjie              multi             framed-ip                success
rs-cangjie              multi             buffered-ip              success
rs-cangjie              binary            framed-ip                success
rs-cangjie              binary            buffered-ip              success
java-rs                 multi-binary      fastframed-framed-ip     success
rs-cangjie              binary            framed-fastframed-ip     success
java-rs                 compact           fastframed-framed-ip     failure(1)
java-rs                 compact           framed-ip                failure(1)
kotlin-java             binary            framed-fastframed-ip     success
rs-java                 multi-binary      framed-ip                success
rs-java                 multi-binary      framed-fastframed-ip     success
rs-java                 multi-binary      buffered-ip              success
kotlin-java             json              framed-ip                success
kotlin-java             compact           framed-ip                success
kotlin-java             json              framed-fastframed-ip     success
kotlin-java             compact           framed-fastframed-ip     success
java-rs                 multic-compact    fastframed-framed-ip     failure(1)
java-rs                 multic-compact    framed-ip                failure(1)
java-rs                 multi-binary      framed-ip                success
java-rs                 multi             framed-ip                success
java-rs                 multi-binary      fastframed-framed-ip     success
rs-java                 multi-binary      framed-ip                success
rs-java                 multi-binary      framed-fastframed-ip     success
java-rs                 binary            framed-ip                success
rs-java                 multi-binary      buffered-ip              success
java-rs                 multi             fastframed-framed-ip     success
java-rs                 binary            fastframed-framed-ip     success
kotlin-kotlin           json              framed-ip                success
kotlin-kotlin           compact           framed-ip                success
rs-java                 multi             framed-ip                success
kotlin-kotlin           binary            framed-ip                success
rs-go                   compact           framed-ip                failure(1)
rs-go                   compact           buffered-ip              failure(1)
rs-java                 multi             framed-fastframed-ip     success
rs-go                   multic-compact    framed-ip                failure(1)
rs-go                   multic-compact    buffered-ip              failure(1)
rs-java                 multi             buffered-ip              success
rs-java                 binary            framed-ip                success
rs-java                 binary            framed-fastframed-ip     success
rs-java                 binary            buffered-ip              success
kotlin-rs               binary            framed-ip                success
rs-kotlin               binary            framed-ip                success
rs-kotlin               multic-compact    framed-ip                success
rs-kotlin               multi-binary      framed-ip                success
rs-kotlin               compact           framed-ip                success
rs-java                 multic            framed-ip                failure(1)
rs-java                 multic            framed-fastframed-ip     failure(1)
rs-java                 multic            buffered-ip              failure(1)
rs-java                 multic-compact    framed-ip                failure(1)
rs-java                 multic-compact    framed-fastframed-ip     failure(1)
rs-java                 compact           framed-fastframed-ip     failure(1)
rs-java                 multic-compact    buffered-ip              failure(1)
rs-java                 compact           framed-ip                failure(1)
rs-java                 compact           buffered-ip              failure(1)
rs-go                   multi-binary      framed-ip                success
rs-rs                   multi-binary      framed-domain            success
rs-rs                   multi-binary      buffered-ip              success
rs-rs                   multi-binary      buffered-domain          success
rs-go                   multi-binary      buffered-ip              success
rs-rs                   multic            framed-domain            success
rs-rs                   multic            buffered-ip              success
rs-go                   binary            framed-ip                success
rs-go                   binary            buffered-ip              success
rs-rs                   multic            buffered-domain          success
rs-java                 multic-compact    framed-fastframed-ip     failure(1)
rs-java                 multic-compact    framed-ip                failure(1)
rs-java                 multic-compact    buffered-ip              failure(1)
rs-rs                   multic-compact    framed-domain            success
rs-rs                   multic-compact    buffered-ip              success
rs-rs                   multic-compact    buffered-domain          success
rs-rs                   compact           framed-domain            success
rs-rs                   compact           buffered-ip              success
rs-rs                   compact           buffered-domain          success
rs-rs                   multi-binary      buffered-ip              success
rs-rs                   multi-binary      framed-domain            success
rs-rs                   multi-binary      buffered-domain          success
rs-rs                   multi             framed-domain            success
rs-rs                   multi             buffered-ip              success
rs-rs                   multi             buffered-domain          success
rs-rs                   binary            framed-domain            success
rs-rs                   binary            buffered-ip              success
rs-rs                   binary            buffered-domain          success
rs-rs                   multic-compact    framed-domain            success
rs-rs                   multic-compact    buffered-ip              success
rs-rs                   multic-compact    buffered-domain          success
rs-rs                   multi-binary      framed-ip                success
rs-rs                   multic            framed-ip                success
rs-rs                   multic-compact    framed-ip                success
rs-rs                   compact           framed-ip                success
kotlin-rs               compact           framed-ip                failure(1)
rs-rs                   multi-binary      framed-ip                success
rs-rs                   multi             framed-ip                success
rs-rs                   binary            framed-ip                success
rs-rs                   multic-compact    framed-ip                success
===============================================================================
*** Following 31 failures were unexpected ***:
If it is introduced by you, please fix it before submitting the code.
===============================================================================
server-client:          protocol:         transport:               result:
go-rs                   compact           buffered-ip              failure(1)
go-rs                   compact           framed-ip                failure(1)
java-rs                 multic            buffered-ip              failure(1)
java-rs                 multic-compact    buffered-ip              failure(1)
java-rs                 multic            framed-ip                failure(1)
java-rs                 multic            fastframed-framed-ip     failure(1)
java-rs                 compact           buffered-ip              failure(1)
java-rs                 multic-compact    framed-ip                failure(1)
java-rs                 multic-compact    buffered-ip              failure(1)
java-rs                 multic-compact    fastframed-framed-ip     failure(1)
java-rs                 compact           fastframed-framed-ip     failure(1)
java-rs                 compact           framed-ip                failure(1)
java-rs                 multic-compact    fastframed-framed-ip     failure(1)
java-rs                 multic-compact    framed-ip                failure(1)
rs-go                   compact           framed-ip                failure(1)
rs-go                   compact           buffered-ip              failure(1)
rs-go                   multic-compact    framed-ip                failure(1)
rs-go                   multic-compact    buffered-ip              failure(1)
rs-java                 multic            framed-ip                failure(1)
rs-java                 multic            framed-fastframed-ip     failure(1)
rs-java                 multic            buffered-ip              failure(1)
rs-java                 multic-compact    framed-ip                failure(1)
rs-java                 multic-compact    framed-fastframed-ip     failure(1)
rs-java                 compact           framed-fastframed-ip     failure(1)
rs-java                 multic-compact    buffered-ip              failure(1)
rs-java                 compact           framed-ip                failure(1)
rs-java                 compact           buffered-ip              failure(1)
rs-java                 multic-compact    framed-fastframed-ip     failure(1)
rs-java                 multic-compact    framed-ip                failure(1)
rs-java                 multic-compact    buffered-ip              failure(1)
kotlin-rs               compact           framed-ip                failure(1)
===============================================================================
```

### Benchmarks

The thrift4cj project provides end-to-end performance tests for comparing the Cangjie and Java Thrift implementations. The tests are based on the modified cross tests runner that exercises the full RPC pipeline — client request, network transport, server processing, serialization/deserialization, and response — for Binary, Compact, and JSON protocols.

End-to-end performance tests can be executed via `make cross-perf` from the root of the repository.

For detailed information about benchmark results, see:

- [Benchmarks README](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/master/benchmark/README.md)

### Tutorial

The thrift4cj includes a comprehensive tutorial demonstrating how to build Thrift services in Cangjie. The tutorial implements a complete Calculator service with both client and server components.

#### Tutorial Components

- [tutorial/cangjie/](https://gitcode.com/Cangjie-TPC/thrift4cj/tree/master/tutorial/cangjie/) - Complete Cangjie implementation
- [tutorial/tutorial.thrift](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/master/tutorial/tutorial.thrift) - Thrift IDL definition  
- [tutorial/shared.thrift](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/master/tutorial/shared.thrift) - Shared service definitions

#### Demonstrated Features

The tutorial showcases:

- Service Implementation: Calculator service with mathematical operations (add, subtract, multiply, divide)
- Multiple Transport Types: Socket and HTTP transport protocols
- Protocol Support: Binary and Compact protocols
- SSL/TLS Security: Secure connections with certificate-based authentication
- Exception Handling: Custom exception types for error scenarios
- Client/Server Architecture: Complete implementations for both sides
- Cross-Language Compatibility: Standard Thrift service definition compatible with other languages

#### Running the Tutorial

The tutorial can be run in multiple modes:

```bash
# Socket-based server/client
cjpm run --run-args="--type server --host 127.0.0.1 --port 9090"
cjpm run --run-args="--type client --host 127.0.0.1 --port 9090"

# HTTP-based server/client  
cjpm run --run-args="--type http-server --host 127.0.0.1 --port 9090"
cjpm run --run-args="--type http-client --host 127.0.0.1 --port 9090"

# Secure connections
cjpm run --run-args="--type server --host 127.0.0.1 --port 9090 --secure"
cjpm run --run-args="--type client --host 127.0.0.1 --port 9090 --secure"
```

The tutorial provides practical examples of how to structure Thrift services in Cangjie and demonstrates best practices for building robust, cross-language compatible services.
