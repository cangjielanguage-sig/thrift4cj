# thrift4cj: Architecture Overview

## Introduction

thrift4cj is an extension of Apache Thrift with Cangjie language support. The project provides a complete RPC framework implementation with support for multiple serialization protocols, transport layers, and code generation.

The Cangjie support is implemented natively within the Apache Thrift architecture, following all established conventions and patterns used by other language implementations. The compiler integration and library structure are designed to be fully compatible with Apache Thrift's standards, making the implementation ready for potential integration into the Apache Thrift mainline repository.

## High-Level Architecture

The thrift4cj consists of two major components: a Thrift Compiler (written in C++) that generates Cangjie code from IDL definitions, and a RPC Library (implemented in Cangjie) that provides runtime support for serialization, transport, and service execution. The library is organized into three layers:

- Protocol Layer handles data serialization formats (Binary, Compact, JSON)
- Transport Layer manages data transmission mechanisms (Socket, HTTP, SSL, Memory, Framed)
- Service Layer implements client-server communication patterns.

This layered design allows flexible composition of protocols and transports, enabling developers to optimize for different deployment scenarios—from high-performance binary protocols over TCP sockets to human-readable JSON over HTTP for web integration or simple serialization to file or memory.

```
┌─────────────────────────────────────────────────────────┐
│                    thrift4cj Architecture               │
├─────────────────────────────────────────────────────────┤
│  Compiler (C++)     │  RPC Library (Cangjie)            │
│  ┌───────────────┐  │  ┌─────────────────────────────┐  │
│  │ IDL Parser    │  │  │  Protocol Layer             │  │
│  │ Code Generator│  │  │  ┌──────┬───────┬────┬───┐  │  │
│  │ Validator     │  │  │  │Binary│Compact│JSON│...│  │  │
│  └───────────────┘  │  │  └──────┴───────┴────┴───┘  │  │
│                     │  ├─────────────────────────────┤  │
│                     │  │  Transport Layer            │  │
│                     │  │  ┌──────┬────┬────┬──────┐  │  │
│                     │  │  │Socket│HTTP│File│Memory│  │  │
│                     │  │  └──────┴────┴────┴──────┘  │  │
│                     │  ├─────────────────────────────┤  │
│                     │  │  Service Layer              │  │
│                     │  │  ┌──────┬──────┬─────────┐  │  │
│                     │  │  │Client│Server│Processor│  │  │
│                     │  │  └──────┴──────┴─────────┘  │  │
│                     │  └─────────────────────────────┘  │
└─────────────────────────────────────────────────────────┘
```

## Thrift Compiler

The Thrift compiler is a code generation tool that transforms Thrift IDL (Interface Definition Language) files into native Cangjie source code. It automates the creation of data structures, serialization/deserialization logic, and RPC client/server stubs, eliminating the need for manual implementation and ensuring consistency across different language implementations.

### Compiler Architecture

The compiler is written in C++17 and consists of the following components:

```
compiler/cpp/
├── src/thrift/
│   ├── main.cc                     # Main entry point
│   ├── parse/                      # IDL Parser
│   └── generate/                   # Code generators
│       ├── t_cangjie_generator.cc  # Cangjie generator
│       ├── ...
│       └── cangjie/                # Cangjie generator implementation
│           ├── t_cangjie_generator_consts.cc   # Constants
│           ├── t_cangjie_generator_enum.cc     # Enums
│           ├── t_cangjie_generator_service.cc  # Services
│           ├── t_cangjie_generator_struct.cc   # Structures and exceptions
│           ├── t_cangjie_generator_union.cc    # Unions
│           ├── ...
│           └── inja_templates/    # Inja template files
│               ├── cjpm_toml_template.inja                # Template for cjpm.toml file (Cangjis project file)
│               ├── constants_template.cj.inja             # Template for constants
│               ├── enum_template.cj.inja                  # Template for enums
│               ├── service_template.cj.inja               # Template for services
│               ├── service_args_results_template.cj.inja  # Template for service arguments
│               ├── struct_or_exception_template.cj.inja   # Template for structures and exceptions
│               ├── typedef_template.cj.inja               # Template for type definitions
│               └── union_template.cj.inja                 # Template for unions
```

### Compilation Process

1. IDL Parsing - Thrift IDL file is parsed into AST (Abstract Syntax Tree)
2. Validation - Schema correctness and dependency checking
3. Code Generation - Creating Cangjie code for the following IDL primitives:
   - Data structures (structs)
   - Enumerations (enums)
   - Unions (unions)
   - Services (services)
   - Constants (constants)
   - Exceptions (exceptions)


