# TPagedByteArrayTransport

Page-based in-memory transport with pre-allocated memory pools. This transport provides efficient buffering by managing memory in fixed-size pages, avoiding per-request allocations. It is designed for high-throughput serialization and deserialization workloads where repeated allocation pressure would otherwise degrade performance.

## Class Declaration

```cangjie
public class TPagedByteArrayTransport <: TEndpointTransport
```

## Constructors

### Default Constructor

```cangjie
public init()
```

Create a new TPagedByteArrayTransport with default page size (1 MB). No pages are pre-allocated.

### Page Size Constructor

```cangjie
public init(capacity: Int64)
```

Create a new TPagedByteArrayTransport with a custom page size.

**Parameters:**
- `capacity: Int64` - page size in bytes

### Page Size and Count Constructor

```cangjie
public init(capacity: Int64, pageCount: Int64)
```

Create a new TPagedByteArrayTransport with a custom page size and pre-allocated page pool.

**Parameters:**
- `capacity: Int64` - page size in bytes
- `pageCount: Int64` - number of pages to pre-allocate upfront

### Configuration Constructor

```cangjie
public init(config: TConfiguration)
```

Create a new TPagedByteArrayTransport with Thrift configuration.

**Parameters:**
- `config: TConfiguration` - Thrift configuration for message size limits and recursion depth

### Configuration and Capacity Constructor

```cangjie
public init(config: TConfiguration, capacity: Int64)
```

Create a new TPagedByteArrayTransport with configuration and custom page size.

**Parameters:**
- `config: TConfiguration` - Thrift configuration for message size limits
- `capacity: Int64` - page size in bytes

## Public Methods

### Transport State

#### `isOpen(): Bool`

Check if the transport is open. Always returns `true` for in-memory transport.

**Returns:**
- `Bool` - always true

#### `open(): Unit`

Open the transport. No-op for in-memory transport.

#### `close(): Unit`

Close the transport. No-op for in-memory transport.

### I/O Operations

#### `read(buffer: Array<Byte>, offset: Int64, len: Int64): Int64` (override)

Read bytes from the transport into a buffer.

**Parameters:**
- `buffer: Array<Byte>` - destination buffer
- `offset: Int64` - start position in the destination buffer
- `len: Int64` - maximum number of bytes to read

**Returns:**
- `Int64` - actual number of bytes read

**Throws:**
- `TTransportException` - if not enough data is available

#### `read(size: Int32): Data`

Read data from the transport.

**Parameters:**
- `size: Int32` - number of bytes to read

**Returns:**
- `Data` - data read from the transport

**Throws:**
- `TTransportException` - if not enough data is available

#### `write(data: Data): Unit`

Write data to the transport. Data is stored in the page pool.

**Parameters:**
- `data: Data` - bytes to write

### Buffer Management

#### `clear(): Unit`

Clear all pages and reset the transport state. Frees all page references and resets read/write positions.

## Usage Example

```cangjie
// Default transport (1 MB page size)
let transport = TPagedByteArrayTransport()

// Custom page size (64 KB)
let transport2 = TPagedByteArrayTransport(64 * 1024)

// Pre-allocated pool: 64 KB pages, 16 pages pre-allocated
let transport3 = TPagedByteArrayTransport(64 * 1024, 16)

// Use the transport
let protocol = TBinaryProtocol(transport3)
let msg = TMessage("method", TMessageType.CALL, 1)
protocol.writeMessageBegin(msg)
// ... write fields ...
protocol.writeMessageEnd()
transport3.flush()

// Read back
let received = transport3.read(1024)
```

## Performance Characteristics

### Advantages over TByteArrayTransport

- **Page pool reuse**: Pages are returned to a free list after reading, reducing GC pressure
- **Pre-allocation**: Pages can be allocated upfront with the `pageCount` constructor, eliminating allocation during hot paths
- **Reduced fragmentation**: Fixed-size pages result in more predictable memory layout

### When to Use

- High-throughput serialization benchmarks
- Server-side request processing with many short-lived buffers
- Scenarios where allocation pressure is identified as a bottleneck

### Page Pool Strategy

- Write operations fill the current page; a new page is acquired from the free list (or allocated) when full
- Read operations consume pages sequentially; fully-read pages are returned to the free list
- Pre-allocated pages (via `pageCount` constructor) avoid any allocation during steady-state operation

## Thread Safety

Instances are **not thread-safe**. Use separate transports per thread or task.

## Protocol Compatibility

Compatible with all Thrift protocols (`TBinaryProtocol`, `TCompactProtocol`, `TJSONProtocol`). Can be used anywhere `TTransport` is accepted.

## Notes

- The transport is always open; `open()` and `close()` are no-ops
- `clear()` resets all state including pre-allocated pages
- Default page size is 1 MB; tune `capacity` based on expected message sizes to minimise intra-page fragmentation
