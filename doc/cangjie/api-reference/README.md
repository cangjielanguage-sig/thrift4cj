# Public API Reference

This document describes the public API of the Cangjie Thrift library. It is intended for developers who integrates the library in their projects. The document lists the classes and interfaces that are supported across releases.

Anything not referenced here is considered an internal implementation detail and may change without notice. Each entry links to a dedicated page with additional details and usage notes. API stability follows semantic versioning; breaking changes are introduced only in major releases.

## [Data](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/data.md)
Binary data buffer that provides storage and manipulation for byte arrays. Implements TSerializable for Thrift serialization, Hashable for collection usage, and Comparable for sorting operations.

## [IntUtils](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/int_utils.md)
Utility class for integer operations and constants.

## [ProcessFunction](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/process_function.md)
Abstract base class for process functions in Thrift services. This class handles the common processing logic for Thrift method calls, including protocol reading, error handling, and response writing.

## [ReusableData](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/reusable_data.md)
Binary data buffer which could be extended in size and reused. This class provides a resizable binary data buffer that implements the Data interface. It uses an ArrayList internally for efficient memory management and allows for dynamic resizing while maintaining data integrity.

## [ServerSocketTransportArgs](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/server_socket_transport_args.md)
ServerSocketTransportArgs extends AbstractServerTransportArgs for server socket configuration. This class provides configuration options for server socket transport in Thrift services. It allows setting and retrieving the underlying TcpServerSocket instance.

## [TApplicationException](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_application_exception.md)
Application level exception for Thrift RPC errors. Represents various types of application-level errors that can occur during Thrift service processing, with specific error codes for different scenarios.

## [TBase64Utils](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_base64_utils.md)
Base64 encoding and decoding utilities for Thrift. This class provides efficient low-level Base64 operations for encoding/decoding byte arrays. It includes static methods for direct array manipulation without creating intermediate objects.

## [TBaseProcessor](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_base_processor.md)
Base processor implementation that handles message routing to appropriate process functions. This class provides the core logic for processing Thrift messages and delegating them to the appropriate handler methods.

## [TBinaryProtocol](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_binary_protocol.md)
TBinaryProtocol implements the Thrift binary protocol. This protocol writes data in a binary format that is efficient for network transmission. It supports both strict and non-strict modes for reading and writing messages, providing compatibility with different Thrift client versions.

## [TByteArrayTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_byte_array_transport.md)
TByteArrayTransport implements TTransport using Data as storage. This is a simple in-memory transport for testing and small data operations. It provides efficient random access to buffered data with automatic growth and supports both reading and writing operations on the internal buffer.

## [TCompactProtocol](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_compact_protocol.md)
TCompactProtocol implements the Thrift compact protocol. This protocol uses variable-length encoding and compact representations to minimize the size of serialized data. It is more efficient than the binary protocol for sparse data structures and small numeric values, using zigzag encoding for integers and field delta encoding for structs.

## [TConfiguration](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_configuration.md)
Configuration class for Thrift operations. Provides settings for message size limits, frame size limits, and recursion depth to prevent resource exhaustion attacks. This class allows fine-tuning of Thrift protocol behavior for security and performance optimization.

## [TEndpointTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_endpoint_transport.md)
Base transport with endpoint-oriented message size tracking and configuration. This abstract class provides message size tracking capabilities for Thrift transports. It includes configuration support, message size limits, and consumption tracking to prevent resource exhaustion attacks and ensure proper message handling.

## [TEnum](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_enum.md)
Interface for Thrift enum types. Provides serialization, comparison, and hashing capabilities for enums. Enums are serialized as 32-bit integers in Thrift protocol.

## [TException](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_exception.md)
Base exception class for Thrift operations. This class serves as the base exception for all Thrift-related errors. It extends the standard Exception class and provides constructors for both parameterless and message-based exception creation.

## [TFastFramedTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_fast_framed_transport.md)
Fast framed transport that uses TByteArrayTransport for efficient buffering. This transport provides better performance than TFramedTransport by using pre-allocated buffers and avoiding frequent memory allocations. It implements the framed transport protocol with optimized buffering for high-performance Thrift applications.

## [TField](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_field.md)
Helper class that encapsulates field metadata. Represents a Thrift struct field with name, type, and ID information. Two fields are considered equal if they have the same type and id. This class implements Hashable, Equatable, and ToString interfaces for use in collections and debugging.

