# TFramedTransport

Length-prefixed (framed) transport layered over another TTransport. Frames are written as: a 4-byte big-endian header containing the payload size, followed by the payload bytes. Reads never cross frame boundaries and will transparently read the next frame header once the current frame is exhausted. Size limits are enforced both when reading headers and when flushing writes.

## Class Declaration

```cangjie
public class TFramedTransport <: TTransport
```

## Constants

### `HEADER_SIZE: Int32 = 4`

4-byte big-endian frame header length, in bytes.

### `DEFAULT_MAX_FRAME_SIZE: Int32 = 16384000`

Default maximum allowed frame size, in bytes (~15.6 MB).

## Constructors

### Transport Constructor

```cangjie
public init(transport: TTransport)
```

Create a framed transport over an existing transport using the default size limit.

**Parameters:**
- `transport: TTransport` - underlying transport that provides raw reads/writes

### Transport with Size Limit Constructor

```cangjie
public init(transport: TTransport, maxSize: Int32)
```

Create a framed transport over an existing transport with a custom size limit.

**Parameters:**
- `transport: TTransport` - underlying transport that provides raw reads/writes
- `maxSize: Int32` - maximum allowed frame size (bytes); frames larger than this are rejected

## Public Methods

### Transport State

#### `isOpen(): Bool` (override)

Check whether the underlying transport is open.

**Returns:**
- `Bool` - true if the underlying transport is open, false otherwise

#### `open(): Unit` (override)

Open the underlying transport.

#### `close(): Unit` (override)

Close the underlying transport.

### I/O Operations

#### `read(size: Int32): Data` (override)

Read up to size bytes from the current frame. If the current frame is exhausted, the next call will read a new header. Returns an empty buffer only if size <= 0.

**Parameters:**
- `size: Int32` - maximum number of bytes to read

**Returns:**
- `Data` - at most size bytes from the current frame

**Throws:**
- `TTransportException.CORRUPTED_DATA` - if the frame is corrupted

#### `write(data: Data): Unit` (override)

Buffer data for the next frame. The data is not sent until flush() is called.

**Parameters:**
- `data: Data` - bytes to append to the pending frame; no-op if empty

#### `flush(): Unit` (override)

Flush the buffered payload as a single frame. Writes a 4-byte big-endian header followed by the payload bytes.

**Throws:**
- `TTransportException.MESSAGE_SIZE_LIMIT` - when the payload exceeds maxFrameSize

## Static Methods

### `encodeFrameSize(size: Int32): Data`

Encode a payload length as a 4-byte big-endian header.

**Parameters:**
- `size: Int32` - payload size in bytes; only the low 32 bits are encoded

**Returns:**
- `Data` - a 4-byte buffer containing the big-endian representation

### `decodeFrameSize(data: Data): Int32`

Decode a 4-byte big-endian header into a payload length.

**Parameters:**
- `data: Data` - a buffer of exactly 4 bytes representing the frame header

**Returns:**
- `Int32` - decoded payload size in bytes (non-negative)

## Frame Format

Each frame consists of:
```
[4-byte header][payload]
```

Where:
- **Header**: 4 bytes, big-endian encoded payload length
- **Payload**: Variable length data (up to maxFrameSize bytes)

### Example Frame Encoding

```
Payload: "Hello" (5 bytes)
Encoded frame:
  [0x00][0x00][0x00][0x05][H][e][l][l][o]
   \___________/  \_________________/
    4-byte header      5-byte payload
```

## Usage Example

```cangjie
// Create a socket transport
let socket = TSocket("localhost", 9090)

// Wrap it with framed transport (default max size)
let framedTransport = TFramedTransport(socket)

// Or with custom max frame size (10 MB)
let customFramed = TFramedTransport(socket, 10 * 1024 * 1024)

// Open and use
framedTransport.open()

// Write data (buffered until flush)
let data1 = Data("Hello")
let data2 = Data(" World")
framedTransport.write(data1)
framedTransport.write(data2)

// Flush sends the complete frame
framedTransport.flush()
// Sent: [0x00][0x00][0x00][0x0B][H][e][l][l][o][ ][W][o][r][l][d]

// Read data (automatically handles frame boundaries)
let received = framedTransport.read(100)

framedTransport.close()
```

## Error Handling

The transport may throw `TTransportException` in the following cases:

### Read Errors
- **CORRUPTED_DATA**: Frame header is less than 4 bytes
- **CORRUPTED_DATA**: Payload size doesn't match expected size
- **MESSAGE_SIZE_LIMIT**: Frame size exceeds maxFrameSize on read

### Write Errors
- **MESSAGE_SIZE_LIMIT**: Buffered payload exceeds maxFrameSize on flush

When errors occur during frame reading, the transport automatically closes the underlying connection.

## Behavior Details

### Write Buffering
- Multiple `write()` calls accumulate data in an internal buffer
- No data is sent until `flush()` is called
- After `flush()`, the buffer is cleared for the next frame
- Empty writes are no-ops

### Read Framing
- First `read()` call reads the 4-byte header
- Subsequent reads consume data from the current frame
- When frame is exhausted, next `read()` automatically reads the next header
- Reads never cross frame boundaries
- Returns requested size or remaining frame bytes, whichever is smaller

### Size Limits
- Maximum frame size is enforced on both read and write
- Violations throw `MESSAGE_SIZE_LIMIT` exception
- Default limit is ~15.6 MB, can be customized

## Thread Safety

Instances are **not thread-safe**. Synchronize externally if concurrent access is needed.

## Protocol Compatibility

- Compatible with standard Thrift framed transport protocol
- Used by many Thrift servers for message delimitation
- Required for non-blocking and async Thrift servers
- Can be layered with other transports (e.g., TSocket, TFileTransport)

## Performance Notes

- Buffering reduces system calls by batching writes
- Frame headers add 4 bytes overhead per message
- No internal memory copies beyond necessary buffering
- Suitable for both small and large messages (within size limits)

## Use Cases

- **Network Communication**: Primary transport for Thrift over TCP
- **Non-blocking I/O**: Required for async Thrift servers
- **Message Delimitation**: Clear boundaries between messages
- **Streaming**: Process multiple requests/responses on same connection

