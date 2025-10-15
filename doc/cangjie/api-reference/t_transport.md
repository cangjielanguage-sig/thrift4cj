# TTransport

Core transport interface for Thrift data transmission. Provides methods for reading, writing, and managing connections. Extends Resource for automatic resource management.

## Interface Declaration

```cangjie
public interface TTransport <: Resource
```

## Methods

### Core I/O Methods

#### `read(size: Int32): Data`

Read data from the transport.

**Parameters:**
- `size: Int32` - the maximum number of bytes to read

**Returns:**
- `Data` - the data that was read (may be less than requested size)

#### `write(data: Data): Unit`

Write data to the transport.

**Parameters:**
- `data: Data` - the data to write

#### `flush(): Unit`

Flush any buffered data to the underlying transport.

### Connection Management

#### `isOpen(): Bool`

Check if the transport is open and ready for I/O.

**Returns:**
- `Bool` - true if the transport is open, false otherwise (default: true)

#### `isClosed(): Bool`

Check if the transport is closed.

**Returns:**
- `Bool` - true if the transport is closed, false otherwise (default: !isOpen())

#### `open(): Unit`

Open the transport for I/O operations. Default implementation is a no-op.

#### `close(): Unit`

Close the transport and release resources. Default implementation is a no-op.

### Helper Methods

#### `readAll(size: Int32): Data`

Read all data from the transport into a buffer. Continues reading until the requested amount is obtained or an error occurs.

**Parameters:**
- `size: Int32` - the number of bytes to read

**Returns:**
- `Data` - a buffer containing the read data

**Throws:**
- `TTransportException` - if there is an error reading from the transport

#### `ensureReadBytesAvailable(size: Int64): Unit`

Ensure that the specified number of bytes are available for reading. Default implementation is a no-op. Concrete implementations may perform validation or prefetching.

**Parameters:**
- `size: Int64` - the number of bytes that should be available

## Purpose

TTransport provides:
- Abstraction for data transmission
- Consistent I/O interface across different transports
- Resource management via Resource interface
- Foundation for protocol operations
- Support for various transport types (socket, file, memory, HTTP)

## Common Implementations

- **TSocket**: TCP/IP socket transport
- **TSSLSocketTransport**: TLS/SSL encrypted socket transport
- **TMemoryBufferTransport**: In-memory transport for testing
- **TFileTransport**: File-based transport
- **THttpClientTransport**: HTTP client transport
- **TFramedTransport**: Framed message transport
- **TStreamTransport**: Generic stream-based transport

## Usage Examples

### Basic Read/Write

```cangjie
let transport = TSocket(socket)
transport.open()

// Write data
let data = Data([1, 2, 3, 4, 5])
transport.write(data)
transport.flush()

// Read data
let received = transport.read(5)
println("Received ${received.size} bytes")

transport.close()
```

### Read All Data

```cangjie
// Read exactly 100 bytes
try {
    let data = transport.readAll(100)
    println("Read ${data.size} bytes")  // Always 100 or exception
} catch (e: TTransportException) {
    if (e.getType() == TTransportException.END_OF_FILE) {
        println("Connection closed before reading all data")
    }
}
```

### With Resource Management

```cangjie
// Automatic resource cleanup
try (transport = TSocket(socket)) {
    transport.open()
    
    // Use transport
    transport.write(data)
    transport.flush()
    let response = transport.readAll(100)
    
    // Transport automatically closed on exit
}
```

### Check Connection Status

```cangjie
if (!transport.isOpen()) {
    println("Transport is closed")
    transport.open()
}

// Use transport
transport.write(data)

if (transport.isClosed()) {
    println("Transport was closed")
}
```

### With Protocol

```cangjie
let transport = TSocket("localhost", 9090)
transport.open()

let protocol = TBinaryProtocol(transport)

// Write message
protocol.writeMessageBegin("myMethod", TMessageType.CALL, 1)
protocol.writeInt32(42)
protocol.writeMessageEnd()
transport.flush()

// Read response
let (name, msgType, seqId) = protocol.readMessageBegin()
let result = protocol.readInt32()
protocol.readMessageEnd()

transport.close()
```

## Read Behavior

```cangjie
// read() may return less than requested
let data = transport.read(1000)
// data.size may be < 1000

// readAll() reads exactly the amount requested
let allData = transport.readAll(1000)
// allData.size is always 1000 or throws exception

// Loop until all data received
var buffer = Data()
var remaining = 1000
while (remaining > 0) {
    let chunk = transport.read(remaining)
    if (chunk.size == 0) {
        throw TTransportException(
            TTransportException.END_OF_FILE,
            "Connection closed"
        )
    }
    buffer = buffer.concat(chunk)
    remaining -= Int32(chunk.size)
}
```

## Write and Flush

```cangjie
// Write data (may be buffered)
transport.write(data1)
transport.write(data2)
transport.write(data3)

// Flush ensures data is sent
transport.flush()

// Best practice: flush after complete message
protocol.writeMessageBegin(...)
protocol.writeStruct(myStruct)
protocol.writeMessageEnd()
transport.flush()  // Send the complete message
```

## Connection Lifecycle

```cangjie
// 1. Create transport
let transport = TSocket("localhost", 9090)
println("Is open: ${transport.isOpen()}")  // false

// 2. Open connection
transport.open()
println("Is open: ${transport.isOpen()}")  // true

// 3. Use transport
transport.write(data)
transport.flush()

// 4. Close connection
transport.close()
println("Is closed: ${transport.isClosed()}")  // true

// 5. Operations after close will fail
try {
    transport.write(data)
} catch (e: TTransportException) {
    println("Transport is closed")
}
```