## [TFileTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_file_transport.md)
File-backed transport for Thrift operations. This transport provides file-based I/O for Thrift protocols, allowing data to be read from and written to files. It extends TEndpointTransport to provide message size tracking and configuration support.

## [TFramedTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_framed_transport.md)
Length-prefixed (framed) transport layered over another TTransport. Frames are written as: a 4-byte big-endian header containing the payload size, followed by the payload bytes. Reads never cross frame boundaries and will transparently read the next frame header once the current frame is exhausted. Size limits are enforced both when reading headers and when flushing writes.

## [THttpClientTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_http_client_transport.md)
HTTP Client transport for Thrift operations. This transport provides HTTP-based communication for Thrift protocols, allowing data to be sent via HTTP POST requests and responses to be read from HTTP response bodies. It extends TEndpointTransport to provide message size tracking and configuration support.

## [THttpServerHandler](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_http_server_handler.md)
HTTP handler that bridges stdx HTTP server and a Thrift TProcessor. Handles HTTP requests by delegating to Thrift processor for RPC processing. Only supports POST method for Thrift binary protocol over HTTP.

## [TJSONProtocol](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_json_protocol.md)
Thrift JSON protocol (version 1) implementation. This protocol provides JSON-based serialization for Thrift data structures. No built-in JSON parser is used - all parsing and emitting is done manually to ensure compatibility and control over the JSON format.

## [TList](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_list.md)
Thrift list implementation wrapping ArrayList. Provides serializable list operations with type safety for Thrift protocol. This generic list class supports all Thrift serializable element types and implements standard collection interfaces for interoperability.

## [TMap](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_map.md)
Thrift map implementation wrapping HashMap. Provides serializable key-value mapping with type safety for Thrift protocol. This generic map class supports all Thrift serializable key and value types and implements standard collection interfaces for interoperability.

## [TMemoryBufferTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_memory_buffer_transport.md)
In-memory transport with independent read and write buffers. This transport provides in-memory data storage with separate read and write buffers, allowing for efficient data processing and manipulation. It extends TEndpointTransport to provide message size tracking and configuration support.

## [TMessageType](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_message_type.md)
Enumeration of Thrift message types. Defines the types of messages that can be sent in Thrift RPC communication. Each message type has a corresponding integer and byte representation used in the Thrift protocol.

## [TPagedByteArrayTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_paged_byte_array_transport.md)
Page-based in-memory transport with pre-allocated memory pools. Provides efficient buffering by managing memory in fixed-size pages, avoiding per-request allocations. Designed for high-throughput serialization workloads where repeated allocation pressure would otherwise degrade performance.

## [TMultiplexedProcessor](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_multiplexed_processor.md)
TMultiplexedProcessor allows a single server to provide multiple services. Dispatches to a service-specific processor based on the `Service:Function` name embedded in the message name for CALL and ONEWAY messages. This enables a single Thrift server to handle multiple services by routing requests based on the service name prefix in the message name.

## [TMultiplexedProtocol](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_multiplexed_protocol.md)
Protocol-independent decorator that allows a client to communicate with a multiplexing Thrift server. Prepends the service name to the function name for CALL and ONEWAY messages, enabling clients to communicate with servers that use TMultiplexedProcessor. Note: Not used by servers. On the server, use TMultiplexedProcessor.

## [TProcessor](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_processor.md)
A processor is a generic object which operates upon an input stream and writes to some output stream. This interface defines the contract for Thrift processors that handle incoming protocol messages and generate appropriate responses.

## [TProtocol](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_protocol.md)
Core Thrift protocol interface for reading and writing data. Defines the contract for serializing and deserializing Thrift types to/from the underlying transport layer.

## [TProtocolException](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_protocol_exception.md)
Protocol-level exceptions for Thrift operations. Represents various types of protocol errors that can occur during message parsing, validation, and data processing.

## [TProtocolUtil](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_protocol_util.md)
Utility class with static methods for interacting with protocol data streams. Provides utility functions for working with Thrift protocols, including skipping over data elements and managing recursive depth limits to prevent stack overflow during complex data structure traversal.

## [TSSLServerSocket](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_ssl_server_socket.md)
SSL/TLS server socket implementation that wraps a TcpServerSocket with TLS functionality. This class provides secure server socket functionality by wrapping a TcpServerSocket with TLS encryption. It handles TLS handshakes, socket configuration, and creates secure transport instances for client connections.

