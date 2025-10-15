# TMemoryBufferTransport

In-memory transport with independent read and write buffers. This transport provides in-memory data storage with separate read and write buffers, allowing for efficient data processing and manipulation. It extends TEndpointTransport to provide message size tracking and configuration support.

## Class Declaration

```cangjie
public class TMemoryBufferTransport <: TEndpointTransport
```

## Constructors

### Default Constructor

```cangjie
public init(flushHandler: ?(TMemoryBufferTransport, Data) -> Unit = None)
```

Create transport with optional flush handler.

**Parameters:**
- `flushHandler: ?(TMemoryBufferTransport, Data) -> Unit` - callback invoked on flush() as (this, writeBuffer); may be None

### Read Buffer Constructor

```cangjie
public init(readBuffer: Data, flushHandler: ?(TMemoryBufferTransport, Data) -> Unit = None)
```

Create transport with predefined read buffer and optional flush handler.

**Parameters:**
- `readBuffer: Data` - initial contents of the read buffer
- `flushHandler: ?(TMemoryBufferTransport, Data) -> Unit` - callback invoked on flush() as (this, writeBuffer); may be None

### Configuration Constructor

```cangjie
public init(config: TConfiguration, flushHandler: ?(TMemoryBufferTransport, Data) -> Unit = None)
```

Create transport with configuration and optional flush handler.

**Parameters:**
- `config: TConfiguration` - configuration for the transport
- `flushHandler: ?(TMemoryBufferTransport, Data) -> Unit` - callback invoked on flush() as (this, writeBuffer); may be None

### Full Configuration Constructor

```cangjie
public init(config: TConfiguration, readBuffer: Data, flushHandler: ?(TMemoryBufferTransport, Data) -> Unit = None)
```

Create transport with predefined read buffer, configuration, and optional flush handler.

**Parameters:**
- `config: TConfiguration` - configuration for the transport
- `readBuffer: Data` - initial contents of the read buffer
- `flushHandler: ?(TMemoryBufferTransport, Data) -> Unit` - callback invoked on flush() as (this, writeBuffer); may be None

## Properties

### `position: Int32`

Current read position (index) within the read buffer.

**Returns:**
- `Int32` - current position, in bytes from the start of readBuffer

### `readBuffer: Data`

Accessor to the current read buffer contents.

**Returns:**
- `Data` - the internal read buffer

**Note:** This exposes the internal array; do not mutate it from outside.

### `writeBuffer: Data`

Accessor to the current write buffer contents.

**Returns:**
- `Data` - the internal write buffer

**Note:** This exposes the internal array; do not mutate it from outside.

### `bytesRemainingInBuffer: Int32`

Remaining readable bytes from the current position. Never negative; values less than zero are clamped to 0.

**Returns:**
- `Int32` - number of bytes available to read

## Public Methods

### I/O Operations

#### `read(size: Int32): Data`

Read up to size bytes, advancing position accordingly. Returns an empty buffer when no bytes remain.

**Parameters:**
- `size: Int32` - maximum number of bytes to read

**Returns:**
- `Data` - a buffer with the bytes read; empty if nothing available

#### `write(data: Data): Unit`

Append data to the write buffer. No-op if data is empty.

**Parameters:**
- `data: Data` - bytes to append

#### `flush(): Unit` (override)

Invoke the flush handler with the current write buffer. This method does not clear or modify the write buffer.

### Buffer Management

#### `consumeBuffer(size: Int32): Unit`

Advance the read position by the requested amount, without overrunning the buffer. The advance is clamped to the current bytesRemainingInBuffer.

**Parameters:**
- `size: Int32` - desired number of bytes to consume

#### `clear(): Unit`

Clear both read and write buffers.

**Note:** The current position is preserved.

#### `reset(readBuffer: Data = Data(), writeBuffer: Data = Data()): Unit`

Replace internal buffers. Position is preserved to allow incremental parsing across buffer boundaries.

**Parameters:**
- `readBuffer: Data` - new read buffer; defaults to empty
- `writeBuffer: Data` - new write buffer; defaults to empty

## Usage Example

