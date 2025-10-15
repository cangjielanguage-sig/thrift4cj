# TStreamTransport

Stream-backed transport that adapts std.io streams to Thrift's TTransport. Uses an InputStream for reads and an OutputStream for writes. Provides a bridge between Thrift's transport layer and standard I/O streams, enabling Thrift to work with any stream-based data source or destination.

## Class Declaration

```cangjie
public open class TStreamTransport <: TEndpointTransport
```

## Properties

### `inputStream: ?InputStream`

Optional input stream used by read operations.

### `outputStream: ?OutputStream`

Optional output stream used by write/flush operations.

## Constructors

### Basic Constructor

```cangjie
public init(inputStream!: ?InputStream = None, outputStream!: ?OutputStream = None)
```

Create a stream transport with optional input and output streams.

**Parameters:**
- `inputStream: ?InputStream` - optional input stream for reading (default: None)
- `outputStream: ?OutputStream` - optional output stream for writing (default: None)

### Configuration Constructor

```cangjie
public init(config: TConfiguration, inputStream!: ?InputStream = None, outputStream!: ?OutputStream = None)
```

Create a stream transport with configuration and optional input and output streams.

**Parameters:**
- `config: TConfiguration` - configuration for the transport
- `inputStream: ?InputStream` - optional input stream for reading (default: None)
- `outputStream: ?OutputStream` - optional output stream for writing (default: None)

## Methods

### `read(size: Int32): Data`

Read up to size bytes from the input stream. Returns empty data on EOF. Throws if input stream is not set.

**Parameters:**
- `size: Int32` - number of bytes to try to read

**Returns:**
- `Data` - data read (may be smaller than size); empty on EOF

**Throws:**
- `TTransportException` - when input stream is not available

### `write(data: Data): Unit`

Write the provided data to the output stream. No-op for empty data. Throws if output stream is not set.

**Parameters:**
- `data: Data` - buffer to write

**Throws:**
- `TTransportException` - when output stream is not available

### `flush(): Unit`

Flush the output stream if present.

### `isOpen(): Bool`

Check if this transport is considered open/usable.

**Returns:**
- `Bool` - true if either input or output stream is available

### `close(): Unit`

Close this transport by releasing references to the underlying streams. Subsequent read/write operations will throw NotOpen.

## Purpose

TStreamTransport provides:
- Bridge between Thrift and standard I/O streams
- Flexibility to use any InputStream/OutputStream
- Support for unidirectional transports (read-only or write-only)
- Base class for socket and file transports
- Adapter pattern for stream-based I/O

## Usage Examples

### With File Streams

```cangjie
import std.io.FileInputStream
import std.io.FileOutputStream
import std.fs.Path

// Read from file
let inputStream = FileInputStream(Path("/tmp/data.bin"))
let readTransport = TStreamTransport(inputStream: inputStream)

let protocol = TBinaryProtocol(readTransport)
let data = MyStruct.read(protocol)

readTransport.close()

// Write to file
let outputStream = FileOutputStream(Path("/tmp/output.bin"))
let writeTransport = TStreamTransport(outputStream: outputStream)

let outProtocol = TBinaryProtocol(writeTransport)
data.write(outProtocol)
writeTransport.flush()
writeTransport.close()
```

### With Memory Streams

```cangjie
import std.io.ByteArrayInputStream
import std.io.ByteArrayOutputStream

// Read from memory
let inputData = Data([1, 2, 3, 4, 5])
let inputStream = ByteArrayInputStream(inputData.toArray())
let transport = TStreamTransport(inputStream: inputStream)

let value = protocol.readInt32()

// Write to memory
let outputStream = ByteArrayOutputStream()
let transport = TStreamTransport(outputStream: outputStream)

protocol.writeInt32(42)
transport.flush()

let result = Data(outputStream.toByteArray())
```

### Bidirectional Transport

```cangjie
// Both input and output streams
let transport = TStreamTransport(
    inputStream: someInputStream,
    outputStream: someOutputStream
)

// Can read and write
let protocol = TBinaryProtocol(transport)
protocol.writeInt32(123)
transport.flush()

let value = protocol.readInt32()
```