## RPC Library

The RPC library (`lib/cangjie`) is the runtime component that provides all functionality needed for Thrift-based communication in Cangjie applications. Implemented entirely in Cangjie, the library consists of 101 source files totaling approximately 20,000 lines of code with 930+ unit tests providing 92.4% code coverage.

The library is designed as a standalone package that can be included in any Cangjie project via cjpm dependency management. Generated code from the Thrift compiler imports and uses the library's types and interfaces to implement serialization, deserialization, and RPC communication.

### Library Structure

The library is organized around core abstractions that follow Thrift's standard architecture:

```
lib/cangjie/src/
├── Protocol Layer
│   ├── t_protocol.cj                  # Protocol base interface
│   ├── t_binary_protocol.cj           # Binary protocol implementation
│   ├── t_compact_protocol.cj          # Compact protocol implementation
│   ├── t_json_protocol.cj             # JSON protocol implementation
│   ├── t_multiplexed_protocol.cj      # Multiplexed protocol wrapper
│   └── t_protocol_util.cj             # Protocol utilities (skip, copy)
│
├── Transport Layer
│   ├── t_transport.cj                 # Transport base interface
│   ├── t_socket.cj                    # TCP socket transport
│   ├── t_server_socket.cj             # Server-side socket
│   ├── t_ssl_socket_transport.cj      # SSL/TLS transport
│   ├── t_ssl_server_socket.cj         # SSL/TLS server socket
│   ├── t_http_client_transport.cj     # HTTP client transport
│   ├── t_http_server_handler.cj       # HTTP server handler
│   ├── t_memory_buffer_transport.cj   # In-memory buffer
│   ├── t_file_transport.cj            # File-based transport
│   ├── t_framed_transport.cj          # Framed message wrapper
│   ├── t_fast_framed_transport.cj     # Optimized framed transport
│   └── t_paged_byte_array_transport.cj # Page-based in-memory transport
│
├── Service Layer
│   ├── t_processor.cj                 # Processor base interface
│   ├── t_base_processor.cj            # Base processor implementation
│   ├── t_multiplexed_processor.cj     # Multiplexed processor
│   ├── t_service_client.cj            # Client base class
│   ├── t_server.cj                    # Server interface
│   └── t_simple_server.cj             # Simple single-threaded server
│
├── Type System
│   ├── t_type.cj                      # Thrift type enumeration
│   ├── t_field.cj                     # Field metadata
│   ├── t_serializable.cj              # Serializable interface
│   ├── t_struct.cj                    # Struct base class
│   ├── t_union.cj                     # Union base class
│   ├── t_enum.cj                      # Enum base interface
│   ├── t_list.cj                      # List wrapper
│   ├── t_set.cj                       # Set wrapper
│   └── t_map.cj                       # Map wrapper
│
├── Exception Handling
│   ├── t_exception.cj                 # Thrift exception base
│   ├── t_application_exception.cj     # Application-level exceptions
│   ├── t_protocol_exception.cj        # Protocol errors
│   └── t_transport_exception.cj       # Transport errors
│
└── Utilities
    ├── data.cj                        # Binary data handling
    ├── uuid.cj                        # UUID support
    ├── t_base64_utils.cj              # Base64 encoding/decoding
    ├── int_utils.cj                   # Integer utilities
    └── t_configuration.cj             # Configuration management
```

### Library Layers

The RPC library (`lib/cangjie`) is the runtime component that provides all functionality needed for Thrift-based communication in Cangjie applications. The library implemented entirely in Cangjie and is organized into three main layers:

- Protocol Layer - handles data serialization formats (Binary, Compact, JSON, Multiplexed)
- Transport Layer - manages data transmission mechanisms (Socket, HTTP, SSL, Memory, Framed, File)
- Service Layer - implements client-server communication patterns (Client, Server, Processor)

### Serialization Protocols

### 1. Binary Protocol (`TBinaryProtocol`)

**Description**: Binary protocol for efficient network data transmission.

**Features**:
- Compact data representation
- Message versioning support
- Strict and non-strict read/write modes

### 2. Compact Protocol (`TCompactProtocol`)

**Description**: Optimized binary protocol with additional compression.

**Features**:
- ZigZag encoding for integers
- Variable length for strings and binary data
- Special types for boolean values

### 3. JSON Protocol (`TJSONProtocol`)