```cangjie
// Create an empty memory buffer transport
let transport1 = TMemoryBufferTransport()

// Write data to the buffer
transport1.write(Data("Hello, Thrift!"))
println("Write buffer size: ${transport1.writeBuffer.size}")

// Create with initial read buffer
let initialData = Data("Initial content")
let transport2 = TMemoryBufferTransport(initialData)

// Read from buffer
let readData = transport2.read(7)
println("Read: ${String.fromUtf8(readData)}")
println("Remaining: ${transport2.bytesRemainingInBuffer} bytes")

// Create with flush handler
let transport3 = TMemoryBufferTransport(flushHandler: Some({ self, data =>
    println("Flushing ${data.size} bytes")
    // Custom flush logic here
}))

transport3.write(Data("Test data"))
transport3.flush()  // Invokes the handler

// Create with configuration
let config = TConfiguration.custom()
    .setMaxMessageSize(10 * 1024 * 1024)
    .build()
let transport4 = TMemoryBufferTransport(config)

// Reset buffers
transport4.reset(
    readBuffer: Data("New read data"),
    writeBuffer: Data("New write data")
)

// Consume bytes from read buffer
transport4.consumeBuffer(5)
println("Position: ${transport4.position}")

// Clear all buffers
transport4.clear()
```

## Flush Handler

The optional flush handler callback receives:
1. `self: TMemoryBufferTransport` - the transport instance
2. `data: Data` - the current write buffer contents

Common use cases:
- Sending buffered data to another transport
- Logging or debugging output
- Custom data processing
- Transferring data between buffers

Example with handler:
```cangjie
let handler = Some({ self: TMemoryBufferTransport, data: Data =>
    // Send data elsewhere
    networkTransport.write(data)
    networkTransport.flush()
})

let transport = TMemoryBufferTransport(flushHandler: handler)
```

## Buffer Independence

Read and write buffers are **completely independent**:
- Writing does not affect read buffer or position
- Reading does not affect write buffer
- Each buffer can be accessed separately
- Flush does not clear or modify buffers

This design allows:
- Simultaneous reading and writing
- Reusing buffers across multiple operations
- Incremental parsing
- Custom buffer management strategies

## Position Management

Read position behavior:
- Starts at 0
- Advances automatically on `read()`
- Can be advanced manually with `consumeBuffer()`
- **Preserved** across `clear()` calls
- **Preserved** across `reset()` calls
- Clamped to buffer size (never negative)

## Performance Characteristics

- **Read**: O(n) where n is bytes read (memory copy)
- **Write**: O(n) where n is bytes written (concat operation)
- **Consume**: O(1) position update
- **Clear**: O(1) buffer reset
- **Reset**: O(1) buffer replacement
- **Properties**: O(1) all property accesses

## Use Cases

### Request/Response Processing
```cangjie
// Prepare response
let responseTransport = TMemoryBufferTransport()
let protocol = TBinaryProtocol(responseTransport)
response.write(protocol)
protocol.flush()

// Get serialized response
let responseData = responseTransport.writeBuffer
```

### Testing
```cangjie
// Mock transport for unit tests
let testData = Data("serialized test data")
let transport = TMemoryBufferTransport(testData)
let protocol = TJSONProtocol(transport)
let result = MyStruct.read(protocol)
```

### Protocol Conversion
```cangjie
// Read from one protocol, write to another
let inputTransport = TMemoryBufferTransport(binaryData)
let inputProtocol = TBinaryProtocol(inputTransport)

let outputTransport = TMemoryBufferTransport()
let outputProtocol = TJSONProtocol(outputTransport)

let struct = MyStruct.read(inputProtocol)
struct.write(outputProtocol)

let jsonData = outputTransport.writeBuffer
```

## Notes

- Buffers are exposed as properties but should not be mutated externally
- Position is preserved across buffer resets for incremental parsing
- Flush handler does not clear write buffer (call `reset()` if needed)
- Thread-safety: Not thread-safe; external synchronization required
- Memory efficient: No unnecessary copies
- Suitable for in-memory serialization and testing
- Inherits message size tracking from TEndpointTransport