### Read-Only Transport

```cangjie
// Only input stream
let transport = TStreamTransport(inputStream: fileInputStream)

// Can read
let protocol = TBinaryProtocol(transport)
let data = protocol.readString()

// Cannot write (would throw exception)
// protocol.writeString("test")  // TTransportException
```

### Write-Only Transport

```cangjie
// Only output stream
let transport = TStreamTransport(outputStream: fileOutputStream)

// Can write
let protocol = TBinaryProtocol(transport)
protocol.writeString("test")
transport.flush()

// Cannot read (would throw exception)
// protocol.readString()  // TTransportException
```

### With Configuration

```cangjie
let config = TConfigurationBuilder()
    .setMaxMessageSize(10_000_000)
    .setMaxFrameSize(16_384_000)
    .build()

let transport = TStreamTransport(
    config: config,
    inputStream: inputStream,
    outputStream: outputStream
)
```

### As Base Class

```cangjie
// TSocket extends TStreamTransport
public class TSocket <: TStreamTransport {
    private let socket: TcpSocket
    
    public init(socket: TcpSocket) {
        super(
            inputStream: BufferedInputStream(socket),
            outputStream: BufferedOutputStream(socket)
        )
        this.socket = socket
    }
    
    // Add socket-specific methods...
}
```

## Read Behavior

```cangjie
// Read up to size bytes
let data = transport.read(100)

// Possible outcomes:
// 1. Reads exactly 100 bytes (if available)
// 2. Reads fewer than 100 bytes (partial read)
// 3. Returns empty Data() on EOF
// 4. Throws TTransportException if no input stream

// Note: May return less than requested
println("Requested: 100, Got: ${data.size}")
```

## Write Behavior

```cangjie
// Write data
let data = Data([1, 2, 3, 4, 5])
transport.write(data)

// Behaviors:
// 1. Writes all data to stream
// 2. No-op if data is empty
// 3. Throws TTransportException if no output stream

// Data might be buffered
transport.flush()  // Ensure written
```

## Stream Lifecycle

```cangjie
// 1. Create transport with streams
let transport = TStreamTransport(
    inputStream: input,
    outputStream: output
)

// 2. Check if open
println("Open: ${transport.isOpen()}")  // true (has streams)

// 3. Use transport
transport.write(data)
transport.flush()

// 4. Close transport
transport.close()

// 5. Streams are released
println("Open: ${transport.isOpen()}")  // false (no streams)

// 6. Operations now fail
try {
    transport.write(data)
} catch (e: TTransportException) {
    println("Transport closed: ${e.message}")
}
```

## Error Handling

### No Input Stream

```cangjie
let transport = TStreamTransport(outputStream: output)

try {
    let data = transport.read(100)
} catch (e: TTransportException) {
    if (e.getType() == TTransportException.NOT_OPEN) {
        println("Input stream not available")
    }
}
```

### No Output Stream

```cangjie
let transport = TStreamTransport(inputStream: input)

try {
    transport.write(data)
} catch (e: TTransportException) {
    if (e.getType() == TTransportException.NOT_OPEN) {
        println("Output stream not available")
    }
}
```

### Stream Errors

```cangjie
try {
    let data = transport.read(100)
} catch (e: Exception) {
    println("Stream error: ${e.message}")
    // Could be I/O error, permission denied, etc.
}
```

## Message Byte Counting

```cangjie
// TStreamTransport tracks consumed bytes via countConsumedMessageBytes()
// This is used by TEndpointTransport for message size validation

let config = TConfigurationBuilder()
    .setMaxMessageSize(1000)
    .build()

let transport = TStreamTransport(config: config, inputStream: input)

// Reading tracks byte count
let data = transport.read(500)   // 500 bytes counted
let more = transport.read(500)   // 1000 bytes total counted
let tooMuch = transport.read(1)  // May throw if exceeds limit
```

## Advantages

1. **Flexibility**: Works with any InputStream/OutputStream
2. **Adaptability**: Bridges Thrift with standard I/O
3. **Unidirectional**: Supports read-only or write-only
4. **Extensibility**: Base class for specialized transports
5. **Simplicity**: Straightforward stream wrapping