## Error Handling

### Read Errors

```cangjie
try {
    let data = transport.read(100)
} catch (e: TTransportException) {
    match (e.getType()) {
        case TTransportException.END_OF_FILE =>
            println("Connection closed")
        case TTransportException.TIMED_OUT =>
            println("Read timed out")
        case TTransportException.NOT_OPEN =>
            println("Transport not open")
        case _ =>
            println("Transport error: ${e.message}")
    }
}
```

### Write Errors

```cangjie
try {
    transport.write(data)
    transport.flush()
} catch (e: TTransportException) {
    match (e.getType()) {
        case TTransportException.NOT_OPEN =>
            println("Transport not open")
        case TTransportException.TIMED_OUT =>
            println("Write timed out")
        case _ =>
            println("Write failed: ${e.message}")
    }
}
```

### ReadAll Errors

```cangjie
try {
    let data = transport.readAll(1000)
} catch (e: TTransportException) {
    if (e.getType() == TTransportException.END_OF_FILE) {
        println("Connection closed before reading all data")
        // Partial data may have been received
    }
}
```

## Transport Layering

```cangjie
// Base transport
let socket = TSocket("localhost", 9090)

// Add framing
let framed = TFramedTransport(socket)

// Add buffering (if not already buffered)
let buffered = TBufferedTransport(framed)

// Use layered transport
buffered.open()
buffered.write(data)
buffered.flush()
```

## Default Implementations

```cangjie
// isOpen() defaults to true
func isOpen(): Bool {
    true
}

// isClosed() is opposite of isOpen()
func isClosed(): Bool {
    !isOpen()
}

// open() defaults to no-op
func open(): Unit {}

// close() defaults to no-op
func close(): Unit {}

// ensureReadBytesAvailable() defaults to no-op
func ensureReadBytesAvailable(size: Int64): Unit {}
```

## Implementation Example

```cangjie
public class MyTransport <: TTransport {
    private var open: Bool = false
    
    public func isOpen(): Bool {
        this.open
    }
    
    public func open(): Unit {
        if (isOpen()) {
            throw TTransportException(
                TTransportException.ALREADY_OPEN,
                "Already open"
            )
        }
        // Connect...
        this.open = true
    }
    
    public func close(): Unit {
        this.open = false
        // Close connection...
    }
    
    public func read(size: Int32): Data {
        if (!isOpen()) {
            throw TTransportException(
                TTransportException.NOT_OPEN,
                "Transport not open"
            )
        }
        // Read data...
    }
    
    public func write(data: Data): Unit {
        if (!isOpen()) {
            throw TTransportException(
                TTransportException.NOT_OPEN,
                "Transport not open"
            )
        }
        // Write data...
    }
    
    public func flush(): Unit {
        // Flush buffered data...
    }
}
```

## Comparison of Read Methods

```cangjie
// read() - may return less than requested
let data1 = transport.read(100)
// data1.size may be 50, 100, or any value up to 100

// readAll() - reads exactly the requested amount
let data2 = transport.readAll(100)
// data2.size is always 100, or throws exception

// Use read() for:
// - Streaming data
// - Don't know exact amount
// - Can handle partial reads

// Use readAll() for:
// - Fixed-size messages
// - Protocol headers
// - Must have exact amount
```

## Best Practices

1. **Always flush after writes**: Ensure data is sent
2. **Use readAll() for fixed sizes**: Protocol operations
3. **Check isOpen() before use**: Avoid unnecessary errors
4. **Close transports**: Release resources
5. **Use try-resource**: Automatic cleanup
6. **Handle EOF properly**: Check for connection close
7. **Set appropriate timeouts**: Prevent hanging
8. **Layer transports carefully**: Consider buffering and framing

## Thread Safety

- TTransport interface itself is stateless
- Implementations are typically not thread-safe
- Don't share transport across threads
- Create separate instance per thread
- Use synchronization if sharing is necessary

```cangjie
// Wrong: shared transport
let transport = TSocket(...)
spawn { transport.write(data1) }  // ✗ Race condition
spawn { transport.write(data2) }  // ✗ Race condition

// Right: separate transports
spawn {
    let transport1 = TSocket(...)
    transport1.write(data1)
}
spawn {
    let transport2 = TSocket(...)
    transport2.write(data2)
}
```

## Performance Considerations

- read() may require multiple calls for large data
- readAll() is more convenient but blocks until complete
- flush() has overhead, use after complete messages
- Buffering reduces system calls
- Framing prevents message fragmentation
- Connection pooling for high throughput

## Testing with Memory Transport

```cangjie
// Use in-memory transport for testing
let memTransport = TMemoryBufferTransport()

// Write data
memTransport.write(Data([1, 2, 3]))
memTransport.flush()

// Read back
let readData = memTransport.read(3)
assert(readData == Data([1, 2, 3]))
```

## Notes

- Core interface for all Thrift transports
- Extends Resource for automatic cleanup
- Three required methods: read(), write(), flush()
- Default implementations for lifecycle methods
- readAll() continues reading until complete
- read() may return partial data
- flush() ensures buffered data is sent
- isOpen() and isClosed() are complementary
- ensureReadBytesAvailable() for optimization/validation
- Foundation for protocol operations
- Implementations must handle errors appropriately
- Thread safety is implementation-specific
- Resource management via try-resource pattern
- Essential abstraction in Thrift architecture

