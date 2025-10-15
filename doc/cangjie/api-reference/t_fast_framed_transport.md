# TFastFramedTransport

Fast framed transport that uses TByteArrayTransport for efficient buffering. This transport provides better performance than TFramedTransport by using pre-allocated buffers and avoiding frequent memory allocations. It implements the framed transport protocol with optimized buffering for high-performance Thrift applications.

## Class Declaration

```cangjie
public class TFastFramedTransport <: TTransport
```

## Constants

### `DEFAULT_BUF_CAPACITY: Int32 = 1024`

Default initial buffer capacity in bytes for read and write buffers.

## Constructors

### Default Constructor

```cangjie
public init(underlying: TTransport)
```

Create a new TFastFramedTransport with default settings. Use the defaults for initial buffer size and max frame length.

**Parameters:**
- `underlying: TTransport` - transport that real reads and writes will go through to

### Buffer Capacity Constructor

```cangjie
public init(underlying: TTransport, initialBufferCapacity: Int32)
```

Create a new TFastFramedTransport with custom buffer capacity. Use the specified initial buffer capacity and the default max frame length.

**Parameters:**
- `underlying: TTransport` - transport that real reads and writes will go through to
- `initialBufferCapacity: Int32` - the initial size of the read and write buffers. In practice, it's not critical to set this unless you know in advance that your messages are going to be very large

### Full Configuration Constructor

```cangjie
public init(underlying: TTransport, initialBufferCapacity: Int32, maxLength: Int32)
```

Create a new TFastFramedTransport with full configuration.

**Parameters:**
- `underlying: TTransport` - transport that real reads and writes will go through to
- `initialBufferCapacity: Int32` - the initial size of the read and write buffers. In practice, it's not critical to set this unless you know in advance that your messages are going to be very large
- `maxLength: Int32` - the max frame size you are willing to read. You can use this parameter to limit how much memory can be allocated

## Public Methods

### Transport State

#### `isOpen(): Bool` (override)

Check if the underlying transport is open.

**Returns:**
- `Bool` - true if the underlying transport is open, false otherwise

#### `open(): Unit` (override)

Open the underlying transport.

#### `close(): Unit` (override)

Close the underlying transport.

### I/O Operations

#### `read(size: Int32): Data` (override)

Read data from the transport. Reads from the internal buffer first; if empty, reads a new frame from the underlying transport.

**Parameters:**
- `size: Int32` - maximum number of bytes to read

**Returns:**
- `Data` - data read from the transport

#### `write(data: Data): Unit` (override)

Write data to the transport buffer. Data is buffered until flush() is called.

**Parameters:**
- `data: Data` - bytes to write

#### `flush(): Unit` (override)

Flush the write buffer as a framed message. Writes the buffered data as a complete framed message to the underlying transport.

### Buffer Management

#### `consumeBuffer(len: Int32): Unit`

Consume bytes from the read buffer.

**Parameters:**
- `len: Int32` - number of bytes to consume

#### `clear(): Unit`

Clear the read buffer. Only clears the read buffer, not the write buffer.

#### `getBuffer(): Data`

Get the current read buffer.

**Returns:**
- `Data` - the read buffer data

#### `getBufferPosition(): Int32`

Get the current read position.

**Returns:**
- `Int32` - the read position in the buffer

#### `getBytesRemainingInBuffer(): Int32`

Get the number of bytes remaining in the read buffer.

**Returns:**
- `Int32` - bytes remaining in buffer

## Error Handling

The transport may throw `TTransportException` in the following cases:

- **CORRUPTED_DATA**: Frame header is less than 4 bytes or frame size is negative
- **MESSAGE_SIZE_LIMIT**: Frame size exceeds maxLength
- **END_OF_FILE**: Complete frame could not be read

## Usage Example

```cangjie
// Create with default settings
let socket: TTransport = TSocket(...)
let transport = TFastFramedTransport(socket)

// Create with custom buffer capacity
let transport2 = TFastFramedTransport(socket, 4096)

// Create with full configuration
let transport3 = TFastFramedTransport(
    underlying: socket,
    initialBufferCapacity: 8192,
    maxLength: 10 * 1024 * 1024  // 10 MB max frame
)

// Use the transport
transport.open()
transport.write(data)
transport.flush()
let received = transport.read(1024)
transport.close()
```

## Performance Characteristics

### Advantages over TFramedTransport

- **Pre-allocated buffers**: Reduces memory allocation overhead
- **Efficient memory reuse**: Buffers are reused between frames
- **Minimal copying**: Uses TByteArrayTransport for zero-copy operations where possible

### Buffer Strategy

- Write buffer accumulates data until flush()
- Read buffer is populated frame-by-frame
- Both buffers start at `initialBufferCapacity` and grow as needed
- Buffers are reset (not reallocated) after flush/clear

## Protocol Compatibility

- Compatible with standard Thrift framed transport protocol
- Frame format: 4-byte length prefix (big-endian) followed by payload
- Can communicate with any Thrift client/server using framed transport

## Notes

- The transport is not thread-safe; external synchronization required for concurrent access
- Set `initialBufferCapacity` larger if you know your messages will be large to avoid buffer resizing
- Use `maxLength` to protect against malicious or corrupted frames
- Clear operation only affects read buffer; write buffer is cleared on flush