## Comparison with Other Transports

### TStreamTransport
- Generic stream adapter
- Flexible I/O sources
- Base class for others

### TSocket
- Extends TStreamTransport
- Specific to network sockets
- Adds connection management

### TMemoryBufferTransport
- In-memory transport
- No actual streams
- For testing/serialization

### TFileTransport
- Could extend TStreamTransport
- File-specific operations
- Persistent storage

## Common Patterns

### Serialization to Bytes

```cangjie
func serializeToBytes<T>(value: T): Data where T <: TSerializable<T> {
    let output = ByteArrayOutputStream()
    let transport = TStreamTransport(outputStream: output)
    let protocol = TBinaryProtocol(transport)
    
    value.write(protocol)
    transport.flush()
    
    return Data(output.toByteArray())
}
```

### Deserialization from Bytes

```cangjie
func deserializeFromBytes<T>(data: Data): T where T <: TSerializable<T> {
    let input = ByteArrayInputStream(data.toArray())
    let transport = TStreamTransport(inputStream: input)
    let protocol = TBinaryProtocol(transport)
    
    return T.read(protocol)
}
```

### Pipe Pattern

```cangjie
// Read from one transport, write to another
func copyData(source: TStreamTransport, dest: TStreamTransport) {
    let buffer = source.read(4096)
    while (buffer.size > 0) {
        dest.write(buffer)
        buffer = source.read(4096)
    }
    dest.flush()
}
```

### Tee Pattern

```cangjie
// Write to multiple destinations
public class TeeTransport <: TStreamTransport {
    private let outputs: Array<OutputStream>
    
    public override func write(data: Data): Unit {
        for (output in outputs) {
            output.write(data.toArray())
        }
    }
}
```

## Thread Safety

- TStreamTransport itself is not thread-safe
- Don't share across threads
- Underlying streams may or may not be thread-safe
- Create separate instances per thread

```cangjie
// Wrong: shared transport
let transport = TStreamTransport(...)
spawn { transport.write(data1) }  // ✗ Race condition
spawn { transport.write(data2) }  // ✗ Race condition

// Right: separate transports
spawn {
    let transport1 = TStreamTransport(...)
    transport1.write(data1)
}
spawn {
    let transport2 = TStreamTransport(...)
    transport2.write(data2)
}
```

## Best Practices

1. **Close transports**: Always close when done
2. **Flush after writes**: Ensure data is sent
3. **Handle EOF**: Check for empty reads
4. **Check isOpen()**: Before operations
5. **Set both streams**: For bidirectional use
6. **Use configuration**: Set size limits
7. **Handle exceptions**: Stream errors can occur
8. **Consider buffering**: Wrap streams with buffers

## Testing

```cangjie
@Test
func testStreamTransport() {
    // Create test data
    let testData = Data([1, 2, 3, 4, 5])
    
    // Write to memory
    let output = ByteArrayOutputStream()
    let writeTransport = TStreamTransport(outputStream: output)
    writeTransport.write(testData)
    writeTransport.flush()
    
    // Read from memory
    let written = Data(output.toByteArray())
    let input = ByteArrayInputStream(written.toArray())
    let readTransport = TStreamTransport(inputStream: input)
    let read = readTransport.read(Int32(testData.size))
    
    // Verify
    assert(read == testData)
}
```

## Performance Considerations

- Stream operations may be buffered
- Multiple small writes are inefficient
- Use flush() judiciously
- Consider wrapped buffered streams
- Read in reasonable chunks
- EOF detection requires read attempt

## Notes

- Open class (can be extended)
- Extends TEndpointTransport for endpoint tracking
- Both streams are optional (can be None)
- isOpen() returns true if any stream available
- close() releases stream references (doesn't close streams themselves)
- read() returns empty Data on EOF
- write() is no-op for empty data
- Counts consumed bytes for message size tracking
- Base class for TSocket and similar transports
- Flexible for testing and specialized I/O
- Works with any compatible InputStream/OutputStream
- Supports unidirectional communication
- Thread-safe for separate instances only
- Streams are not closed by close() method