**Description**: Text-based protocol using JSON.

**Features**:
- Human-readable format
- Base64 support for binary data
- Web technology compatibility

### 4. Multiplexed Protocol (`TMultiplexedProtocol`)

**Description**: Protocol for multiplexing multiple services.

**Features**:
- Support for multiple services on one connection
- Method name prefixes
- Efficient resource utilization

## Transport Layers

### 1. Socket Transport (`TSocket`)

**Description**: Network transport based on TCP sockets.

**Features**:
- Timeout support
- Buffered input/output
- Automatic connection management

### 2. HTTP Transport (`THttpClientTransport`, `THttpServerHandler`)

**Description**: HTTP transport for web integration.

**Features**:
- HTTP POST request support
- Configurable headers
- Web server integration

### 3. SSL Transport (`TSSLSocketTransport`)

**Description**: Secure transport with SSL/TLS support.

**Features**:
- Data encryption
- Certificate authentication
- Various SSL configuration support

### 4. Memory Transport (`TMemoryBufferTransport`)

**Description**: In-memory transport for testing and buffering.

**Features**:
- Fast in-memory operation
- Read/write support
- Ideal for testing

### 5. Framed Transport (`TFramedTransport`)

**Description**: Transport with message framing.

**Features**:
- Message separation by frames
- Large message support
- Asynchronous processing

### 6. Fast Framed Transport (`TFastFramedTransport`)

**Description**: Optimized framed transport with reduced allocation overhead. Introduced as a performance optimization to improve throughput in high-load scenarios.

**Features**:
- Reduced intermediate allocations compared to `TFramedTransport`
- Drop-in replacement for framed transport on performance-sensitive paths

### 7. Paged Byte Array Transport (`TPagedByteArrayTransport`)

**Description**: Custom in-memory transport with pre-allocated page-based memory management. Introduced as a performance optimization to reduce allocation pressure during high-throughput serialization.

**Features**:
- Page-based memory pool avoiding per-request allocations
- Optimized for high-throughput serialization/deserialization workloads

## Service Layer

### Client (`TServiceClient`)

**Description**: Base class for client connections.

**Features**:
- Automatic sequence management
- Synchronous and asynchronous call support
- Exception handling

### Server (`TSimpleServer`)

**Description**: Simple server for request processing.

**Features**:
- Single-threaded processing
- Simple configuration
- Various transport support

### Processor (`TProcessor`)

**Description**: Incoming request handler.

**Features**:
- Method call routing
- Exception handling
- Multiplexing support

## Data Types

### Basic Types

- `Bool` - boolean value
- `Byte` - 8-bit unsigned integer
- `Int8`, `Int16`, `Int32`, `Int64` - signed integers
- `Float64` - floating point number
- `String` - string
- `Data` - binary data
- `UUID` - universal unique identifier

### Complex Types

- `List<T>` - list of elements
- `Set<T>` - set of unique elements
- `Map<K, V>` - associative array
- `Struct` - structure with named fields
- `Union` - type union
- `Enum` - enumeration


## Testing

### Unit Tests

The project includes 930+ unit tests with 92.4% coverage:

```bash
# Running tests
cjpm test

# Running specific tests
cjpm test --filter "TBinaryProtocolTest"
```

### Cross-Language Tests

462 integration tests for compatibility verification with Java, Go, Kotlin and Rust:

```bash
# Running cross-language tests
cjpm test --cross-language
```

## Performance

The project provides end-to-end performance tests based on the modified cross tests runner. The tests exercise the full RPC pipeline — client request, network transport, server processing, serialization/deserialization, and response — for Binary, Compact, and JSON protocols.

```bash
make cross-perf
```

For detailed benchmark results and analysis, see [Benchmarks README](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/master/benchmark/README.md).

## Conclusion

thrift4cj provides a complete Apache Thrift implementation for the Cangjie language with support for:

- **Multiple Protocols**: Binary, Compact, JSON, Multiplexed
- **Diverse Transports**: Socket, HTTP, SSL, Memory, Framed, Fast Framed, Paged Byte Array
- **Code Generation**: Automatic client and server generation
- **Cross-Language Compatibility**: Works with Java, Go, Kotlin, Rust
- **High Performance**: Optimized protocols and transports
- **Security**: SSL/TLS support
- **Testing**: Comprehensive test infrastructure

The architecture is designed for maximum flexibility and performance, allowing developers to choose optimal combinations of protocols and transports for their specific tasks.