## [TSSLServerSocketTransportArgs](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_ssl_server_socket_transport_args.md)
SSL/TLS transport parameters for configuring server sockets. This class holds configuration parameters for SSL/TLS server connections, extending `AbstractServerTransportArgs` to provide common socket settings along with SSL/TLS specific options.

## [TSSLSocketTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_ssl_socket_transport.md)
TLS-backed transport that wraps a TlsSocket and adapts it to TTransport. This class provides secure transport functionality by wrapping a TlsSocket with TLS encryption. It handles TLS handshakes, connection establishment, and provides secure data transmission for Thrift protocols.

## [TSSLTransportFactory](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_ssl_transport_factory.md)
Factory helpers for creating TLS client and server transports. Provides convenient methods for creating SSL/TLS encrypted Thrift transports for both client and server scenarios. Handles certificate management, configuration, and error handling for secure communications.

## [TSerializable](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_serializable.md)
Thrift-serializable contract for value types used with TProtocol. A type implementing this interface must provide static methods to report its Thrift wire type (TType), read an instance from a TProtocol, and write an instance to a TProtocol. This interface enables automatic serialization and deserialization of primitive and complex types in Thrift protocols.

## [TServer](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_server.md)
Abstract server interface for Thrift servers. This interface defines the contract for server implementations, providing methods for starting, stopping, and managing server state.

## [TServerSocket](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_server_socket.md)
TServerSocket implements TServerTransport using std.net.ServerSocket. This class provides a Thrift server transport that binds to a TCP port and accepts incoming client connections. It manages client timeouts and integrates with `ServerSocketTransportArgs` for detailed configuration.

## [TServerTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_server_transport.md)
Abstract server transport interface for accepting client connections. This interface defines the contract for server transport implementations that can accept incoming client connections in Thrift servers.

## [TServiceClient](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_service_client.md)
A TServiceClient is used to communicate with a TService implementation across protocols and transports. This abstract base class provides the foundation for Thrift service clients, handling protocol communication, message sequencing, and error handling.

## [TSet](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_set.md)
Thrift set implementation wrapping HashSet. Provides serializable set operations with type safety for Thrift protocol. Implements TSerializable, Hashable, and Comparable interfaces for full Thrift compatibility and standard collection operations.

## [TSimpleServer](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_simple_server.md)
Simple server implementation that handles one client at a time. This server accepts connections, processes requests, and handles errors gracefully. Uses a single-threaded approach with spawned tasks for each client connection.

## [TSocket](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_socket.md)
TSocket implements TTransport using a network socket. This is a simple socket transport for network communication over TCP. Provides timeout control and buffered I/O for efficient data transfer.

## [TStreamTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_stream_transport.md)
Stream-backed transport that adapts std.io streams to Thrift's TTransport. Uses an InputStream for reads and an OutputStream for writes. Provides a bridge between Thrift's transport layer and standard I/O streams, enabling Thrift to work with any stream-based data source or destination.

## [TStruct](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_struct.md)
Base interface for Thrift struct types. Defines the common contract for all Thrift struct implementations. Provides serialization, comparison, and hashing capabilities along with validation requirements for struct data integrity.

## [TTransport](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_transport.md)
Core transport interface for Thrift data transmission. Provides methods for reading, writing, and managing connections. Extends Resource for automatic resource management.

## [TTransportException](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_transport_exception.md)
Transport-level exceptions for Thrift operations. Represents various types of transport errors that can occur during network communication, I/O operations, and connection management.

## [TType](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_type.md)
Enumeration of Thrift data types. Defines all supported data types in the Thrift protocol with their corresponding wire format byte values. Each type has a unique byte identifier used in the binary wire format for efficient serialization.

## [TUnion](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_union.md)
Abstract base class for Thrift union types. Represents a Thrift union, which can hold a value of only one field at a time. Provides common functionality for managing the active field and its value, as well as serialization, hashing, and comparison capabilities.

## [TWrappedProtocol](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/t_wrapped_protocol.md)
Generic wrapper that implements TProtocol by delegating to a concrete protocol instance. Useful for subclassing protocols and overriding selected methods. Provides a decorator pattern implementation that allows extending existing protocol functionality without modifying the original implementation.

## [UUID](https://gitcode.com/Cangjie-TPC/thrift4cj/blob/main/doc/cangjie/api-reference/uuid.md)
Universally Unique Identifier (UUID) implementation. Provides generation, parsing, and comparison of UUIDs. Implements standard UUID format: `xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx`.
