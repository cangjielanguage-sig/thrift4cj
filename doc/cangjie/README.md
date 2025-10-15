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
  - File
- Server Implementations:
  - Simple server architecture
  - Threaded server architecture
- SSL/TLS Security
- Performance Benchmarks:
  - Comprehensive benchmarking suite
  - Protocol performance comparison
  - Transport performance comparison
  - Java vs Cangjie implementation comparison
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

Version 1.0.0 of the thrift4cj library was built and tested with:

- Cangjie standard library 1.0.1
- Cangjie STDX library version 1.0.1.1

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
├── benchmark/                     # Serialization Benchmarks
│   ├── cangjie/                   # - Cangjie
│   └── java/                      # - Java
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
- [lib/cangjie/src/](https://gitcode.com/Cangjie-TPC/thrift4cj/tree/master/lib/cangjie/src/) - 930 test files covering protocols, transports, servers, and data types, test coverage is 92.4%

#### Generation Tests  

Generation tests for the Thrift IDL compiler ensuring code generation works correctly:
- [test/cangjie/gen_test/](https://gitcode.com/Cangjie-TPC/thrift4cj/tree/master/test/cangjie/gen_test/) - Tests compiler functionality on all .thrift file types including constants, enums, exceptions, structs, services, and typedefs

#### Cross-Language Tests

Comprehensive cross-language compatibility testing:
- [test/cangjie/src/](https://gitcode.com/Cangjie-TPC/thrift4cj/tree/master/test/cangjie/src/) - 462 integration tests verifying Cangjie protocol implementation compatibility with Java, Go, Kotlin, and Rust protocol implementations

The testing suite ensures reliable cross-language communication and validates that the Cangjie implementation maintains full compatibility with the Apache Thrift specification.

### Benchmarks

The thrift4cj project is designed with performance in mind. It provides comprehensive benchmark suites for measuring and comparing serialization performance across different protocols and implementations.

The project includes two benchmark implementations:

- [benchmark/cangjie/](https://gitcode.com/Cangjie-TPC/thrift4cj/tree/master/benchmark/cangjie/) - Cangjie benchmark suite for measuring protocol performance
- [benchmark/java/](https://gitcode.com/Cangjie-TPC/thrift4cj/tree/master/benchmark/java/) - Java benchmark suite for performance comparison

Both Cangjie and Java benchmarks includes tests for

- Performance testing of binary serialization
- Performance testing of compact binary serialization  
- Performance testing of JSON serialization

The benchmarks can be executed using either `cjpm run` for simple execution time measurements or `cjpm bench` for detailed statistical analysis including median latency, confidence intervals, and coefficient of variation.

For detailed information about running benchmarks and interpreting results, see:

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
